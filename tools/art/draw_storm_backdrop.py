"""Storm-at-sea backdrop plates for the Jonah ship_deck setpiece (in-house, generated).
Suggested repo home: tools/art/draw_storm_backdrop.py  (usage: python3 draw_storm_backdrop.py <outdir>)

All plates are 1264x560 art px, sharing one registration:
  plate (0,0) == world (-200, -120)   ->  Sprite2D/TextureRect top-left at (-200, -120), centered=false
  horizon      world y 190  == plate y 310
  combat band  world y 240  == plate y 360  (no busy detail below this)
Cloud and sea layers tile seamlessly in X (period 1264) so they can scroll/drift.
Strict palette: storm blues + ink only.
"""
import numpy as np
from PIL import Image, ImageDraw
import os, sys

OUT = sys.argv[1] if len(sys.argv) > 1 else "out"
os.makedirs(OUT, exist_ok=True)

W, H = 1264, 560
WX0, WY0 = -200, -120
def py(world_y): return int(world_y - WY0)
def px(world_x): return int(world_x - WX0)

HORIZON = py(190)   # 310
COMBAT = py(240)    # 360

PAL = {
    "D0": (0x13, 0x26, 0x38),  # deepest
    "D1": (0x1D, 0x3B, 0x53),
    "D2": (0x26, 0x4B, 0x66),
    "L1": (0x88, 0xB5, 0xC3),
    "L2": (0xE0, 0xF9, 0xFE),
    "INK": (0x3F, 0x26, 0x31),
}
KEYS = list(PAL)
IDX = {k: i for i, k in enumerate(KEYS)}
CLEAR = 255
LUT = np.zeros((256, 4), np.uint8)
for k, i in IDX.items():
    LUT[i] = (*PAL[k], 255)

rng = np.random.default_rng(1792)
YY, XX = np.mgrid[0:H, 0:W]

def new(fill=CLEAR):
    return np.full((H, W), fill, np.uint8)

def put(canvas, mask, key):
    canvas[mask] = IDX[key]

def save(canvas, name):
    Image.fromarray(LUT[canvas], "RGBA").save(os.path.join(OUT, name))

# ---------- geometry helpers (all X-wrapping) ----------
def wrap_dx(cx):
    d = XX - cx
    return (d + W / 2) % W - W / 2

def circle(cx, cy, r):
    return wrap_dx(cx) ** 2 + (YY - cy) ** 2 <= r * r

def ellipse(cx, cy, rx, ry):
    return (wrap_dx(cx) / rx) ** 2 + ((YY - cy) / ry) ** 2 <= 1.0

def erode4(m):
    e = m.copy()
    e &= np.roll(m, 1, 1) & np.roll(m, -1, 1)
    e[1:] &= m[:-1]
    e[:-1] &= m[1:]
    return e

def edge(m):
    return m & ~erode4(m)

def shift(m, dx, dy):
    s = np.roll(m, dx, 1)
    s = np.roll(s, dy, 0)
    if dy > 0: s[:dy] = False
    if dy < 0: s[dy:] = False
    return s

BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
BAY = BAYER4[YY % 4, XX % 4]

def harm(x, terms):
    """Tileable 1D signal: terms = [(n, amp, phase)]"""
    return sum(a * np.sin(2 * np.pi * n * x / W + p) for n, a, p in terms)

# =====================================================================
# 1) SKY BASE  (opaque)
# =====================================================================
sky = new(IDX["D0"])
def band(y0, y1, lo, hi):
    """dithered ramp lo->hi between rows y0..y1"""
    t = np.clip((YY - y0) / max(1, (y1 - y0)), 0, 1)
    region = (YY >= y0) & (YY < y1)
    sky[region & (BAY >= t)] = IDX[lo]
    sky[region & (BAY < t)] = IDX[hi]
    sky[YY >= y1] = IDX[hi]

band(120, 168, "D0", "D1")
band(232, 262, "D1", "D2")
band(292, 300, "D2", "L1")             # horizon glow strip
sky[YY >= HORIZON] = IDX["D1"]         # under-sea safety fill
# faint glow breaks: a few darker notches in the glow so it isn't a ruler line
for _ in range(14):
    cx = rng.integers(0, W); w = rng.integers(6, 30)
    m = (np.abs(wrap_dx(cx)) < w) & (YY >= 296) & (YY < 300) & (BAY < 0.5)
    sky[m] = IDX["D2"]
