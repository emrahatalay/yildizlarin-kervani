"""Yıldızların Kervanı görsel üretici (Nano Banana 3 / gemini-nano-banana-3), yatay (side-scroller) sürüm.

Kullanım:
    tools/.venv/bin/python tools/generate_sprites.py              # eksik olanları üret
    tools/.venv/bin/python tools/generate_sprites.py --only snake  # yalnızca biri
    tools/.venv/bin/python tools/generate_sprites.py --force       # hepsini yeniden üret
    tools/.venv/bin/python tools/generate_sprites.py --process     # API'ye gitmeden yalnızca ham dosyaları yeniden işle

Türler:
    sprite : tek görsel, yeşil zemin şeffaflaştırılır          -> assets/sprites/<ad>.png
    sheet  : animasyon kareleri ızgarası, kareler ayrılır     -> assets/sprites/anim/<ad>/<ad>_0.png ...
    strip  : yatayda dikişsiz tekrarlayan katman (üstü şeffaf) -> assets/sprites/bg/<ad>.png
    full   : tam ekran görsel (şeffaflık yok)                  -> assets/sprites/bg/<ad>.png

API anahtarı proje kökündeki .env dosyasından (GEMINI_API_KEY) okunur.
Stil tutarlılığı: lead_camel önce üretilir, diğerleri ona referans olarak bakar.
"""
from __future__ import annotations

import argparse
import base64
import json
import os
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "assets" / "sprites" / "raw"
OUT_DIR = ROOT / "assets" / "sprites"
MODEL = "gemini-nano-banana-3"
ENDPOINT = f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent"

STYLE = (
    "2D side-scrolling mobile game art, clean flat vector style with soft cel shading and subtle grain, "
    "thick smooth dark-indigo outlines (#1B1F3B), warm lighting, set on the Silk Road in the year 1100. "
    "Limited palette: night indigo #1B1F3B, deep blue #2E3A6B, sand #C2A878, warm sand #E0C58F, gold #F2C94C, "
    "terracotta #A0522D, palm green #3E7D3E, cream #F5ECD7. No text, no letters, no watermark, no UI frame. "
    "No depictions of prophets, angels or holy figures; no faces in close-up."
)
GREEN_BG = ("on a perfectly flat solid pure green background (#00FF00) with no shadow, gradient or texture on the "
            "background, and no green colors inside the objects themselves")
SIDE = "seen from the side, as in a side-scrolling game, facing and moving to the RIGHT"


def sheet_prompt(subject: str, motion: str, cols: int, rows: int) -> str:
    n = cols * rows
    return (f"A game animation sprite sheet: exactly {n} frames arranged in a grid of {cols} columns and {rows} rows, "
            f"read left to right, top to bottom. Every frame shows the SAME {subject}, {SIDE}, identical size, "
            f"identical design, colors and proportions, at the same position inside its cell; only the pose changes "
            f"to show {motion}, forming one smooth seamless looping cycle. Each frame is fully separated from the "
            f"others by wide empty gaps, nothing touches the cell borders, {GREEN_BG}.")


