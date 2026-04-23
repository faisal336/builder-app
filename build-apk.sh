#!/bin/bash
# ============================================================
# Builder ERP - Flutter APK Build Script for Ubuntu/WSL
# Run: chmod +x build-apk.sh && ./build-apk.sh
# ============================================================

set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$SCRIPT_DIR/builder-mob-app"
FLUTTER_DIR="$HOME/flutter"
ANDROID_SDK="$HOME/Android/Sdk"

echo ""
echo "========================================"
echo "  Builder ERP - APK Build Script (WSL)"
echo "========================================"
echo ""

# --- Step 1: Install Java ---
echo "[1/7] Checking Java..."
if command -v java &>/dev/null; then
    echo "  ✓ Java found: $(java -version 2>&1 | head -1)"
else
    echo "  Installing Java JDK 17..."
    sudo apt-get update -qq
    sudo apt-get install -y -qq openjdk-17-jdk unzip wget curl zip git > /dev/null 2>&1
    echo "  ✓ Java installed"
fi
export JAVA_HOME=$(dirname $(dirname $(readlink -f $(which java))))

# --- Step 2: Install Android SDK ---
echo "[2/7] Checking Android SDK..."
if [ ! -d "$ANDROID_SDK/cmdline-tools" ]; then
    echo "  Installing Android SDK command-line tools..."
    mkdir -p "$ANDROID_SDK/cmdline-tools"
    cd /tmp

    CMDLINE_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
    if [ ! -f cmdline-tools.zip ]; then
        wget -q "$CMDLINE_URL" -O cmdline-tools.zip
    fi
    unzip -qo cmdline-tools.zip -d "$ANDROID_SDK/cmdline-tools"
    mv "$ANDROID_SDK/cmdline-tools/cmdline-tools" "$ANDROID_SDK/cmdline-tools/latest" 2>/dev/null || true

    echo "  ✓ Android command-line tools installed"
else
    echo "  ✓ Android SDK found at $ANDROID_SDK"
fi

export ANDROID_HOME="$ANDROID_SDK"
export ANDROID_SDK_ROOT="$ANDROID_SDK"
export PATH="$ANDROID_SDK/cmdline-tools/latest/bin:$ANDROID_SDK/platform-tools:$PATH"

# Accept licenses and install required SDK packages
echo "  Installing Android SDK packages (build-tools, platform)..."
yes | sdkmanager --licenses > /dev/null 2>&1 || true
sdkmanager "platforms;android-34" "build-tools;34.0.0" "platform-tools" > /dev/null 2>&1 || true
echo "  ✓ Android SDK packages ready"

# --- Step 3: Install Flutter ---
echo "[3/7] Checking Flutter..."
if [ -d "$FLUTTER_DIR" ] && [ -f "$FLUTTER_DIR/bin/flutter" ]; then
    echo "  ✓ Flutter found at $FLUTTER_DIR"
else
    echo "  Installing Flutter SDK..."
    cd /tmp
    FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.5-stable.tar.xz"
    if [ ! -f flutter_linux.tar.xz ]; then
        wget -q "$FLUTTER_URL" -O flutter_linux.tar.xz
        echo "  Downloaded Flutter SDK"
    fi
    tar -xf flutter_linux.tar.xz -C "$HOME/"
    echo "  ✓ Flutter installed at $FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"

# Configure Flutter
flutter config --android-sdk "$ANDROID_SDK" > /dev/null 2>&1 || true
flutter config --no-analytics > /dev/null 2>&1 || true

echo "  $(flutter --version 2>&1 | head -1)"

# --- Step 4: Set API URL ---
echo "[4/7] Setting API URL..."
CONFIG_FILE="$APP_DIR/lib/config/app_config.dart"
CURRENT_URL=$(grep -oP "baseUrl = '([^']+)'" "$CONFIG_FILE" | grep -oP "'[^']+'" | tr -d "'")
echo "  Current API URL: $CURRENT_URL"
echo ""
read -p "  Enter your API URL (or press Enter to keep current): " NEW_URL
if [ -n "$NEW_URL" ]; then
    sed -i "s|baseUrl = '.*'|baseUrl = '$NEW_URL'|" "$CONFIG_FILE"
    echo "  ✓ Updated to: $NEW_URL"
else
    echo "  ✓ Keeping: $CURRENT_URL"
fi

# --- Step 5: Create Android project if missing ---
echo "[5/7] Checking project structure..."
cd "$APP_DIR"

if [ ! -d "$APP_DIR/android" ]; then
    echo "  Creating Android project structure..."
    flutter create --org com.builder.erp --project-name builder_app .
    echo "  ✓ Android project created"
else
    echo "  ✓ Android project exists"
fi

# --- Step 6: Install dependencies ---
echo "[6/7] Installing dependencies..."
flutter pub get
echo "  ✓ Dependencies installed"

# --- Step 7: Build APK ---
echo "[7/7] Building APK (this takes a few minutes)..."
echo ""

flutter build apk --release --no-tree-shake-icons 2>&1
BUILD_RESULT=$?

if [ $BUILD_RESULT -ne 0 ]; then
    echo "  Release build failed. Trying debug build..."
    flutter build apk --debug 2>&1
    BUILD_RESULT=$?
    APK_PATH="$APP_DIR/build/app/outputs/flutter-apk/app-debug.apk"
else
    APK_PATH="$APP_DIR/build/app/outputs/flutter-apk/app-release.apk"
fi

if [ $BUILD_RESULT -ne 0 ]; then
    echo ""
    echo "  ✗ Build failed! Running flutter doctor..."
    flutter doctor
    exit 1
fi

# Copy APK
OUTPUT_DIR="$SCRIPT_DIR"
cp "$APK_PATH" "$OUTPUT_DIR/BuilderERP.apk"
APK_SIZE=$(du -h "$OUTPUT_DIR/BuilderERP.apk" | cut -f1)

echo ""
echo "========================================"
echo "  ✓ BUILD SUCCESSFUL!"
echo "========================================"
echo ""
echo "  APK: $OUTPUT_DIR/BuilderERP.apk"
echo "  Size: $APK_SIZE"
echo ""
echo "  To access from Windows:"
echo "  \\\\wsl.localhost\\Ubuntu-22.04${OUTPUT_DIR}/BuilderERP.apk"
echo ""
echo "  Login Credentials:"
echo "  Phone: 0300-0000001  PIN: 1234 (Admin)"
echo "  Phone: 0300-0000002  PIN: 5678 (Manager)"
echo "  Phone: 0300-1234567  PIN: 1111 (Client)"
echo ""

# Try to copy to Windows Desktop
WIN_DESKTOP="/mnt/c/Users/$(cmd.exe /c echo %USERNAME% 2>/dev/null | tr -d '\r')/Desktop" 2>/dev/null || true
if [ -d "$WIN_DESKTOP" ]; then
    cp "$OUTPUT_DIR/BuilderERP.apk" "$WIN_DESKTOP/BuilderERP.apk" 2>/dev/null || true
    echo "  Also copied to Windows Desktop: $WIN_DESKTOP/BuilderERP.apk"
    echo ""
fi

echo "Done!"
