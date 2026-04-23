#!/bin/bash
cd /home/faisal/sites/builder-app/builder-mob-app
export PATH="$HOME/flutter/bin:$PATH"

echo "Removing old android folder..."
rm -rf android

echo "Recreating Android project..."
flutter create --org com.builder.erp --project-name builder_app --platforms android .

echo "Building APK..."
flutter build apk --release --no-tree-shake-icons

if [ $? -ne 0 ]; then
    echo "Release failed, trying debug..."
    flutter build apk --debug
fi

APK_PATH="build/app/outputs/flutter-apk/app-release.apk"
if [ ! -f "$APK_PATH" ]; then
    APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
fi

if [ -f "$APK_PATH" ]; then
    cp "$APK_PATH" /home/faisal/sites/builder-app/BuilderERP.apk
    echo ""
    echo "✓ BUILD SUCCESSFUL!"
    echo "APK: /home/faisal/sites/builder-app/BuilderERP.apk"

    # Copy to Windows Desktop
    WIN_USER=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r\n')
    if [ -n "$WIN_USER" ]; then
        cp "$APK_PATH" "/mnt/c/Users/$WIN_USER/Desktop/BuilderERP.apk" 2>/dev/null && echo "Copied to Windows Desktop"
    fi
else
    echo "✗ Build failed"
    flutter doctor
fi
