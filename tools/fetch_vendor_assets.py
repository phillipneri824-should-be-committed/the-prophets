#!/usr/bin/env python3
"""Download researched free/open art packs into assets/vendor/ for investigation.

These copies are reference candidates only — not approved golden assets.
"""

from __future__ import annotations

import hashlib
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VENDOR = ROOT / "assets" / "vendor"
UA = "TheProphetsAssetResearch/1.0 (+local investigation; contact via repo)"

# Packs to gather from the Free 32px research report + notes.
# kind: oga | kenney | itch | github | direct
PACKS: list[dict] = [
    # --- Characters / actors ---
    {
        "slug": "pipoya-free-rpg-character-sprites-32x32",
        "title": "PIPOYA FREE RPG Character Sprites 32x32",
        "creator": "Pipoya",
        "license": "Pipoya free (commercial OK; no asset redistrib)",
        "source": "https://pipoya.itch.io/pipoya-free-rpg-character-sprites-32x32",
        "kind": "itch",
        "notes": "Primary big-head 32x32 candidate",
    },
    {
        "slug": "pipoya-free-rpg-character-sprites-nekonin",
        "title": "PIPOYA FREE RPG Character Sprites NEKONIN",
        "creator": "Pipoya",
        "license": "Pipoya free (commercial OK; no asset redistrib)",
        "source": "https://pipoya.itch.io/pipoya-free-rpg-character-sprites-nekonin",
        "kind": "itch",
    },
    {
        "slug": "antifarea-rpg-sprites-enlarged",
        "title": "Antifarea RPG sprite set 1 (enlarged)",
        "creator": "Antifarea",
        "license": "CC-BY 3.0 (+ OGA link-back)",
        "source": "https://opengameart.org/content/antifareas-rpg-sprite-set-1-enlarged-w-transparent-background",
        "kind": "oga",
    },
    {
        "slug": "antifarea-twelve-16x18-rpg-sprites",
        "title": "Twelve 16x18 RPG sprites plus base",
        "creator": "Antifarea",
        "license": "CC-BY 3.0 (+ OGA link-back)",
        "source": "https://opengameart.org/content/twelve-16x18-rpg-sprites-plus-base",
        "kind": "oga",
    },
    {
        "slug": "boundworlds-character-base",
        "title": "BoundWorlds Character Base",
        "creator": "IndigoFenix",
        "license": "CC-BY / CC-BY-SA (multi)",
        "source": "https://opengameart.org/content/boundworlds-character-base",
        "kind": "oga",
    },
    {
        "slug": "boundworlds-acolytes",
        "title": "BoundWorlds Acolytes (human and monster)",
        "creator": "IndigoFenix",
        "license": "CC-BY / CC-BY-SA (multi)",
        "source": "https://opengameart.org/content/boundworlds-acolytes-human-and-monster",
        "kind": "oga",
    },
    {
        "slug": "boundworlds-npc-girl",
        "title": "BoundWorlds NPC girl",
        "creator": "IndigoFenix",
        "license": "GPL 3.0 / OGA-BY 3.0",
        "source": "https://opengameart.org/content/boundworlds-npc-girl",
        "kind": "oga",
    },
    {
        "slug": "emcee-flesher-chibi-builder-v3",
        "title": "16x16 Chibi RPG character builder v3",
        "creator": "Emcee Flesher",
        "license": "CC-BY 4.0",
        "source": "https://opengameart.org/content/16x16-chibi-rpg-character-builder-v3",
        "kind": "oga",
    },
    {
        "slug": "pixel-townsfolk-free",
        "title": "Pixel Townsfolk (free)",
        "creator": "Anemon Creative",
        "license": "itch commercial OK; no asset redistrib",
        "source": "https://anemoncreative.itch.io/pixel-townsfolk-free-sprites",
        "kind": "itch",
    },
    {
        "slug": "kettoman-free-pixel-characters-32x32",
        "title": "Kettoman Free Pixel Characters Pack 32x32",
        "creator": "Kettoman",
        "license": "itch commercial OK; no asset redistrib",
        "source": "https://kettoman.itch.io/free-pixel-characters-pack-32x32",
        "kind": "itch",
    },
    {
        "slug": "kettoman-farmer-base-32x32",
        "title": "Kettoman Farmer Base Pack 32x32",
        "creator": "Kettoman",
        "license": "itch commercial OK; credit appreciated",
        "source": "https://kettoman.itch.io/free-pixel-character-base-pack-32x32-top-down-farmer-animations",
        "kind": "itch",
    },
    {
        "slug": "reodesuxz-free-characters-vol1",
        "title": "reodesuxz Free Pixel Character Sprites Vol. 1",
        "creator": "reodesuxz",
        "license": "itch commercial OK; no pack redistrib",
        "source": "https://reodesuxz.itch.io/free-pixel-character-sprites-32x32",
        "kind": "itch",
    },
    {
        "slug": "reodesuxz-free-characters-vol2",
        "title": "reodesuxz Free Pixel Character Sprites Vol. 2",
        "creator": "reodesuxz",
        "license": "itch commercial OK; no pack redistrib",
        "source": "https://reodesuxz.itch.io/free-pixel-character-sprites-vol-2-32x32",
        "kind": "itch",
    },
    {
        "slug": "eldiran-32x32-rpg-characters",
        "title": "32x32 RPG Character Sprites",
        "creator": "Eldiran",
        "license": "CC0",
        "source": "https://opengameart.org/content/32x32-rpg-character-sprites",
        "kind": "oga",
    },
    {
        "slug": "2dpixx-rpg-hero-walking",
        "title": "RPG Hero walking cycle",
        "creator": "2DPIXX",
        "license": "CC-BY 3.0",
        "source": "https://opengameart.org/content/rpg-hero-walking-cycle",
        "kind": "oga",
    },
    {
        "slug": "andhegames-assorted-32x32-creatures",
        "title": "Assorted 32x32 creatures",
        "creator": "AndHeGames / Hermit Gamesmiths",
        "license": "CC0",
        "source": "https://opengameart.org/content/assorted-32x32-creatures",
        "kind": "oga",
    },
    {
        "slug": "andhegames-more-assorted-32x32-creatures",
        "title": "More Assorted 32x32 creatures",
        "creator": "AndHeGames / Hermit Gamesmiths",
        "license": "CC0",
        "source": "https://opengameart.org/content/more-assorted-32x32-creatures",
        "kind": "oga",
    },
    {
        "slug": "ghostbyte-shepherd-dogs-32x32",
        "title": "GhostByte shepherd dogs 32x32",
        "creator": "GhostByte Dev",
        "license": "CC-BY 3.0",
        "source": "https://opengameart.org/content/ghostbyte-dev-shepherd-dogs-32x32",
        "kind": "oga",
    },
    {
        "slug": "redshrike-rpg-enemies-updated",
        "title": "16x16 / 16x24 / 32x32 RPG enemies (updated)",
        "creator": "Stephen Challener (Redshrike)",
        "license": "CC-BY 3.0 / OGA-BY 3.0",
        "source": "https://opengameart.org/content/16x16-16x24-32x32-rpg-enemies-updated",
        "kind": "oga",
    },
    {
        "slug": "tiny-skelly-rpg-enemies-rework",
        "title": "Tiny Skelly RPG enemies rework",
        "creator": "AntumDeluge (from Redshrike)",
        "license": "CC-BY 3.0 / OGA-BY 3.0",
        "source": "https://opengameart.org/content/tiny-skelly-rpg-enemies-rework",
        "kind": "oga",
    },
    {
        "slug": "master484-cute-sprites-pack-1",
        "title": "Cute Sprites Pack 1",
        "creator": "Master484",
        "license": "CC-BY 3.0 / OGA-BY 3.0",
        "source": "https://opengameart.org/content/cute-sprites-pack-1",
        "kind": "oga",
    },
    {
        "slug": "docomio-medieval-europe-free-characters",
        "title": "Medieval Europe Free Characters 32x32",
        "creator": "Docomio",
        "license": "itch commercial OK; see LICENSE.txt",
        "source": "https://docomio.itch.io/medieval-europe-free-characters-32x32",
        "kind": "itch",
    },
    {
        "slug": "obssidian-adventurer-free",
        "title": "Obssidian Adventurer FREE",
        "creator": "Obssidian Art",
        "license": "itch commercial OK; no pack redistrib",
        "source": "https://obssidian-art.itch.io/obssidian-adventurer-free-32x32-top-down-character",
        "kind": "itch",
    },
    {
        "slug": "blackhole42-32x32-character-animations",
        "title": "32x32 Top-Down Character Animations",
        "creator": "BlackHole42",
        "license": "itch commercial OK; no asset redistrib",
        "source": "https://blackhole42.itch.io/32x32-character-animations",
        "kind": "itch",
    },
    {
        "slug": "chalaka-simple-2d-character-32x32",
        "title": "Simple 2D Character pack 32x32",
        "creator": "Chalaka_Sadew",
        "license": "itch commercial OK; no raw redistrib",
        "source": "https://chalaka-sadew.itch.io/simple-2d-character-32x32-animated-character-pack-free",
        "kind": "itch",
    },
    {
        "slug": "cozy-ledge-characters-free-lite",
        "title": "Cozy Ledge Character Pack Free Lite",
        "creator": "Kaymue",
        "license": "PERSONAL / NON-COMMERCIAL only (Free Lite)",
        "source": "https://kaymue.itch.io/cozy-ledge-characters",
        "kind": "itch",
        "notes": "Gathered for comparison only — not shippable commercially",
    },
    {
        "slug": "kenney-toon-characters-1",
        "title": "Kenney Toon Characters 1",
        "creator": "Kenney",
        "license": "CC0",
        "source": "https://kenney.nl/assets/toon-characters",
        "kind": "kenney",
    },
    {
        "slug": "kenney-pixel-platformer",
        "title": "Kenney Pixel Platformer",
        "creator": "Kenney",
        "license": "CC0",
        "source": "https://kenney.nl/assets/pixel-platformer",
        "kind": "kenney",
    },
    # --- Terrain / environment ---
    {
        "slug": "lpc-terrains",
        "title": "[LPC] Terrains",
        "creator": "bluecarrot16 et al.",
        "license": "CC-BY-SA 3.0 / 4.0",
        "source": "https://opengameart.org/content/lpc-terrains",
        "kind": "oga",
    },
    {
        "slug": "tiled-terrains",
        "title": "Tiled Terrains",
        "creator": "adrix89",
        "license": "CC-BY-SA 3.0 / GPL 3.0",
        "source": "https://opengameart.org/content/tiled-terrains",
        "kind": "oga",
    },
    {
        "slug": "lpc-tile-atlas",
        "title": "LPC Tile Atlas",
        "creator": "adrix89",
        "license": "CC-BY-SA 3.0 / GPL 3.0",
        "source": "https://opengameart.org/content/lpc-tile-atlas",
        "kind": "oga",
    },
    {
        "slug": "whispers-of-avalon-grassland",
        "title": "Whispers of Avalon Grassland Tileset",
        "creator": "Leonard Pabin",
        "license": "CC-BY 3.0 / GPL",
        "source": "https://opengameart.org/content/whispers-of-avalon-grassland-tileset",
        "kind": "oga",
    },
    {
        "slug": "ivan-voirol-slates-32x32",
        "title": "Slates 32x32 orthogonal tileset",
        "creator": "Ivan Voirol",
        "license": "CC-BY 4.0",
        "source": "https://opengameart.org/content/slates-32x32px-orthogonal-tileset-by-ivan-voirol",
        "kind": "oga",
    },
    {
        "slug": "ivan-voirol-basic-map-32x32",
        "title": "Basic Map 32x32",
        "creator": "Ivan Voirol",
        "license": "CC-BY 3.0 / GPL",
        "source": "https://opengameart.org/content/basic-map-32x32-by-ivan-voirol",
        "kind": "oga",
    },
    {
        "slug": "chabull-ground-grass-sand",
        "title": "Ground Tileset Grass & Sand",
        "creator": "chabull",
        "license": "CC-BY 3.0",
        "source": "https://opengameart.org/content/ground-tileset-grass-sand",
        "kind": "oga",
    },
    {
        "slug": "lpc-beach-desert",
        "title": "[LPC] Beach / Desert",
        "creator": "bluecarrot16",
        "license": "CC-BY-SA 3.0",
        "source": "https://opengameart.org/content/lpc-beach-desert",
        "kind": "oga",
    },
    {
        "slug": "lpc-colorful-sand-deep-water",
        "title": "[LPC] Colorful Sand + Deep Water",
        "creator": "nushio",
        "license": "LPC lineage (verify on page)",
        "source": "https://opengameart.org/content/lpc-colorful-sand-deep-water",
        "kind": "oga",
    },
    {
        "slug": "lpc-animated-water-waterfalls",
        "title": "LPC Animated Water and waterfalls",
        "creator": "zapaper",
        "license": "CC-BY-SA 3.0",
        "source": "https://opengameart.org/content/lpc-animated-water-and-waterfalls",
        "kind": "oga",
    },
    {
        "slug": "woa-animated-ocean",
        "title": "Whispers of Avalon Animated Ocean",
        "creator": "Leonard Pabin",
        "license": "CC-BY / GPL (verify on page)",
        "source": "https://opengameart.org/content/whispers-of-avalon-animated-ocean-tileset",
        "kind": "oga",
    },
    {
        "slug": "animated-ocean-tileset-zabin",
        "title": "Animated Ocean Tileset (zabin remix)",
        "creator": "zabin (from Leonard Pabin)",
        "license": "CC-BY / GPL (verify on page)",
        "source": "https://opengameart.org/content/animated-ocean-tileset",
        "kind": "oga",
    },
    {
        "slug": "beach-tileset-chikenwingjja",
        "title": "Beach tileset",
        "creator": "chikenwingjja",
        "license": "CC0",
        "source": "https://opengameart.org/content/beach-tileset",
        "kind": "oga",
    },
    {
        "slug": "lpc-arabic-elements",
        "title": "[LPC] Arabic Elements",
        "creator": "Sharm / Lanea Zimmerman",
        "license": "CC-BY 3.0/4.0 / GPL 3.0",
        "source": "https://opengameart.org/content/lpc-arabic-elements",
        "kind": "oga",
    },
    {
        "slug": "lpc-farming-tilesets",
        "title": "LPC Farming tilesets",
        "creator": "Daniel Eddeland (daneeklu)",
        "license": "CC-BY-SA 3.0 / GPL 3.0",
        "source": "https://opengameart.org/content/lpc-farming-tilesets-magic-animations-and-ui-elements",
        "kind": "oga",
    },
    {
        "slug": "desert-tileset-mrbeast",
        "title": "Desert Tileset",
        "creator": "MrBeast / beast",
        "license": "CC-BY 3.0",
        "source": "https://opengameart.org/content/desert-tileset-0",
        "kind": "oga",
    },
    {
        "slug": "lost-garden-32x32-resized",
        "title": "Lost Garden Zelda-style tiles resized to 32x32",
        "creator": "Daniel Cook / Jetrel / zabin",
        "license": "CC-BY 3.0",
        "source": "https://opengameart.org/content/2d-lost-garden-zelda-style-tiles-resized-to-32x32-with-additions",
        "kind": "oga",
    },
    {
        "slug": "rpg-tiles-cobble-town",
        "title": "RPG Tiles: Cobble stone paths & town objects",
        "creator": "zabin et al.",
        "license": "CC-BY-SA (verify on page)",
        "source": "https://opengameart.org/content/rpg-tiles-cobble-stone-paths-town-objects",
        "kind": "oga",
    },
    {
        "slug": "mage-city-arcanos",
        "title": "Mage City Arcanos",
        "creator": "hyptosis",
        "license": "CC0 (per OGA upload)",
        "source": "https://opengameart.org/content/mage-city-arcanos",
        "kind": "oga",
    },
    {
        "slug": "hyptosis-lots-of-tiles",
        "title": "Lots of free 2d tiles and sprites by Hyptosis",
        "creator": "hyptosis (uploaded by zabin)",
        "license": "CC-BY 3.0",
        "source": "https://opengameart.org/content/lots-of-free-2d-tiles-and-sprites-by-hyptosis",
        "kind": "oga",
    },
    {
        "slug": "lpc-ship",
        "title": "[LPC] Ship",
        "creator": "bluecarrot16",
        "license": "CC-BY 4.0 / GPL / OGA-BY 3.0",
        "source": "https://opengameart.org/content/lpc-ship",
        "kind": "oga",
    },
    {
        "slug": "lpc-wooden-ship-tiles",
        "title": "[LPC] Wooden ship tiles",
        "creator": "Tuomo Untinen (reemax)",
        "license": "CC-BY 3.0 / CC-BY-SA 3.0 / GPL 3.0",
        "source": "https://opengameart.org/content/lpc-wooden-ship-tiles",
        "kind": "oga",
    },
    {
        "slug": "sevarihk-ship-tileset",
        "title": "Ship tileset",
        "creator": "sevarihk",
        "license": "CC-BY 4.0",
        "source": "https://opengameart.org/content/ship-tileset",
        "kind": "oga",
    },
    {
        "slug": "liberated-pixel-cup-base-assets",
        "title": "Liberated Pixel Cup base assets",
        "creator": "LPC contributors",
        "license": "CC-BY-SA 3.0 / GPL 3.0",
        "source": "https://opengameart.org/content/liberated-pixel-cup-lpc-base-assets-sprites-map-tiles",
        "kind": "oga",
    },
    {
        "slug": "lpc-character-bases",
        "title": "LPC Character Bases",
        "creator": "LPC contributors",
        "license": "CC-BY-SA 3.0 / GPL 3.0",
        "source": "https://opengameart.org/content/lpc-character-bases",
        "kind": "oga",
    },
    {
        "slug": "lpc-medieval-fantasy-character-sprites",
        "title": "[LPC] Medieval fantasy character sprites",
        "creator": "wulax et al.",
        "license": "CC-BY-SA 3.0 / GPL / OGA-BY",
        "source": "https://opengameart.org/content/lpc-medieval-fantasy-character-sprites",
        "kind": "oga",
    },
    {
        "slug": "buch-orthographic-outdoor-tiles",
        "title": "Orthographic outdoor tiles",
        "creator": "Buch",
        "license": "CC0",
        "source": "https://opengameart.org/content/orthographic-outdoor-tiles",
        "kind": "oga",
    },
    {
        "slug": "buch-field-of-the-floating-islands",
        "title": "The Field of the Floating Islands",
        "creator": "Buch",
        "license": "CC0",
        "source": "https://opengameart.org/content/the-field-of-the-floating-islands",
        "kind": "oga",
    },
    {
        "slug": "surt-simple-broad-purpose-tileset",
        "title": "Simple broad-purpose tileset",
        "creator": "Surt",
        "license": "CC0",
        "source": "https://opengameart.org/content/simple-broad-purpose-tileset",
        "kind": "oga",
    },
    {
        "slug": "kenney-roguelike-rpg-pack",
        "title": "Kenney Roguelike/RPG Pack",
        "creator": "Kenney",
        "license": "CC0",
        "source": "https://kenney.nl/assets/roguelike-rpg-pack",
        "kind": "kenney",
        "notes": "16x16 scaffolding",
    },
    {
        "slug": "kenney-tiny-town",
        "title": "Kenney Tiny Town",
        "creator": "Kenney",
        "license": "CC0",
        "source": "https://kenney.nl/assets/tiny-town",
        "kind": "kenney",
        "notes": "16x16 scaffolding",
    },
    {
        "slug": "kenney-pirate-pack",
        "title": "Kenney Pirate Pack",
        "creator": "Kenney",
        "license": "CC0",
        "source": "https://kenney.nl/assets/pirate-pack",
        "kind": "kenney",
    },
    {
        "slug": "kenney-map-pack",
        "title": "Kenney Map Pack",
        "creator": "Kenney",
        "license": "CC0",
        "source": "https://kenney.nl/assets/map-pack",
        "kind": "kenney",
    },
    {
        "slug": "cainos-pixel-art-top-down-basic",
        "title": "Cainos Pixel Art Top Down - Basic",
        "creator": "Cainos",
        "license": "itch commercial OK; no asset redistrib",
        "source": "https://cainos.itch.io/pixel-art-top-down-basic",
        "kind": "itch",
    },
    {
        "slug": "rafaelmatos-epic-rpg-world-free-demo",
        "title": "Epic RPG World Pack FREE Demo Ancient Ruins",
        "creator": "RafaelMatos",
        "license": "itch free demo (verify LICENSE)",
        "source": "https://rafaelmatos.itch.io/epic-rpg-world-pack-free-demo-ancient-ruins-asset-tileset",
        "kind": "itch",
    },
    {
        "slug": "gandalfhardcore-overworld-32x32",
        "title": "FREE Pixel Art Sidescroller Asset Pack 32x32 Overworld",
        "creator": "GandalfHardcore",
        "license": "itch free (verify LICENSE)",
        "source": "https://gandalfhardcore.itch.io/free-pixel-art-sidescroller-asset-pack-32x32-overworld",
        "kind": "itch",
    },
    {
        "slug": "anokolisa-world-build-pack",
        "title": "World Building Top Down Pixel Art Asset Pack",
        "creator": "Anokolisa",
        "license": "UNCLEAR on free page — verify before shipping use",
        "source": "https://anokolisa.itch.io/world-build-pack",
        "kind": "itch",
        "notes": "License unclear in research; gather for inspection only",
    },
    {
        "slug": "craftpix-free-swamp-tileset",
        "title": "Free Swamp Game Tileset Pixel Art",
        "creator": "Craftpix / Free Game Assets",
        "license": "Craftpix freebie (verify page LICENSE)",
        "source": "https://free-game-assets.itch.io/free-swamp-2d-tileset-pixel-art",
        "kind": "itch",
    },
    {
        "slug": "zrpg-beach",
        "title": "ZRPG Beach",
        "creator": "zabin",
        "license": "verify on page",
        "source": "https://opengameart.org/content/zrpg-beach",
        "kind": "oga",
    },
]


