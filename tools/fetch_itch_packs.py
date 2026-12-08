#!/usr/bin/env python3
"""Download itch.io packs listed in fetch_vendor_assets.PACKS via Playwright."""

from __future__ import annotations

import hashlib
import json
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

from playwright.sync_api import TimeoutError as PlaywrightTimeout
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
VENDOR = ROOT / "assets" / "vendor"
sys.path.insert(0, str(ROOT / "tools"))
from fetch_vendor_assets import PACKS  # noqa: E402


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def safe_name(name: str) -> str:
    name = name.strip().replace("\\", "_").replace("/", "_")
    name = re.sub(r"[^\w.\- ()+]+", "_", name)
    return name or "download.bin"


def prepare_itch_page(page, source: str) -> None:
    """Land on a page where upload download buttons are available."""
    page.goto(source, wait_until="domcontentloaded", timeout=90000)
    page.wait_for_timeout(900)

    # Already claimed / download key page, or uploads visible on store page.
    if page.locator("a.download_btn[data-upload_id]").count():
        return
    if "/download/" in page.url:
        return

    # Some free pages use a BUTTON.direct_download_btn that reveals uploads in-place.
    direct = page.locator("button.direct_download_btn, a.direct_download_btn").first
    if direct.count():
        try:
            direct.click(timeout=4000)
            page.wait_for_timeout(1200)
            if page.locator("a.download_btn[data-upload_id]").count() or "/download/" in page.url:
                return
        except PlaywrightTimeout:
            pass

    # Name-your-price / purchase lightbox path.
    purchased = False
    for sel in ["a.buy_btn", "a.button.buy_btn"]:
        loc = page.locator(sel)
        count = loc.count()
        for i in range(count):
            candidate = loc.nth(i)
            try:
                if candidate.is_visible():
                    candidate.click(timeout=4000)
                    page.wait_for_timeout(900)
                    purchased = True
                    break
            except PlaywrightTimeout:
                continue
        if purchased:
            break
    if not purchased:
        # Fallback: hit the purchase URL directly (lightbox sometimes hides duplicates).
        purchase_url = source.rstrip("/") + "/purchase"
        page.goto(purchase_url, wait_until="domcontentloaded", timeout=60000)
        page.wait_for_timeout(900)

    for sel in [
        "a.direct_download_btn",
        "button.direct_download_btn",
        "text=No thanks, just take me to the downloads",
        "text=No thanks",
    ]:
        nt = page.locator(sel).first
        if not nt.count():
            continue
        try:
            nt.click(timeout=5000)
            page.wait_for_timeout(1200)
            break
        except PlaywrightTimeout:
            continue
    try:
        page.wait_for_url("**/download/**", timeout=15000)
    except PlaywrightTimeout:
        pass

    if page.locator("a.download_btn[data-upload_id]").count() or "/download/" in page.url:
        return
    raise RuntimeError(f"Could not expose itch uploads from {source}; landed on {page.url}")


def collect_uploads(page) -> list[dict]:
    return page.evaluate(
        """async () => {
      const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
      const base = location.pathname.replace(/\\/download\\/.*$/, '').replace(/\\/purchase$/, '');
      const rows = [];
      const buttons = [...document.querySelectorAll('a.download_btn[data-upload_id]')];
      for (const btn of buttons) {
        const id = btn.getAttribute('data-upload_id');
        let name = `upload_${id}.bin`;
        const row = btn.closest('.upload, .upload_list_widget, .row, li, .game_download') || btn.parentElement;
        const info = row && row.innerText;
        if (info) {
          const line = info.split('\\n').map(s => s.trim()).find(s => /\\.(zip|rar|7z|png|gif|pdf|exe)$/i.test(s));
          if (line) {
            const m = line.match(/[^\\s]+\\.(zip|rar|7z|png|gif|pdf|exe)/i);
            if (m) name = m[0];
          }
        }
        const resp = await fetch(`${base}/file/${id}`, {
          method: 'POST',
          credentials: 'include',
          headers: { Accept: 'application/json' },
        });
        const text = await resp.text();
        let data;
        try { data = JSON.parse(text); }
        catch (e) { throw new Error(`Bad JSON for upload ${id}: ${text.slice(0,180)}`); }
        if (!data.url) throw new Error(`No url for upload ${id}: ${text.slice(0,180)}`);
        rows.push({ id, name, url: data.url });
        await sleep(120);
      }
      return rows;
    }"""
    )