save(sky, "storm_sky_base.png")

# =====================================================================
# 2) CLOUDS (alpha, tile-x) + FLASH variant with identical silhouettes
#    Built as semantic layers: body / lit / rim / shadow / ink
# =====================================================================
body = np.zeros((H, W), bool)
lit = np.zeros((H, W), bool)     # lighter crescents
rim = np.zeros((H, W), bool)     # brightest 1px rims (sparing)
shade = np.zeros((H, W), bool)   # underside shadow
ink = np.zeros((H, W), bool)
curtain = np.zeros((H, W), bool) # rain curtains (hatching)

# --- upper deck: masses hanging from top, scalloped bellies (low contrast) ---
def hanging_deck(base, rmin, rmax, step, lit_dy, gaps=(), slab=True):
    m = (YY < base) if slab else np.zeros((H, W), bool)
    lobes = []
    x = rng.uniform(0, step)
    while x < W:
        r = rng.uniform(rmin, rmax)
        if not any(abs(((x - g0) + W / 2) % W - W / 2) < gw for g0, gw in gaps):
            cy = base + rng.uniform(-r * 0.5, r * 0.15)
            lobes.append((x, cy, r))
            m |= circle(x, cy, r)
        x += r * rng.uniform(1.0, 1.5)
    return m, lobes

deck1, lobes1 = hanging_deck(58, 20, 44, 40, 2)
deck2, lobes2 = hanging_deck(104, 14, 30, 30, 2,
                             gaps=((px(110), 60), (px(600), 90), (px(960), 50)), slab=False)
# crescents on bellies, lit from the horizon glow below
for lobes, m in ((lobes1, deck1), (lobes2, deck2)):
    for (x, cy, r) in lobes:
        c = circle(x, cy, r) & ~circle(x + 1, cy - 3, r) & m & ~shift(m, 0, -4)
        lit |= c
body |= deck1 | deck2
ink |= edge(deck2) & ~shift(deck2, 0, 1)     # ink only on belly side of deck2
ink |= edge(deck1) & ~shift(deck1, 0, 1) & ~deck2
lit &= ~ink

# --- storm shelf: billowing tops, flat-ish dark base, broken into masses ---
SHELF_TOP, SHELF_BASE = py(118), py(168)     # 238 .. 288
shelf = np.zeros((H, W), bool)
shelf_lobes = []
masses = [(px(-170), px(70), 0.7), (px(160), px(500), 1.0), (px(690), px(1040), 1.35)]  # gaps for lightning/sky
for (x0, x1, tall) in masses:
    span = (x1 - x0) % W
    # body slab with ragged base
    xs = np.arange(W)
    rel = (xs - x0) % W
    inside = rel <= span
    taper = np.clip(np.minimum(rel, span - rel) / 40.0, 0, 1)
    base_y = SHELF_BASE - 6 + harm(xs, [(29, 3, rng.uniform(0, 6)), (71, 1.5, rng.uniform(0, 6))])
    top_y = SHELF_TOP + 14 + (1 - taper) * 26
    slab = inside[None, :] & (YY >= top_y[None, :]) & (YY <= base_y[None, :])
    shelf |= slab
    # billow lobes on top, bigger toward mass centre
    x = x0 + 8
    while ((x - x0) % W) < span - 8:
        t = ((x - x0) % W) / span
        big = np.sin(np.pi * t)
        r = rng.uniform(8, 14) + big * rng.uniform(6, 16) * tall
        cy = SHELF_TOP + 16 + (1 - big) * 22 - big * (tall - 1) * 30 + rng.uniform(-3, 3)
        shelf_lobes.append((x % W, cy, r))
        shelf |= circle(x % W, cy, r) & (YY <= base_y[None, :].repeat(H, 0) if False else YY <= SHELF_BASE)
        x += r * rng.uniform(0.9, 1.3)
