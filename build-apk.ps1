# ============================================================
# Builder ERP - Flutter APK Build Script for Windows
# Run this in PowerShell: .\build-apk.ps1
# ============================================================

$ErrorActionPreference = "Stop"
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Builder ERP - APK Build Script" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# --- CONFIG ---
$FLUTTER_APP_PATH = "$PSScriptRoot\builder-mob-app"
$API_URL = "http://192.168.1.100:8000/api"  # <-- CHANGE THIS to your server IP

# --- Step 1: Check Flutter ---
Write-Host "[1/6] Checking Flutter installation..." -ForegroundColor Yellow
$flutterPath = $null
try {
    $flutterPath = (Get-Command flutter -ErrorAction SilentlyContinue).Source
} catch {}

if (-not $flutterPath) {
    Write-Host "  Flutter NOT found. Installing via winget..." -ForegroundColor Red

    # Try winget first
    try {
        winget install --id Google.Flutter --accept-package-agreements --accept-source-agreements
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "User") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "Machine")
    } catch {
        Write-Host ""
        Write-Host "  AUTO-INSTALL FAILED. Please install Flutter manually:" -ForegroundColor Red
        Write-Host "  1. Download from: https://docs.flutter.dev/get-started/install/windows" -ForegroundColor White
        Write-Host "  2. Extract to C:\flutter" -ForegroundColor White
        Write-Host "  3. Add C:\flutter\bin to your PATH" -ForegroundColor White
        Write-Host "  4. Run this script again" -ForegroundColor White
        Write-Host ""
        Read-Host "Press Enter to exit"
        exit 1
    }
}

# Verify flutter works
try {
    $flutterVersion = flutter --version 2>&1 | Select-Object -First 1
    Write-Host "  OK: $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "  Flutter command failed. Please restart PowerShell and try again." -ForegroundColor Red
    exit 1
}

# --- Step 2: Check Android SDK ---
Write-Host "[2/6] Checking Android SDK..." -ForegroundColor Yellow
$androidHome = $env:ANDROID_HOME
if (-not $androidHome) {
    $androidHome = $env:ANDROID_SDK_ROOT
}
if (-not $androidHome) {
    # Common default locations
    $defaultPaths = @(
        "$env:LOCALAPPDATA\Android\Sdk",
        "$env:USERPROFILE\AppData\Local\Android\Sdk",
        "C:\Android\Sdk",
        "$env:ProgramFiles\Android\Sdk"
    )
    foreach ($p in $defaultPaths) {
        if (Test-Path $p) {
            $androidHome = $p
            $env:ANDROID_HOME = $p
            break
        }
    }
}

if ($androidHome -and (Test-Path $androidHome)) {
    Write-Host "  OK: Android SDK at $androidHome" -ForegroundColor Green
} else {
    Write-Host "  WARNING: Android SDK not found." -ForegroundColor Yellow
    Write-Host "  Install Android Studio from: https://developer.android.com/studio" -ForegroundColor White
    Write-Host "  Or install SDK via command line tools." -ForegroundColor White
    Write-Host "  Continuing anyway (flutter might have its own SDK)..." -ForegroundColor Yellow
}

# --- Step 3: Update API URL ---
Write-Host "[3/6] Setting API URL..." -ForegroundColor Yellow
$configFile = "$FLUTTER_APP_PATH\lib\config\app_config.dart"
if (Test-Path $configFile) {
    $content = Get-Content $configFile -Raw
    # Ask user for API URL
    Write-Host "  Current API URL in config: " -NoNewline
    $currentUrl = [regex]::Match($content, "baseUrl = '([^']+)'").Groups[1].Value
    Write-Host $currentUrl -ForegroundColor Cyan

    $newUrl = Read-Host "  Enter your API URL (press Enter to keep current)"
    if ($newUrl -and $newUrl -ne "") {
        $content = $content -replace "baseUrl = '[^']+'", "baseUrl = '$newUrl'"
        Set-Content $configFile $content -NoNewline
        Write-Host "  Updated to: $newUrl" -ForegroundColor Green
    } else {
        Write-Host "  Keeping: $currentUrl" -ForegroundColor Green
    }
} else {
    Write-Host "  Config file not found at: $configFile" -ForegroundColor Red
    exit 1
}

# --- Step 4: Flutter pub get ---
Write-Host "[4/6] Installing dependencies (flutter pub get)..." -ForegroundColor Yellow
Set-Location $FLUTTER_APP_PATH

# Create a minimal android project if it doesn't exist
if (-not (Test-Path "$FLUTTER_APP_PATH\android")) {
    Write-Host "  Android folder missing. Creating Flutter project structure..." -ForegroundColor Yellow
    flutter create --org com.builder.erp --project-name builder_app .
}

flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "  flutter pub get failed!" -ForegroundColor Red
    exit 1
}
Write-Host "  OK: Dependencies installed" -ForegroundColor Green

# --- Step 5: Build APK ---
Write-Host "[5/6] Building APK (this may take a few minutes)..." -ForegroundColor Yellow
Write-Host "  Building release APK..." -ForegroundColor White

flutter build apk --release --no-tree-shake-icons
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Release build failed. Trying debug build..." -ForegroundColor Yellow
    flutter build apk --debug
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  Build failed!" -ForegroundColor Red
        Write-Host "  Run 'flutter doctor' to check setup issues." -ForegroundColor Yellow
        flutter doctor
        exit 1
    }
    $apkPath = "$FLUTTER_APP_PATH\build\app\outputs\flutter-apk\app-debug.apk"
} else {
    $apkPath = "$FLUTTER_APP_PATH\build\app\outputs\flutter-apk\app-release.apk"
}

# --- Step 6: Copy APK to Desktop ---
Write-Host "[6/6] Copying APK..." -ForegroundColor Yellow
$desktopPath = [System.Environment]::GetFolderPath("Desktop")
$destFile = "$desktopPath\BuilderERP.apk"

if (Test-Path $apkPath) {
    Copy-Item $apkPath $destFile -Force
    $apkSize = [math]::Round((Get-Item $destFile).Length / 1MB, 2)

    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  BUILD SUCCESSFUL!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  APK Location: $destFile" -ForegroundColor White
    Write-Host "  APK Size: ${apkSize} MB" -ForegroundColor White
    Write-Host ""
    Write-Host "  To install on your phone:" -ForegroundColor Cyan
    Write-Host "  1. Transfer BuilderERP.apk from Desktop to your phone" -ForegroundColor White
    Write-Host "  2. Enable 'Install from Unknown Sources' in Settings" -ForegroundColor White
    Write-Host "  3. Open the APK file on your phone to install" -ForegroundColor White
    Write-Host ""
    Write-Host "  Login Credentials:" -ForegroundColor Cyan
    Write-Host "  Phone: 0300-0000001  PIN: 1234 (Admin)" -ForegroundColor White
    Write-Host "  Phone: 0300-0000002  PIN: 5678 (Manager)" -ForegroundColor White
    Write-Host "  Phone: 0300-1234567  PIN: 1111 (Client)" -ForegroundColor White
    Write-Host ""

    # Open Desktop folder
    explorer.exe $desktopPath
} else {
    Write-Host "  APK file not found at: $apkPath" -ForegroundColor Red
    Write-Host "  Check build output above for errors." -ForegroundColor Yellow
}

Set-Location $PSScriptRoot
Read-Host "`nPress Enter to exit"