def request(url: str, dest: Path | None = None, binary: bool = False) -> bytes | str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "*/*"})
    with urllib.request.urlopen(req, timeout=120) as resp:
        data = resp.read()
        if dest is not None:
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
        if binary or dest is not None:
            return data
        return data.decode("utf-8", errors="replace")


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def extract_oga_files(html: str, page_url: str) -> list[str]:
    """Extract art file download URLs from an OpenGameArt content page."""
    urls: list[str] = []
    # Prefer the File(s) field block when present.
    m = re.search(
        r'field-name-field-art-files.*?<div class="field-items">(.*?)</div></div>',
        html,
        re.I | re.S,
    )
    block = m.group(1) if m else html
    for href in re.findall(r'href="([^"]+)"', block):
        if "/sites/default/files/" not in href:
            continue
        if any(href.lower().endswith(ext) for ext in (".jpg", ".jpeg", ".gif", ".webp")) and "preview" in href.lower():
            continue
        if href.lower().endswith((".png",)) and "preview" in href.lower():
            continue
        # Keep zip/rar/7z/tar and non-preview image/sheet uploads in File(s).
        full = urllib.parse.urljoin(page_url, href)
        if full not in urls:
            urls.append(full)
    # Fallback: any /sites/default/files/ link that looks like an archive.
    if not urls:
        for href in re.findall(r'href="([^"]+/sites/default/files/[^"]+)"', html):
            low = href.lower()
            if any(low.endswith(ext) for ext in (".zip", ".rar", ".7z", ".tar", ".gz", ".tgz", ".tar.gz")):
                full = urllib.parse.urljoin(page_url, href)
                if full not in urls:
                    urls.append(full)
    return urls


