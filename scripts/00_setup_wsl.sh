#!/usr/bin/env bash
# يثبّت theos + التولتشين + كل الأدوات داخل Ubuntu/WSL
# شغّله مرة وحدة فقط
set -euo pipefail

echo "[*] تثبيت الاعتماديات..."
sudo apt update
sudo apt install -y build-essential fakeroot rsync curl perl git zip unzip \
                    python3 python3-pip libtinfo5 || \
sudo apt install -y build-essential fakeroot rsync curl perl git zip unzip python3 python3-pip

echo "[*] تثبيت theos (يجيب التولتشين + SDKs تلقائياً)..."
if [ ! -d "$HOME/theos" ]; then
  export THEOS=$HOME/theos
  bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
else
  echo "    theos موجود مسبقاً في ~/theos"
fi

# ثبّت THEOS في البيئة بشكل دائم
if ! grep -q 'export THEOS=' "$HOME/.bashrc"; then
  echo 'export THEOS=$HOME/theos' >> "$HOME/.bashrc"
fi
export THEOS=$HOME/theos

echo "[*] التأكد من وجود الـSDKs..."
if ! ls "$THEOS"/sdks/iPhoneOS*.sdk >/dev/null 2>&1; then
  echo "    تنزيل الـSDKs..."
  git clone --depth=1 https://github.com/theos/sdks.git "$THEOS/sdks"
fi

echo "[*] تثبيت cyan (أداة الحقن)..."
pip3 install --force-reinstall --break-system-packages \
  https://github.com/asdfzxcvbn/pyzule-rw/archive/main.zip 2>/dev/null || \
pip3 install --force-reinstall \
  https://github.com/asdfzxcvbn/pyzule-rw/archive/main.zip

echo
echo "[✓] التجهيز خلص. سكّر الطرفية وافتحها من جديد، ثم شغّل scripts/01_build.sh"