shelf &= YY <= SHELF_BASE + 2
# lit tops (upper-left crescents), sparse bright rims on the biggest lobes
for (x, cy, r) in shelf_lobes:
    c = circle(x, cy, r) & ~circle(x + 2, cy + 3, r) & shelf & ~shift(shelf, 0, 7)
    lit |= c
    if r > 22:
        rim |= circle(x, cy, r) & ~circle(x + 1, cy + 1, r) & shelf & (YY < cy - r * 0.35) & ~shift(shelf, 0, 2)
# underside shadow band
under = shelf & ~shift(shelf, 0, -5)
shade |= under
body |= shelf
ink |= edge(shelf)
# scud: small torn lenses under the shelf, sparse
for _ in range(9):
    cx = rng.uniform(0, W); cy = rng.uniform(SHELF_BASE + 3, SHELF_BASE + 10)
    if abs(((cx - px(432)) + W / 2) % W - W / 2) < 120:   # keep center horizon clean
        continue
    m = ellipse(cx, cy, rng.uniform(8, 22), rng.uniform(1.5, 2.6))
    shade |= m; body |= m; ink |= edge(m) & ~shift(m, 0, -1)

lit &= ~shade & ~ink
rim &= ~ink

# --- rain curtains: slanted broken hatching from shelf base to horizon (off-centre) ---
for cx, w in ((px(-90), 46), (px(330), 70), (px(820), 56)):
    for k in range(-w, w, 3):
        x0 = cx + k
        y = SHELF_BASE + 1
        while y < HORIZON - 1:
            run = rng.integers(3, 9)
            for j in range(run):
                yy = y + j
                if yy >= HORIZON - 1: break
                xx = int(x0 + (yy - SHELF_BASE) / 3) % W
                fade = 1 - abs(k) / w
                if rng.random() < 0.35 + 0.6 * fade:
                    curtain[yy, xx] = True
            y += run + rng.integers(1, 5)
curtain &= ~body

def compose_clouds(flash):
    c = new()
    if not flash:
        put(c, body, "D1"); put(c, lit, "D2"); put(c, rim, "L1"); put(c, shade, "D0")
        put(c, curtain, "D1")
    else:  # same silhouettes, lightning-lit
        put(c, body, "D2"); put(c, lit, "L1"); put(c, rim, "L2"); put(c, shade, "D1")
        put(c, curtain, "D2")
    put(c, ink, "INK")
    return c

clouds = compose_clouds(False)
clouds_flash = compose_clouds(True)
save(clouds, "storm_clouds.png")
save(clouds_flash, "storm_clouds_flash.png")

# =====================================================================
# 3) SEA  far (opaque below horizon) + near (alpha), both tile-x
# =====================================================================
def sea_rows():
    rows = []
    y = HORIZON + 2.0
    gap, amp = 2.0, 1.0
    i = 0
    while y < H - 4:
        n1 = int(rng.choice([24, 28, 32, 36, 40])) if i < 6 else int(rng.choice([10, 12, 14, 16, 18]))
        n2 = n1 * 2 + int(rng.integers(1, 4))
        rows.append(dict(y=y, amp=amp, n1=n1, n2=n2,
                         p1=rng.uniform(0, 6.3), p2=rng.uniform(0, 6.3),
                         mod=[(int(rng.integers(2, 6)), 0.5, rng.uniform(0, 6.3))], i=i))
        y += gap
        gap *= 1.32; amp = min(amp * 1.28, 9.0); i += 1
    return rows

ROWS = sea_rows()
xs = np.arange(W, dtype=float)