SPRITES: list[dict] = [
    # --- animasyonlu kareler ---
    {"name": "lead_camel", "kind": "sheet", "cols": 3, "rows": 2, "aspect": "16:9", "max_side": 440,
     "prompt": sheet_prompt(
         "camel carrying a young caravan leader in a cream robe and turban who holds a glowing brass lantern, "
         "colorful saddle bags with geometric patterns",
         "a calm camel walk cycle: legs stepping in sequence, head and neck bobbing gently, the rider swaying slightly",
         3, 2)},
    {"name": "cargo_camel", "kind": "sheet", "cols": 3, "rows": 2, "aspect": "16:9", "max_side": 400,
     "prompt": sheet_prompt(
         "camel without rider carrying rolled carpets, clay jugs and patterned saddle bags",
         "a calm camel walk cycle: legs stepping in sequence, head and neck bobbing gently",
         3, 2)},
    {"name": "snake", "kind": "sheet", "cols": 3, "rows": 2, "aspect": "16:9", "max_side": 300,
     "prompt": sheet_prompt(
         "sand-colored desert viper with terracotta diamond markings, head raised, stylized and readable, not gory",
         "slithering: the body's S-curve wave travels along the body and the tongue flicks",
         3, 2)},
    {"name": "sandstorm", "kind": "sheet", "cols": 3, "rows": 2, "aspect": "16:9", "max_side": 340,
     "prompt": sheet_prompt(
         "swirling dust devil, a small tornado of tan sand and dust spirals, taller than wide",
         "spinning: the spiral bands rotate and small sand puffs orbit around it",
         3, 2)},
    {"name": "campfire", "kind": "sheet", "cols": 2, "rows": 2, "aspect": "1:1", "max_side": 200,
     "prompt": sheet_prompt(
         "small campfire of crossed logs with warm orange and gold flames",
         "flickering flames rising and changing shape",
         2, 2)},
    # --- tek görseller ---
    {"name": "bandit_tent", "kind": "sprite", "aspect": "4:3", "max_side": 420,
     "prompt": f"A dark ragged bandit tent with leaning spears, a few wooden crates and sacks beside it, no people, "
               f"no fire, {SIDE}, {GREEN_BG}."},
    {"name": "palm_tall", "kind": "sprite", "aspect": "2:3", "max_side": 700,
     "prompt": f"A single tall date palm tree with a slightly curved trunk, full tree from the sand at its base to "
               f"its crown of fronds, hanging date clusters, side view, {GREEN_BG}."},
    {"name": "palm_pair", "kind": "sprite", "aspect": "1:1", "max_side": 560,
     "prompt": f"Two small date palm trees growing together with a low desert bush at their base, side view, full "
               f"plants from base to top, {GREEN_BG}."},
    {"name": "rock_shrub", "kind": "sprite", "aspect": "4:3", "max_side": 320,
     "prompt": f"A low weathered sandstone rock with a small dry desert shrub beside it, side view, {GREEN_BG}."},
    {"name": "moon", "kind": "sprite", "aspect": "1:1", "max_side": 260,
     "prompt": f"A large luminous pale golden crescent moon with soft craters, no glow halo, no stars, {GREEN_BG}."},
    {"name": "sun", "kind": "sprite", "aspect": "1:1", "max_side": 260,
     "prompt": f"A warm bright golden sun disc with a soft lighter center, simple and round, no rays, no glow halo, "
               f"{GREEN_BG}."},
    {"name": "cloud", "kind": "sprite", "aspect": "16:9", "max_side": 520,
     "prompt": f"A single soft wispy cream-colored desert cloud, flat stylized, {GREEN_BG}."},
    # --- arka plan katmanları ---
    {"name": "sky_night", "kind": "full", "aspect": "16:9", "size": (1920, 1080),
     "prompt": "Full-screen game background: a deep night sky only, smooth gradient from dark indigo at the top to a "
               "lighter deep blue near the bottom, many small twinkling stars and a faint Milky Way band, no moon, "
               "no ground, no landscape, no clouds."},
    {"name": "sky_day", "kind": "full", "aspect": "16:9", "size": (1920, 1080),
     "prompt": "Full-screen game background: a clear warm desert daytime sky only, smooth gradient from rich blue at "
               "the top to pale warm cream near the bottom, no sun, no clouds, no ground, no landscape."},
    {"name": "far_mountains", "kind": "strip", "aspect": "21:9", "width": 2560,
     "prompt": f"A wide panoramic side-view game background layer, horizontally seamless so the left and right edges "
               f"match: in the lower half, distant hazy bluish mountains and, small on the horizon, the silhouette of "
               f"a walled city with domes and minarets. The upper half is {GREEN_BG}."},
    {"name": "mid_dunes", "kind": "strip", "aspect": "21:9", "width": 2560,
     "prompt": f"A wide panoramic side-view game background layer, horizontally seamless so the left and right edges "
               f"match: rolling warm sand dunes in the middle distance filling the lower 55% of the image, soft wind "
               f"ripples and shadows, a few tiny far palm silhouettes. The upper part is {GREEN_BG}."},
    {"name": "ground", "kind": "strip", "aspect": "21:9", "width": 2560,
     "prompt": f"A wide panoramic side-view game ground layer, horizontally seamless so the left and right edges "
               f"match: a flat sandy desert caravan path seen from the side at a slight top-down angle, filling the "
               f"lower 62% of the image completely to the bottom edge, with soft ripples, footprints and small "
               f"pebbles, the top edge of the sand is a gentle uneven line. Everything above the sand is {GREEN_BG}."},
    {"name": "bg_menu_wide", "kind": "full", "aspect": "16:9", "size": (1920, 1080),
     "prompt": "Wide title-screen illustration: a deep starry night sky with a bright Milky Way and a crescent moon, "
               "golden sand dunes below, on the right a camel caravan silhouette crossing the dunes toward a far city "
               "with domes and minarets on the horizon, a few palm trees. Calm and wonder-filled; keep the left half "
               "of the sky fairly empty for a title."},
]