def download_url(url: str, dest: Path) -> None:
    import urllib.request

    dest.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "TheProphetsAssetResearch/1.0"})
    with urllib.request.urlopen(req, timeout=300) as resp:
        dest.write_bytes(resp.read())


def rebuild_index() -> None:
    rows = []
    for prov in sorted(VENDOR.glob("*/PROVENANCE.json")):
        data = json.loads(prov.read_text(encoding="utf-8"))
        rows.append(
            {
                "slug": data.get("slug", prov.parent.name),
                "kind": data.get("kind"),
                "status": data.get("status"),
                "file_count": len(data.get("files") or []),
                "error": data.get("error"),
                "source": data.get("source"),
                "license": data.get("license"),
            }
        )
    index = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "root": "assets/vendor",
        "note": "Reference pack gathering for investigation. Not approved production art.",
        "packs": rows,
    }
    (VENDOR / "INDEX.json").write_text(json.dumps(index, indent=2) + "\n", encoding="utf-8")
    lines = [
        "# Vendor asset candidates",
        "",
        "Investigation copies of free/open packs researched for 32px art.",
        "**Not approved golden assets.** Check each `PROVENANCE.json` before any game use.",
        "",
        f"Generated: {index['generated_at']}",
        "",
        "| Slug | Kind | Status | Files | License |",
        "| --- | --- | --- | ---: | --- |",
    ]
    for row in rows:
        lines.append(
            f"| `{row['slug']}` | {row['kind']} | {row['status']} | {row['file_count']} | {row['license']} |"
        )
    (VENDOR / "README.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> int:
    only = set(sys.argv[1:]) if len(sys.argv) > 1 else set()
    itch_packs = [p for p in PACKS if p["kind"] == "itch" and (not only or p["slug"] in only)]
    VENDOR.mkdir(parents=True, exist_ok=True)

    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        context = browser.new_context(accept_downloads=True)
        page = context.new_page()

        for pack in itch_packs:
            slug = pack["slug"]
            pack_dir = VENDOR / slug
            files_dir = pack_dir / "files"
            # Skip if already has files and ok provenance
            prov_path = pack_dir / "PROVENANCE.json"
            if prov_path.exists():
                prev = json.loads(prov_path.read_text(encoding="utf-8"))
                if prev.get("status") == "ok" and prev.get("files"):
                    print(f"[skip] {slug} already ok ({len(prev['files'])} files)", flush=True)
                    continue

            print(f"[itch] {slug} ...", flush=True)
            try:
                prepare_itch_page(page, pack["source"])
                uploads = collect_uploads(page)
                if not uploads:
                    raise RuntimeError("No upload buttons found on download page")
                files = []
                for item in uploads:
                    name = safe_name(item["name"])
                    dest = files_dir / name
                    download_url(item["url"], dest)
                    files.append(
                        {
                            "url": item["url"].split("?")[0],
                            "upload_id": item.get("id"),
                            "path": f"files/{name}",
                            "bytes": dest.stat().st_size,
                            "sha256": sha256_file(dest),
                        }
                    )
                    print(f"  saved {name} ({dest.stat().st_size} bytes)", flush=True)
                    time.sleep(0.2)
                provenance = {
                    "slug": slug,
                    "title": pack["title"],
                    "creator": pack["creator"],
                    "license": pack["license"],
                    "source": pack["source"],
                    "kind": "itch",
                    "notes": pack.get("notes"),
                    "downloaded_at": datetime.now(timezone.utc).isoformat(),
                    "status": "ok",
                    "error": None,
                    "files": files,
                    "intended_use": "investigation / style reference only; not approved golden art",
                    "download_page": page.url,
                }
                pack_dir.mkdir(parents=True, exist_ok=True)
                prov_path.write_text(json.dumps(provenance, indent=2) + "\n", encoding="utf-8")
            except Exception as e:  # noqa: BLE001
                pack_dir.mkdir(parents=True, exist_ok=True)
                provenance = {
                    "slug": slug,
                    "title": pack["title"],
                    "creator": pack["creator"],
                    "license": pack["license"],
                    "source": pack["source"],
                    "kind": "itch",
                    "notes": pack.get("notes"),
                    "downloaded_at": datetime.now(timezone.utc).isoformat(),
                    "status": "failed",
                    "error": str(e),
                    "files": [],
                    "intended_use": "investigation / style reference only; not approved golden art",
                }
                prov_path.write_text(json.dumps(provenance, indent=2) + "\n", encoding="utf-8")
                print(f"  FAILED: {e}", flush=True)

        browser.close()

    rebuild_index()
    print("Updated assets/vendor/INDEX.json", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
