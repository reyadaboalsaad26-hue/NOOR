# 🕌 Sajdah – دليل النشر السحابي (Cloud Deployment Guide)

## 📋 المحتويات
1. [رفع المشروع إلى GitHub](#1-رفع-المشروع-إلى-github)
2. [فتح المشروع على Project IDX](#2-فتح-المشروع-على-project-idx)
3. [بناء الـ APK أونلاين](#3-بناء-الـ-apk-أونلاين)
4. [استخراج الـ APK من IDX](#4-استخراج-الـ-apk-من-idx)
5. [بديل: FlutLab (نقرتين فقط)](#5-بديل-flutlab-نقرتين-فقط)

---

## 1. رفع المشروع إلى GitHub

```bash
# (شغّل هذه الأوامر في أي Terminal على جهازك)
cd F:\NOOR\sajdah_app

git init
git add .
git commit -m "🎉 Initial release: Sajdah prayer app"
git branch -M main
git remote add origin https://github.com/<اسم-مستخدمك>/sajdah_app.git
git push -u origin main
```

> **بديل بدون Git:** اضغط على الرابط https://github.com/new وأنشئ مستودعاً جديداً اسمه `sajdah_app`، ارفع الملفات بسحبها وإفلاتها (Drag & Drop) في صفحة GitHub.

---

## 2. فتح المشروع على Project IDX

### 2.1 ادخل على IDX
- افتح الرابط: **[https://idx.dev](https://idx.dev)**
- سجّل الدخول بحساب Google (Gmail).

### 2.2 أنشئ مساحة عمل جديدة
1. اضغط على **"Create a new workspace"** (أو "+").
2. اختر **"Import from GitHub"**.
3. اكتب رابط المستودع: `https://github.com/<اسمك>/sajdah_app`
4. اضغط **"Create"**.

### 2.3 انتظر التجهيز
- IDX حيجهز البيئة تلقائياً (Flutter SDK, Android SDK, Java 17).
- أول مرة تستغرق 2-5 دقائق. بعدها بتظهر لك واجهة VS Code في المتصفح.
- افتح **Terminal** (Ctrl+`) وشوف ملفات المشروع.

---

## 3. بناء الـ APK أونلاين

### 3.1 التأكد من كل حاجة
في Terminal IDX اكتب:

```bash
flutter doctor
```

تأكد إن كل شيء أخضر (Android toolchain, Flutter, etc).

### 3.2 تحميل الحزم
```bash
flutter pub get
```

### 3.3 بناء الـ APK
```bash
flutter build apk --release --split-per-abi
```

> هذا الأمر ينتج **3 ملفات APK** — كل واحد مخصص لمعالج هاتف معين.

### 3.4 (اختياري) تحسين الحجم
```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=debug-info
```

---

## 4. استخراج الـ APK من IDX

بعد نجاح البناء، الـ APK يتولد في هذا المسار داخل IDX:

```
sajdah_app/build/app/outputs/flutter-apk/
├── app-arm64-v8a-release.apk   ★ الأفضل لجميع الهواتف الحديثة
├── app-armeabi-v7a-release.apk   للهواتف القديمة
└── app-x86_64-release.apk        للمحاكي فقط
```

### طريقتين لتحميل الـ APK:

**الطريقة 1: التحميل المباشر من IDX**
- في متصفح الملفات على اليسار، اذهب إلى `build/app/outputs/flutter-apk/`
- كليك يمين على الملف > **Download**

**الطريقة 2: مشاركة رابط مباشر**
```bash
# إنشاء رابط تحميل مباشر (إذا كان IDX يدعمه)
```

---

## 5. بديل: FlutLab (نقرتين فقط)

لو حابب طريقة أسرع بدون تعقيد:

1. ادخل على: **[https://flutlab.io](https://flutlab.io)**
2. سجّل (Google أو GitHub).
3. اضغط **"Create New Project"** > **"Import from GitHub"**.
4. ضع رابط المستودع.
5. من القائمة اليمين اختر **"Build APK"** > **"Release"**.
6. انتظر دقيقة وراح يظهر لك زر **Download**.

---

## ⚠️ ملاحظات مهمة

| المشكلة | الحل |
|---------|------|
| **Google Maps API Key** ناقص | استبدل `YOUR_GOOGLE_MAPS_API_KEY_HERE` في `AndroidManifest.xml` |
| **firebase_auth** مش موجود | استخدمناهاش — التطبيق شغال أوفلاين 100% |
| **Web Preview مش شغال** | بعض المكتبات (مثل `flutter_local_notifications`) ماتشتغلش على Web. عادي — الهدف Android APK. |
| **الملفات كبيرة** | تم إزالة المكتبات غير الضرورية (`google_maps`, `dio`, `home_widget`) لتخفيف الحجم |

---

## 🚀 بعد ما تنزل الـ APK

1. افتح الملف على الموبايل (Android).
2. امنح صلاحية التثبيت من مصادر خارجية (لو أول مرة).
3. استمتع بالتطبيق! 🎉

> سجدة — تطبيق الصلاة الذكي | Sajdah © 2026