# --- arayüz (UI) görselleri: assets/sprites/ui/ ---
UI_FLAT = "flat front view, perfectly symmetric, game UI asset, crisp clean edges"
CARD = ("A tall game level-select card artwork: an ornate golden pointed arch frame (mihrab-shaped, Islamic "
        "geometric details, thick gold border) that fills almost the whole image, and inside the arch {scene}. "
        "Outside the arch is " + GREEN_BG + ".")
SPRITES += [
    {"name": "ui_logo", "kind": "sprite", "subdir": "ui", "aspect": "16:9", "max_side": 1100,
     "prompt": "A game title logo with exactly this Turkish text on two lines: 'Yıldızların' on the first line and "
               "'Kervanı' on the second line (note the dotless letter ı in both words). Elegant ornate golden serif "
               "lettering with subtle arabesque flourishes, warm gold gradient, thick dark indigo outline and soft "
               "emboss, a small eight-pointed star and a thin crescent ornament above the text. "
               "Spell the words exactly, no other text, " + GREEN_BG + "."},
    {"name": "ui_panel", "kind": "sprite", "subdir": "ui", "aspect": "1:1", "max_side": 512,
     "prompt": "An empty ornate game UI panel: deep indigo (#1B1F3B) fill with very subtle texture, a thin double "
               "gold border with small eight-pointed star ornaments only at the four corners, rectangular with "
               "slightly rounded corners, filling most of the image, the center is plain and empty, " + UI_FLAT +
               ", " + GREEN_BG + "."},
    {"name": "ui_button", "kind": "sprite", "subdir": "ui", "aspect": "21:9", "max_side": 640,
     "prompt": "An empty wide game UI button plate: deep blue (#2E3A6B) fill with a soft lighter top highlight, "
               "thick beveled gold (#F2C94C) border with rounded corners, a tiny diamond ornament at the middle of "
               "the left and right ends, no text, no icon, " + UI_FLAT + ", " + GREEN_BG + "."},
    {"name": "ui_button_gold", "kind": "sprite", "subdir": "ui", "aspect": "21:9", "max_side": 640,
     "prompt": "An empty wide primary game UI button plate: rich warm gold gradient fill (#F2C94C to #C9962E) with a "
               "glossy top highlight, dark indigo (#1B1F3B) outline, thin inner cream line, rounded corners, a tiny "
               "diamond ornament at the middle of the left and right ends, no text, no icon, " + UI_FLAT + ", " +
               GREEN_BG + "."},
    {"name": "ui_round", "kind": "sprite", "subdir": "ui", "aspect": "1:1", "max_side": 256,
     "prompt": "An empty round game UI icon button: a deep indigo disc with a thick beveled gold ring and tiny dots "
               "around the ring, no icon inside, " + UI_FLAT + ", " + GREEN_BG + "."},
    {"name": "ui_icons", "kind": "sheet", "subdir": "ui", "cols": 4, "rows": 1, "aspect": "21:9", "max_side": 160,
     "prompt": "Four simple bold flat game UI icons in one row with wide gaps, left to right: a gear (settings), a "
               "left-pointing arrow (back), a closed padlock, a right-pointing play triangle. Each icon is cream "
               "(#F5ECD7) with a thick dark indigo outline, all the same size, front view, " + GREEN_BG + "."},
    {"name": "card_sam", "kind": "sprite", "subdir": "ui", "aspect": "3:4", "max_side": 520,
     "prompt": CARD.format(scene="the city of Damascus in the year 1100 by day: a great domed mosque with tall "
                                 "minarets, green orchards and a small river, warm sunlight")},
    {"name": "card_bagdat", "kind": "sprite", "subdir": "ui", "aspect": "3:4", "max_side": 520,
     "prompt": CARD.format(scene="Baghdad in the year 1100 in golden afternoon light: round city walls, the Tigris "
                                 "river with small boats, domes and palm trees")},
    {"name": "card_buhara", "kind": "sprite", "subdir": "ui", "aspect": "3:4", "max_side": 520,
     "prompt": CARD.format(scene="Bukhara in the year 1100 at dusk: a tall ornate brick minaret, blue-tiled domes, a "
                                 "caravanserai with camels, the first stars in a purple sky")},
    {"name": "card_semerkant", "kind": "sprite", "subdir": "ui", "aspect": "3:4", "max_side": 520,
     "prompt": CARD.format(scene="Samarkand in the year 1100 at night: turquoise-domed madrasas with mosaic portals, "
                                 "moonlight and warm lanterns")},
    {"name": "card_mekke", "kind": "sprite", "subdir": "ui", "aspect": "3:4", "max_side": 520,
     "prompt": CARD.format(scene="the desert pilgrimage road at night: a small caravan of camels with glowing "
                                 "lanterns walking toward distant dark mountains under a sky full of stars and a "
                                 "crescent moon, no buildings")},
]

