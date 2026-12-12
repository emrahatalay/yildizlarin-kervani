#!/bin/zsh
# İmzalı release APK derler. Keystore şifresi gizli olarak sorulur; hiçbir dosyaya yazılmaz.
# Kullanım: tools/export_release.sh
set -e
cd "$(dirname "$0")/.."

GODOT="/Applications/Godot_mono.app/Contents/MacOS/Godot"
KEYSTORE="$HOME/keystores/yildizlarin_kervani_release.keystore"
OUT="build/android/YildizlarinKervani-release.apk"

[[ -f "$KEYSTORE" ]] || { echo "Keystore bulunamadı: $KEYSTORE"; exit 1; }

read -s "PASS?Keystore şifresi: "
echo

export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$KEYSTORE"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="kervan"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$PASS"
unset PASS

mkdir -p build/android
"$GODOT" --headless --path . --export-release "Android" "$OUT" 2>&1 \
  | grep -E "ERROR|DONE|Signed|keystore" | grep -v shutdown_adb || true

unset GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
ls -lh "$OUT"