def write_provenance(pack_dir: Path, pack: dict, files: list[dict], status: str, error: str | None = None) -> None:
    payload = {
        "slug": pack["slug"],
        "title": pack["title"],
        "creator": pack["creator"],
        "license": pack["license"],
        "source": pack["source"],
        "kind": pack["kind"],
        "notes": pack.get("notes"),
        "downloaded_at": datetime.now(timezone.utc).isoformat(),
        "status": status,
        "error": error,
        "files": files,
        "intended_use": "investigation / style reference only; not approved golden art",
    }
    (pack_dir / "PROVENANCE.json").write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    lines = [
        f"# {pack['title']}",
        "",
        f"- Creator: {pack['creator']}",
        f"- License: {pack['license']}",
        f"- Source: {pack['source']}",
        f"- Status: {status}",
        f"- Downloaded: {payload['downloaded_at']}",
        f"- Intended use: {payload['intended_use']}",
    ]
    if pack.get("notes"):
        lines.append(f"- Notes: {pack['notes']}")
    if error:
        lines.append(f"- Error: {error}")
    if files:
        lines.append("")
        lines.append("## Files")
        for f in files:
            lines.append(f"- `{f['path']}` ({f.get('bytes', '?')} bytes, sha256={f.get('sha256', '')[:12]}…)")
    (pack_dir / "README.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def download_oga(pack: dict) -> tuple[str, list[dict], str | None]:
    pack_dir = VENDOR / pack["slug"]
    pack_dir.mkdir(parents=True, exist_ok=True)
    html = request(pack["source"])
    assert isinstance(html, str)
    (pack_dir / "source_page.html").write_text(html, encoding="utf-8")
    file_urls = extract_oga_files(html, pack["source"])
    if not file_urls:
        return "failed", [], "No downloadable File(s) links found on OGA page"
    files: list[dict] = []
    for url in file_urls:
        name = urllib.parse.unquote(url.rsplit("/", 1)[-1])
        # Skip obvious preview-only names if they slipped through.
        if ".preview." in name.lower():
            continue
        dest = pack_dir / "files" / name
        if dest.exists() and dest.stat().st_size > 0:
            files.append(
                {
                    "url": url,
                    "path": str(dest.relative_to(pack_dir)).replace("\\", "/"),
                    "bytes": dest.stat().st_size,
                    "sha256": sha256_file(dest),
                    "cached": True,
                }
            )
            continue
        try:
            request(url, dest=dest, binary=True)
            time.sleep(0.4)
        except urllib.error.HTTPError as e:
            return "failed", files, f"HTTP {e.code} fetching {url}"
        files.append(
            {
                "url": url,
                "path": str(dest.relative_to(pack_dir)).replace("\\", "/"),
                "bytes": dest.stat().st_size,
                "sha256": sha256_file(dest),
                "cached": False,
            }
        )
    if not files:
        return "failed", [], "Only preview files found; no art archives"
    return "ok", files, None


def mark_manual(pack: dict, reason: str) -> None:
    pack_dir = VENDOR / pack["slug"]
    pack_dir.mkdir(parents=True, exist_ok=True)
    write_provenance(pack_dir, pack, [], "needs_manual_download", reason)


def kenney_download_id(asset_path: str) -> str:
    """Kenney encodes asset path like 'assets/roguelike-rpg-pack' as hex."""
    return asset_path.encode("ascii").hex()


def download_kenney(pack: dict) -> tuple[str, list[dict], str | None]:
    pack_dir = VENDOR / pack["slug"]
    pack_dir.mkdir(parents=True, exist_ok=True)
    page_url = pack["source"]
    # Expect https://kenney.nl/assets/<name>
    parsed = urllib.parse.urlparse(page_url)
    parts = [p for p in parsed.path.split("/") if p]
    if len(parts) < 2 or parts[0] != "assets":
        return "failed", [], f"Unexpected Kenney URL path: {parsed.path}"
    asset_key = f"assets/{parts[1]}"
    dl_id = kenney_download_id(asset_key)

    link_url = f"https://kenney.nl/download-link/{dl_id}"
    req = urllib.request.Request(
        link_url,
        headers={
            "User-Agent": UA,
            "Accept": "application/json",
            "Referer": page_url,
            "Origin": "https://kenney.nl",
        },
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        payload = json.loads(resp.read().decode("utf-8"))
    signed = payload.get("url")
    if not signed:
        return "failed", [], f"Kenney download-link response missing url: {payload}"

    # Filename from final path segment before query, or slug.zip
    path_part = urllib.parse.urlparse(signed).path.rstrip("/").rsplit("/", 1)[-1]
    name = path_part if "." in path_part else f"{pack['slug']}.zip"
    dest = pack_dir / "files" / name
    if not (dest.exists() and dest.stat().st_size > 0):
        # Follow the signed download URL (may redirect).
        req2 = urllib.request.Request(
            signed,
            headers={"User-Agent": UA, "Referer": page_url},
        )
        dest.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(req2, timeout=180) as resp2:
            dest.write_bytes(resp2.read())
        time.sleep(0.3)

    files = [
        {
            "url": signed.split("?")[0],
            "path": str(dest.relative_to(pack_dir)).replace("\\", "/"),
            "bytes": dest.stat().st_size,
            "sha256": sha256_file(dest),
            "cached": False,
        }
    ]
    # Save a tiny marker of the page for provenance.
    try:
        html = request(page_url)
        assert isinstance(html, str)
        (pack_dir / "source_page.html").write_text(html, encoding="utf-8")
    except Exception:  # noqa: BLE001
        pass
    return "ok", files, None


def main() -> int:
    kinds = set(sys.argv[1:]) if len(sys.argv) > 1 else {"oga"}
    if "all" in kinds:
        kinds = {"oga", "kenney", "itch", "github", "direct"}

    VENDOR.mkdir(parents=True, exist_ok=True)
    summary: list[dict] = []

    for pack in PACKS:
        if pack["kind"] not in kinds:
            continue
        print(f"[{pack['kind']}] {pack['slug']} ...", flush=True)
        pack_dir = VENDOR / pack["slug"]
        try:
            if pack["kind"] == "oga":
                status, files, err = download_oga(pack)
                write_provenance(pack_dir, pack, files, status, err)
            elif pack["kind"] == "kenney":
                status, files, err = download_kenney(pack)
                write_provenance(pack_dir, pack, files, status, err)
            elif pack["kind"] == "itch":
                mark_manual(
                    pack,
                    "itch.io downloads require browser/session; see source URL",
                )
                status, files, err = "needs_manual_download", [], None
            else:
                mark_manual(pack, f"Unsupported kind {pack['kind']} in this pass")
                status, files, err = "needs_manual_download", [], None
        except Exception as e:  # noqa: BLE001 - gather failures into index
            write_provenance(pack_dir, pack, [], "failed", str(e))
            status, files, err = "failed", [], str(e)
            print(f"  FAILED: {e}", flush=True)
        else:
            print(f"  {status} ({len(files)} files)", flush=True)
        summary.append(
            {
                "slug": pack["slug"],
                "kind": pack["kind"],
                "status": status,
                "file_count": len(files),
                "error": err,
                "source": pack["source"],
                "license": pack["license"],
            }
        )

    index = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "root": "assets/vendor",
        "note": "Reference pack gathering for investigation. Not approved production art.",
        "packs": summary,
    }
    (VENDOR / "INDEX.json").write_text(json.dumps(index, indent=2) + "\n", encoding="utf-8")

    # Human-readable index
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
    for row in summary:
        lines.append(
            f"| `{row['slug']}` | {row['kind']} | {row['status']} | {row['file_count']} | {row['license']} |"
        )
    pending = [p for p in PACKS if p["kind"] not in kinds]
    if pending:
        lines.append("")
        lines.append("## Not attempted this run")
        for p in pending:
            lines.append(f"- `{p['slug']}` ({p['kind']}) — {p['source']}")
    (VENDOR / "README.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote {VENDOR / 'INDEX.json'}", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
