"""Yıldızların Kervanı sprite üretici (Nano Banana 3 / gemini-nano-banana-3).

Kullanım:
    tools/.venv/bin/python tools/generate_sprites.py            # eksik olanları üret
    tools/.venv/bin/python tools/generate_sprites.py --only star snake
    tools/.venv/bin/python tools/generate_sprites.py --force    # hepsini yeniden üret

API anahtarı proje kökündeki .env dosyasından (GEMINI_API_KEY) okunur.
Ham çıktı assets/sprites/raw/ altına, şeffaflaştırılmış ve kırpılmış sprite assets/sprites/ altına yazılır.
Stil tutarlılığı: önce `caravan` üretilir, diğer tüm sprite'lar ona referans görsel olarak bakarak üretilir.
"""
from __future__ import annotations

import argparse
import base64
import json
import os
import sys
import urllib.request
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "assets" / "sprites" / "raw"
OUT_DIR = ROOT / "assets" / "sprites"
MODEL = "gemini-nano-banana-3"
ENDPOINT = f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent"

# Sabit stil tarifi: her istemin başına eklenir.
STYLE = (
    "2D mobile game art, clean flat vector style with soft cel shading and subtle grain, "
    "thick smooth dark-indigo outlines (#1B1F3B), warm moonlit night lighting, "
    "set on the Silk Road in the year 1100. Limited palette: night indigo #1B1F3B, deep blue #2E3A6B, "
    "sand #C2A878, warm sand #E0C58F, gold #F2C94C, terracotta #A0522D, palm green #3E7D3E, cream #F5ECD7. "
    "No text, no letters, no watermark, no UI frame. "
    "No depictions of prophets, angels or holy figures; no faces in close-up."
)
SPRITE_RULES = (
    "Single isolated game sprite, centered, fully inside the frame with generous margin, "
    "viewed from a top-down three-quarter angle as in a vertical scrolling game, "
    "on a perfectly flat solid pure green background (#00FF00) with no shadow, gradient or texture on the background, "
    "and no green colors inside the object itself."
)

SPRITES: list[dict] = [
    {"name": "caravan", "aspect": "1:1", "sprite": True,
     "prompt": "Seen from high above and behind (bird's-eye view, camera looking down at about 60 degrees): "
               "a compact caravan of two camels walking AWAY from the viewer, heading straight up toward the top edge "
               "of the image, one camel directly behind the other, we see their backs and humps, not their sides. "
               "The front camel carries a young caravan leader in a cream robe and turban seen from behind, "
               "a brass lantern glowing gold, colorful saddle bags with geometric patterns. "
               "The whole group fits in a roughly square, compact shape."},
    {"name": "water", "aspect": "1:1", "sprite": True,
     "prompt": "A leather waterskin next to a small terracotta water jug with a few sparkling water droplets."},
    {"name": "date", "aspect": "1:1", "sprite": True,
     "prompt": "A shiny cluster of ripe brown dates on a small golden stem, appetizing."},
    {"name": "star", "aspect": "1:1", "sprite": True,
     "prompt": "A glowing golden eight-pointed Islamic geometric star, radiant, gentle soft glow halo."},
    {"name": "sandstorm", "aspect": "1:1", "sprite": True,
     "prompt": "A swirling round sandstorm cloud of tan and sand-colored dust spirals, menacing but stylized."},
    {"name": "snake", "aspect": "1:1", "sprite": True,
     "prompt": "A coiled sand-colored desert viper with terracotta markings, raised head, stylized and readable, not gory."},
    {"name": "bandit_camp", "aspect": "1:1", "sprite": True,
     "prompt": "A small bandit camp: a dark ragged tent, a crackling campfire and scattered crates and spears, no people."},
    {"name": "bg_desert_night", "aspect": "9:16", "sprite": False,
     "prompt": "Full-screen vertical game background seen from above: dark night desert sand dunes with gentle ripples, "
               "subtle moonlight, a few scattered small rocks and dry shrubs at the edges, the center kept calm and empty "
               "so gameplay objects stay readable, low contrast."},
    {"name": "bg_menu", "aspect": "9:16", "sprite": False,
     "prompt": "Vertical title-screen illustration: a deep starry night sky with a bright Milky Way filling the upper half, "
               "and in the lower third a distant silhouette of a camel caravan crossing dunes toward a faraway city with domes "
               "and minarets on the horizon. Calm, wonder-filled, leave empty sky space at the top for a title."},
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


def generate(spec: dict, key: str, reference: Path | None) -> bytes:
    text = f"{STYLE}\n\n{SPRITE_RULES if spec['sprite'] else ''}\n\nSubject: {spec['prompt']}"
    parts: list[dict] = []
    if reference is not None:
        parts.append({"inlineData": {"mimeType": "image/png",
                                     "data": base64.b64encode(reference.read_bytes()).decode()}})
        text = ("Match the exact art style, outline thickness, shading and palette of the reference image, "
                "but draw a completely different subject.\n\n" + text)
    parts.append({"text": text})
    body = {
        "contents": [{"parts": parts}],
        "generationConfig": {"responseModalities": ["IMAGE"], "imageConfig": {"aspectRatio": spec["aspect"]}},
    }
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


def key_out_green(src: Path, dst: Path, max_side: int = 512) -> None:
    """Yeşil zemini şeffaf yapar, yeşil taşmasını giderir, nesneye kırpar, en uzun kenarı max_side'a indirir."""
    img = Image.open(src).convert("RGBA")
    px = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            dominance = g - max(r, b)
            if dominance > 90 and g > 120:
                px[x, y] = (0, 0, 0, 0)
            elif dominance > 25:
                # kenar pikseli: yarı saydam yap ve yeşili bastır
                alpha = max(0, min(255, int(255 * (1 - (dominance - 25) / 65))))
                px[x, y] = (r, min(g, max(r, b)), b, min(a, alpha))
    bbox = img.getbbox()
    if bbox:
        pad = 8
        img = img.crop((max(0, bbox[0] - pad), max(0, bbox[1] - pad), min(w, bbox[2] + pad), min(h, bbox[3] + pad)))
    img.thumbnail((max_side, max_side), Image.LANCZOS)
    img.save(dst)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", nargs="*", help="yalnızca bu adları üret")
    ap.add_argument("--force", action="store_true", help="var olanları da yeniden üret")
    args = ap.parse_args()

    key = load_api_key()
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    reference = RAW_DIR / "caravan.png"
    for spec in SPRITES:
        name = spec["name"]
        if args.only and name not in args.only:
            continue
        raw = RAW_DIR / f"{name}.png"
        if raw.exists() and not args.force:
            print(f"atlandı (var): {name}")
        else:
            ref = reference if name != "caravan" and reference.exists() else None
            print(f"üretiliyor: {name}{' (referanslı)' if ref else ''} ...", flush=True)
            try:
                raw.write_bytes(generate(spec, key, ref))
            except Exception as e:  # bir sprite başarısız olursa diğerleri sürsün
                print(f"  HATA {name}: {e}")
                continue
        out = OUT_DIR / f"{name}.png"
        if spec["sprite"]:
            key_out_green(raw, out)
        else:
            Image.open(raw).convert("RGB").resize((1080, 1920), Image.LANCZOS).save(out)
        print(f"  -> {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
