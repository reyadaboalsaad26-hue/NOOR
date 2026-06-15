# ────────────────────────────────────────────────
# Build Script – Sajdah Prayer App (Release APKs)
# ────────────────────────────────────────────────
# شغّل الملف بالضغط كليك يمين > Run with PowerShell
# أو في Terminal:  powershell -ExecutionPolicy Bypass .\BUILD_APK.ps1
# ────────────────────────────────────────────────

Write-Host "=== Sajdah App – Building Release APKs ===" -ForegroundColor Cyan

# 1) التأكد من وجود Flutter
$flutterPath = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutterPath) {
    Write-Host "[ERROR] Flutter not found. Install from https://docs.flutter.dev/get-started/install/windows" -ForegroundColor Red
    exit 1
}

# 2) توليد Gradle Wrapper إذا مش موجود
if (-not (Test-Path "gradlew.bat")) {
    Write-Host "[1/5] Generating Gradle wrapper..." -ForegroundColor Yellow
    flutter create --platforms android . --project-name sajdah_app 2>$null
}

# 3) تنظيف
Write-Host "[2/5] Cleaning..." -ForegroundColor Yellow
flutter clean

# 4) تحميل الحزم
Write-Host "[3/5] Fetching packages..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] flutter pub get failed" -ForegroundColor Red
    exit 1
}

# 5) تحليل الأكواد
Write-Host "[4/5] Analyzing..." -ForegroundColor Yellow
flutter analyze
if ($LASTEXITCODE -ne 0) {
    Write-Host "[WARNING] Analyze found issues – check output above" -ForegroundColor Magenta
}

# 6) بناء APK
Write-Host "[5/5] Building APKs..." -ForegroundColor Green
Write-Host "  (this may take 5-15 minutes)" -ForegroundColor Gray
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/debug-info

# 7) النتيجة
if ($LASTEXITCODE -eq 0) {
    Write-Host "`n=== BUILD SUCCESS ===" -ForegroundColor Green
    Write-Host "APK files:" -ForegroundColor Cyan
    Get-ChildItem -Path "build\app\outputs\flutter-apk" -Filter "*.apk" | ForEach-Object {
        $size = "{0:N2} MB" -f ($_.Length / 1MB)
        Write-Host "  ✓ $($_.Name)  ($size)" -ForegroundColor Green
    }
    Write-Host "`nInstall directly via USB:" -ForegroundColor Cyan
    Write-Host "  flutter install" -ForegroundColor White
} else {
    Write-Host "`n=== BUILD FAILED ===" -ForegroundColor Red
    Write-Host "Check errors above." -ForegroundColor Red
}