def draw_rows(rows, canvas):
    for r in rows:
        envelope = 0.75 + harm(xs, r["mod"])                  # swell grouping 0.25..1.25
        s = (0.55 * np.sin(2 * np.pi * r["n1"] * xs / W + r["p1"])
             + 0.30 * np.sin(2 * np.pi * r["n2"] * xs / W + r["p2"])
             + 0.15 * np.sin(2 * np.pi * (r["n1"] // 2 + 1) * xs / W + r["p2"] * 1.7))
        u = (s + 1) / 2                                        # 0..1
        shape = u ** 2.2 * 1.5 - 0.3                           # sharp crests, rounded troughs
        top = r["y"] - r["amp"] * envelope * shape
        top_i = np.round(top).astype(int)
        mass = YY >= top_i[None, :]
        busy = r["y"] < COMBAT                                 # detail only above combat band
        dist = r["i"]
        if dist < 3:   fill, sh = "D1", "D2"                    # aerial perspective near horizon
        elif busy:     fill, sh = ("D0", "D1") if dist % 2 else ("D1", "D2")
        else:          fill, sh = "D0", "D1"
        put(canvas, mass, fill)
        slope = np.gradient(top)
        crest = u * envelope
        # crest band: thickness grows with amplitude, on the upper part of each swell
        depth = max(1, int(round(r["amp"] * (0.45 if busy else 0.9))))
        band_cols = crest > (0.45 if busy else 0.3)
        if busy:
            put(canvas, mass & (YY < top_i[None, :] + depth) & band_cols[None, :], sh)
        else:   # continuous low-contrast swell face, thicker at the crests
            dcol = np.round(1 + np.clip(crest, 0, 1.2) * r["amp"] * 0.7).astype(int)
            put(canvas, mass & (YY < (top_i + dcol)[None, :]), sh)
        windward = slope > 0.12
        if busy:
            put(canvas, mass & (YY < top_i[None, :] + 1) & (windward & (crest > 0.55))[None, :], "D2")
            cap_cols = crest > 0.80
            put(canvas, mass & (YY < top_i[None, :] + 1) & cap_cols[None, :], "L1")
            foam_cols = (crest > 0.98) & (rng.random(W) < 0.6)
            put(canvas, (YY == top_i[None, :] - 1) & foam_cols[None, :], "L2")
            if r["amp"] > 2.5:
                for x in np.where(crest > 1.05)[0][::4]:
                    for _ in range(2):
                        fx = (x + rng.integers(-1, 5)) % W
                        fy = top_i[x] - rng.integers(2, 5)
                        if HORIZON + 1 < fy < H:
                            canvas[fy, fx] = IDX["L1"]
        # ink: lee face of crests only (storybook stroke), not the whole row
        if r["amp"] >= 2.5:
            lee = (slope < -0.25) & (crest > 0.5)
            line = (YY == top_i[None, :]) & lee[None, :]
            put(canvas, line, "INK")

SPLIT_Y = py(212)   # rows starting below here go to the near layer
far_rows = [r for r in ROWS if r["y"] < SPLIT_Y]
near_rows = [r for r in ROWS if r["y"] >= SPLIT_Y]

sea_far = new()
put(sea_far, YY >= HORIZON, "D0")
put(sea_far, (YY >= HORIZON) & (YY < HORIZON + 2), "D1")
draw_rows(far_rows, sea_far)
# horizon: crisp ink line against the glow, with sparse light glints
put(sea_far, YY == HORIZON, "INK")
glint = (YY == HORIZON + 1) & (rng.random((H, W)) < 0.06)
put(sea_far, glint, "L1")
save(sea_far, "storm_sea_far.png")

sea_near = new()
draw_rows(near_rows, sea_near)
save(sea_near, "storm_sea_near.png")

# ---------------- flattened convenience layers ----------------
def over(dst, src):
    out = dst.copy(); m = src != CLEAR; out[m] = src[m]; return out

sky_flat = over(sky, clouds)
save(sky_flat, "storm_sky.png")
sea_flat = over(sea_far, sea_near)
save(sea_flat, "storm_sea.png")
full = over(sky_flat, sea_flat)
save(full, "storm_backdrop_composite.png")
full_flash = over(over(sky, clouds_flash), sea_flat)
save(full_flash, "storm_backdrop_composite_flash.png")

# ---------------- palette audit ----------------
for name in sorted(os.listdir(OUT)):
    if not name.endswith(".png"): continue
    a = np.array(Image.open(os.path.join(OUT, name)).convert("RGBA")).reshape(-1, 4)
    opaque = a[a[:, 3] > 0][:, :3]
    cols = {tuple(c) for c in np.unique(opaque, axis=0)}
    bad = cols - set(PAL.values())
    assert not bad, (name, bad)
    assert set(np.unique(a[:, 3])) <= {0, 255}, name
# tile check: leftmost and rightmost columns should continue each other (no seam test needed: all
# geometry is computed modulo W)
print("ok", len(ROWS), "sea rows")
