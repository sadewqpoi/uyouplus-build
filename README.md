# عدّة بناء uYouPlus — يوتيوب معدّل للآيفون (iOS 18.5 / sideload)

عدّة جاهزة تبني يوتيوب معدّل (حجب إعلانات، تشغيل بالخلفية، PiP، SponsorBlock, تحميل)
من **المصدر** على ويندوز عبر WSL2، وتنتج IPA تنزّله بـSideStore.

## الجهاز المستهدف
- iPhone 13 Pro — iOS 18.5 (بدون جلبريك، بدون TrollStore)
- التوقيع: SideStore بـApple ID مجاني (تجديد أوتوماتيك كل 7 أيام)

---

## الترتيب

### 0) جهّز WSL2 (مرة وحدة، في PowerShell أدمن على ويندوز)
```powershell
wsl --install -d Ubuntu
```
أعد التشغيل، افتح Ubuntu، سوّ يوزر.

### 1) انسخ العدّة لداخل WSL
من داخل Ubuntu:
```bash
cp -r /mnt/c/Users/<اسمك>/Downloads/uyouplus-build-kit ~/
cd ~/uyouplus-build-kit
chmod +x scripts/*.sh
```

### 2) ثبّت كل الأدوات
```bash
./scripts/00_setup_wsl.sh
```
سكّر الطرفية وافتحها من جديد بعد ما يخلص.

### 3) اضبط النسخة
عدّل `config.env` → حط `YOUTUBE_VERSION` اللي تبي (لازم يطابق نسخة IPA اللي بتجيبه).

### 4) ابنِ الـdylib من المصدر
```bash
cd ~/uyouplus-build-kit
./scripts/01_build.sh
```
يطلّع الـartifacts في `build/artifacts/`.

### 5) وفّر IPA يوتيوب مفكوك التشفير
حط `YouTube.ipa` (مفكوك، نفس رقم النسخة) في مجلد `build/`.
> هذا الملف الوحيد اللي لازم تجيبه بنفسك — مشفّر بحقوق، ما ينحزم مع العدّة.

### 6) احقن → أنتج IPA
```bash
./scripts/02_inject.sh
```
الناتج: `build/uYouPlus.ipa`

### 7) نزّله على الآيفون
```bash
cp build/uYouPlus.ipa /mnt/c/Users/<اسمك>/Downloads/
```
- جهّز SideStore (توصيل الآيفون بالكمبيوتر أول مرة لتجهيز pairing + anisette).
- SideStore على الآيفون → **+** → اختر `uYouPlus.ipa`.
- فعّل **Background Refresh** عشان يجدّد التوقيع تلقائياً.

---

## بديل بدون WSL — بناء سحابي
لو التولتشين المحلي عطّلك: استخدم `github-actions/build.yml`.
افرِك `qnblackcat/uYouPlus` على حسابك، حط الملف تحت `.github/workflows/`،
شغّل الـworkflow، وينبني من نفس المصدر على ماك-سحابي ويعطيك IPA للتحميل. ثم الخطوة 7.

---

## محتويات العدّة
```
uyouplus-build-kit/
├── README.md
├── config.env                  إعدادات النسخ والمسارات
├── scripts/
│   ├── 00_setup_wsl.sh         theos + toolchain + SDKs + cyan
│   ├── 01_build.sh             بناء الـdylib من المصدر
│   └── 02_inject.sh            حقن الـdylib في IPA
├── github-actions/
│   └── build.yml               مسار البناء السحابي البديل
└── build/
    └── PUT_YOUTUBE_IPA_HERE.txt مكان IPA اليوتيوب
```

## ملاحظات
- شهادة Apple ID المجانية تنتهي كل 7 أيام؛ SideStore بالـBackground Refresh يجدّدها لحاله.
- لو بغيت توقيع سنة بدون تجديد أسبوعي: حساب مطوّر Apple مدفوع ($99/سنة).
- النسخة والميزات تتبع مستودع uYouPlus الأصلي — راجع README حقه للنسخ المدعومة.
