#!/usr/bin/env bash
# Oyunun web sürümünü çıkarır ve GitHub Pages'e (gh-pages dalı) yayımlar.
# Adres: https://emrahatalay.github.io/yildizlarin-kervani/
# Kullanım: tools/publish_web.sh            (çıkar + yayımla)
#           tools/publish_web.sh --no-push  (yalnız build/web'e çıkar)
# Tek iş parçacıklı (nothreads) şablon kullanılır: GitHub Pages COOP/COEP başlığı göndermediği için
# çok iş parçacıklı sürüm orada ve başka sitelerdeki iframe içinde çalışmaz.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
OUT="$ROOT/build/web"

rm -rf "$OUT" && mkdir -p "$OUT"
"$GODOT" --headless --path "$ROOT" --export-release "Web" "$OUT/index.html"
touch "$OUT/.nojekyll"
echo "Web çıktısı: $OUT ($(du -sh "$OUT" | cut -f1))"

[[ "${1:-}" == "--no-push" ]] && exit 0

PAGES="$(mktemp -d)"
trap 'rm -rf "$PAGES"' EXIT
cd "$PAGES"
git init -q -b gh-pages
cp -R "$OUT"/. .
git add -A
git -c user.name="$(git -C "$ROOT" config user.name)" -c user.email="$(git -C "$ROOT" config user.email)" \
  commit -q -m "Web sürümü: $(git -C "$ROOT" rev-parse --short HEAD)"
# gh-pages yalnız son sürümü tutar; geçmiş birikip depoyu şişirmesin diye zorla gönderilir.
git push -q -f "$(git -C "$ROOT" remote get-url origin)" gh-pages
echo "Yayımlandı: https://emrahatalay.github.io/yildizlarin-kervani/"
