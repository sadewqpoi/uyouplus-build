#!/usr/bin/env bash
# يحقن الـdylib المبني داخل IPA يوتيوب المفكوك وينتج IPA قابل للتنزيل
set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$KIT_DIR/config.env"
cd "$KIT_DIR"

if ! command -v cyan >/dev/null 2>&1; then
  echo "[!] cyan مو مثبّت. شغّل scripts/00_setup_wsl.sh أول."
  exit 1
fi

if [ ! -f "$INPUT_IPA" ]; then
  echo "[!] ما لقيت $INPUT_IPA"
  echo "    حط IPA يوتيوب مفكوك التشفير باسم YouTube.ipa داخل مجلد build/"
  exit 1
fi

ART="$KIT_DIR/build/artifacts"
if [ ! -f "$ART/uYouPlus.dylib" ]; then
  echo "[!] ما لقيت الـdylib المبني. شغّل scripts/01_build.sh أول."
  exit 1
fi

# اجمع ملفات الحقن
INJECT=("$ART/uYouPlus.dylib")
[ -f "$ART/uYou.dylib" ] && INJECT+=("$ART/uYou.dylib")
for ax in "$ART"/*.appex; do
  [ -e "$ax" ] && INJECT+=("$ax")
done

echo "[*] حقن داخل $INPUT_IPA ..."
echo "    ملفات: ${INJECT[*]}"

cyan -i "$INPUT_IPA" -o "$OUTPUT_IPA" -uwsf -f "${INJECT[@]}"

echo
echo "[✓] خلص: $OUTPUT_IPA"
echo
echo "    انسخه لويندوز:"
echo "    cp \"$OUTPUT_IPA\" /mnt/c/Users/<اسمك>/Downloads/"
echo
echo "    ثم نزّله بـSideStore على الآيفون ووقّعه بـApple ID مجاني."
