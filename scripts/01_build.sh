#!/usr/bin/env bash
# يجيب مصدر uYouPlus ويبني الـdylib من الصفر
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$KIT_DIR/config.env"
export THEOS="${THEOS:-$HOME/theos}"

if [ ! -d "$THEOS" ]; then
  echo "[!] theos مو مثبّت. شغّل scripts/00_setup_wsl.sh أول."
  exit 1
fi

SRC_DIR="$HOME/uYouPlus"
echo "[*] جلب مصدر uYouPlus..."
if [ ! -d "$SRC_DIR" ]; then
  git clone --recursive "$UYOUPLUS_REPO" "$SRC_DIR"
else
  git -C "$SRC_DIR" pull --recurse-submodules || true
  git -C "$SRC_DIR" submodule update --init --recursive
fi

cd "$SRC_DIR"
echo "[*] تنظيف..."
make clean || true

echo "[*] بناء الـdylib (scheme=$PACKAGE_SCHEME)..."
make package THEOS_PACKAGE_SCHEME="$PACKAGE_SCHEME" FINALPACKAGE=1

# حدّد موقع الـdylib المبني
DYLIB=$(find "$SRC_DIR/.theos/obj" -name 'uYouPlus.dylib' 2>/dev/null | head -n1 || true)
if [ -z "$DYLIB" ]; then
  DYLIB=$(find "$SRC_DIR" -name 'uYouPlus.dylib' 2>/dev/null | head -n1 || true)
fi

if [ -z "$DYLIB" ]; then
  echo "[!] ما لقيت uYouPlus.dylib بعد البناء. راجع مخرجات make فوق."
  exit 1
fi

mkdir -p "$KIT_DIR/build/artifacts"
cp "$DYLIB" "$KIT_DIR/build/artifacts/uYouPlus.dylib"

# انسخ uYou dependency + أي appex
UYOU=$(find "$SRC_DIR" -name 'uYou.dylib' 2>/dev/null | head -n1 || true)
[ -n "$UYOU" ] && cp "$UYOU" "$KIT_DIR/build/artifacts/uYou.dylib"

find "$SRC_DIR" -name '*.appex' -maxdepth 6 2>/dev/null | while read -r ax; do
  cp -R "$ax" "$KIT_DIR/build/artifacts/" 2>/dev/null || true
done

echo
echo "[✓] البناء خلص. الـartifacts في: $KIT_DIR/build/artifacts/"
ls -la "$KIT_DIR/build/artifacts/"
echo
echo "    الخطوة الجاية: حط IPA يوتيوب مفكوك في build/YouTube.ipa ثم شغّل scripts/02_inject.sh"