SPRITES += [
    {"name": "app_icon_fg", "kind": "sprite", "subdir": "../icon", "aspect": "1:1", "max_side": 900,
     "prompt": "A mobile app icon emblem, bold and readable at small size: a camel seen from the side walking right, "
               "carrying a rider in a cream robe and turban who holds a glowing golden lantern, with a golden "
               "crescent moon and a small eight-pointed star above them. Compact centered composition, thick dark "
               "indigo outlines, no text, " + GREEN_BG + "."},
]


def load_api_key() -> str:
    env = ROOT / ".env"
    if env.exists():
        for line in env.read_text().splitlines():
            if line.strip().startswith("GEMINI_API_KEY="):
                return line.split("=", 1)[1].strip().strip('"').strip("'")
    key = os.environ.get("GEMINI_API_KEY")
    if not key:
        sys.exit("GEMINI_API_KEY bulunamadı (.env ya da ortam değişkeni).")
    return key


def generate(spec: dict, key: str, references: list[Path]) -> bytes:
    text = f"{STYLE}\n\nSubject: {spec['prompt']}"
    parts: list[dict] = []
    for ref in references:
        parts.append({"inlineData": {"mimeType": "image/jpeg" if ref.read_bytes()[:3] == b"\xff\xd8\xff" else "image/png",
                                     "data": base64.b64encode(ref.read_bytes()).decode()}})
    if references:
        text = ("Match the exact art style, outline thickness, shading and palette of the reference image(s), "
                "but draw the new subject described below.\n\n" + text)
    parts.append({"text": text})
    body = {"contents": [{"parts": parts}],
            "generationConfig": {"responseModalities": ["IMAGE"], "imageConfig": {"aspectRatio": spec["aspect"]}}}
    req = urllib.request.Request(ENDPOINT, data=json.dumps(body).encode(), method="POST",
                                 headers={"Content-Type": "application/json", "x-goog-api-key": key})
    try:
        with urllib.request.urlopen(req, timeout=300) as resp:
            data = json.load(resp)
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"HTTP {e.code}: {e.read().decode()[:500]}") from None
    for cand in data.get("candidates", []):
        for part in cand.get("content", {}).get("parts", []):
            if "inlineData" in part:
                return base64.b64decode(part["inlineData"]["data"])
    raise RuntimeError(f"Görsel dönmedi: {json.dumps(data)[:500]}")


# ---------- görsel işleme ----------

def key_green(img: Image.Image) -> np.ndarray:
    """Yeşil zemini şeffaf yapar, kenarlardaki yeşil taşmasını bastırır. RGBA float dizi döner."""
    a = np.asarray(img.convert("RGBA")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    dom = g - np.maximum(r, b)
    alpha = np.clip(1 - (dom - 25) / 65, 0, 1)
    alpha[(dom > 90) & (g > 120)] = 0
    a[..., 1] = np.where(dom > 0, np.minimum(g, np.maximum(r, b)), g)
    a[..., 3] = np.minimum(a[..., 3], alpha * 255)
    return a


def to_image(a: np.ndarray) -> Image.Image:
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def crop_alpha(a: np.ndarray, pad: int = 6) -> np.ndarray:
    ys, xs = np.nonzero(a[..., 3] > 20)
    if len(xs) == 0:
        return a
    return a[max(0, ys.min() - pad):ys.max() + pad + 1, max(0, xs.min() - pad):xs.max() + pad + 1]


def runs(mask: np.ndarray, min_gap: int) -> list[tuple[int, int]]:
    """True olan bölgeleri (başlangıç, bitiş) olarak döndürür; min_gap'ten kısa boşlukları birleştirir."""
    idx = np.nonzero(mask)[0]
    if len(idx) == 0:
        return []
    out = [[idx[0], idx[0]]]
    for i in idx[1:]:
        if i - out[-1][1] <= min_gap:
            out[-1][1] = i
        else:
            out.append([i, i])
    return [(s, e + 1) for s, e in out]


def split_sheet(a: np.ndarray, cols: int, rows: int) -> list[np.ndarray]:
    """Kareleri boşluklara bakarak ayırır; bulamazsa eşit ızgaraya böler."""
    h, w = a.shape[:2]
    solid = a[..., 3] > 40
    row_runs = [r for r in runs(solid.any(axis=1), h // 40) if r[1] - r[0] > h // (rows * 4)]
    frames: list[np.ndarray] = []
    if len(row_runs) == rows:
        for (y0, y1) in row_runs:
            band = a[y0:y1]
            col_runs = [c for c in runs((band[..., 3] > 40).any(axis=0), w // 60) if c[1] - c[0] > w // (cols * 5)]
            if len(col_runs) != cols:
                break
            frames += [band[:, x0:x1] for (x0, x1) in col_runs]
    if len(frames) != cols * rows:
        print(f"    uyarı: kareler boşluktan ayrılamadı ({len(frames)}), eşit ızgaraya bölünüyor")
        cw, ch = w // cols, h // rows
        frames = [a[r * ch:(r + 1) * ch, c * cw:(c + 1) * cw] for r in range(rows) for c in range(cols)]
    return [crop_alpha(f) for f in frames]


def normalize_frames(frames: list[np.ndarray], max_side: int) -> list[Image.Image]:
    """Tüm kareleri aynı tuvale, tabanları ve yatay merkezleri hizalı olarak yerleştirir."""
    # Yatay hizalama: bacaklar oynadıkça sınır kutusu değişir; titremesin diye gövdenin
    # (üst %60) ağırlık merkezine göre hizala.
    def body_cx(f: np.ndarray) -> float:
        top = f[: int(f.shape[0] * 0.6), :, 3]
        xs = np.arange(f.shape[1])
        return float((top.sum(axis=0) * xs).sum() / max(top.sum(), 1))

    cxs = [body_cx(f) for f in frames]
    left = max(cxs)  # her karenin merkezden soluna kalan en geniş pay
    right = max(f.shape[1] - c for f, c in zip(frames, cxs))
    W = int(np.ceil(left + right))
    H = max(f.shape[0] for f in frames)
    out = []
    for f, c in zip(frames, cxs):
        canvas = np.zeros((H, W, 4), np.float32)
        fh, fw = f.shape[:2]
        x = int(round(left - c))
        canvas[H - fh:H, x:x + fw] = f
        out.append(to_image(canvas))
    scale = min(1.0, max_side / max(W, H))
    if scale < 1.0:
        out = [im.resize((round(W * scale), round(H * scale)), Image.LANCZOS) for im in out]
    return out


def make_tileable(a: np.ndarray, frac: float = 0.15) -> np.ndarray:
    """Sağ kenarı sol kenara karıştırıp keser: sonuç yatayda dikişsiz tekrarlar."""
    w = a.shape[1]
    k = int(w * frac)
    ramp = np.linspace(0, 1, k)[None, :, None]
    blended = a[:, w - k:] * (1 - ramp) + a[:, :k] * ramp
    return np.concatenate([blended, a[:, k:w - k]], axis=1)


def process(spec: dict, raw: Path) -> None:
    name, kind = spec["name"], spec["kind"]
    img = Image.open(raw)
    if kind == "sprite":
        out = OUT_DIR / spec.get("subdir", "") / f"{name}.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        im = to_image(crop_alpha(key_green(img)))
        im.thumbnail((spec["max_side"], spec["max_side"]), Image.LANCZOS)
        im.save(out)
    elif kind == "sheet":
        d = OUT_DIR / spec.get("subdir", "anim") / name
        d.mkdir(parents=True, exist_ok=True)
        for old in d.glob("*.png"):
            old.unlink()
        frames = normalize_frames(split_sheet(key_green(img), spec["cols"], spec["rows"]), spec["max_side"])
        for i, f in enumerate(frames):
            f.save(d / f"{name}_{i}.png")
        out = d
    elif kind == "strip":
        a = key_green(img)
        # Katman kenarında yeşilimsi saçak kalmasın: yeşile kaçan yarı saydam pikselleri sil, kenarı 2 px içeri çek.
        rgb = a[..., :3]
        greenish = (rgb[..., 1] > rgb[..., 0] * 0.98) & (rgb[..., 1] > rgb[..., 2] * 1.15) & (a[..., 3] < 250)
        a[..., 3][greenish] = 0
        alpha = Image.fromarray(a[..., 3].astype(np.uint8)).filter(ImageFilter.MinFilter(5))
        a[..., 3] = np.asarray(alpha).astype(np.float32)
        # tamamen boş üst satırları at, alt kenara kadar olan kısmı koru
        rows = np.nonzero((a[..., 3] > 20).any(axis=1))[0]
        a = a[max(0, rows.min() - 4):]
        a = make_tileable(a)
        im = to_image(a)
        w = spec["width"]
        im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
        out = OUT_DIR / "bg" / f"{name}.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        im.save(out)
    else:  # full
        out = OUT_DIR / "bg" / f"{name}.png"
        out.parent.mkdir(parents=True, exist_ok=True)
        img.convert("RGB").resize(spec["size"], Image.LANCZOS).save(out)
    print(f"  -> {out.relative_to(ROOT)}")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", nargs="*")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--process", action="store_true", help="yalnızca ham dosyaları yeniden işle")
    args = ap.parse_args()
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    specs = [s for s in SPRITES if not args.only or s["name"] in args.only]

    if not args.process:
        key = load_api_key()
        lead_raw = RAW_DIR / "lead_camel.png"
        style_ref = RAW_DIR / "portrait_v1" / "caravan.png"  # ilk (dikey) sürümün stil referansı

        def run(spec: dict) -> None:
            raw = RAW_DIR / f"{spec['name']}.png"
            if raw.exists() and not args.force:
                return
            refs = [style_ref] if spec["name"] == "lead_camel" else [lead_raw]
            refs = [r for r in refs if r.exists()]
            print(f"üretiliyor: {spec['name']} ...", flush=True)
            try:
                raw.write_bytes(generate(spec, key, refs))
            except Exception as e:  # biri başarısız olursa diğerleri sürsün
                print(f"  HATA {spec['name']}: {e}")

        first = [s for s in specs if s["name"] == "lead_camel"]
        for s in first:
            run(s)
        with ThreadPoolExecutor(max_workers=4) as pool:
            list(pool.map(run, [s for s in specs if s["name"] != "lead_camel"]))

    for spec in specs:
        raw = RAW_DIR / f"{spec['name']}.png"
        if raw.exists():
            process(spec, raw)


if __name__ == "__main__":
    main()
