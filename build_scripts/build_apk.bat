@echo off
REM MVP Sign App APK Build Script for Windows
REM This script sets environment variables and builds a release APK

echo 🚀 Starting MVP Sign App APK build...

REM Set environment variables
set FLUTTER_BUILD_NAME=1.0.0
set FLUTTER_BUILD_NUMBER=1
set FLUTTER_TARGET=lib/main.dart

REM Set Android-specific variables
if defined ANDROID_HOME (
    set ANDROID_NDK_HOME=%ANDROID_HOME%\ndk
    set ANDROID_SDK_ROOT=%ANDROID_HOME%
)

REM Verify Flutter installation
echo 📱 Verifying Flutter installation...
flutter --version

REM Clean previous builds
echo 🧹 Cleaning previous builds...
flutter clean

REM Get dependencies
echo 📦 Getting dependencies...
flutter pub get

REM Analyze code
echo 🔍 Analyzing code...
flutter analyze

REM Run tests
echo 🧪 Running tests...
flutter test

REM Build APK
echo 🔨 Building release APK...
flutter build apk --release

REM Check if build was successful
if exist "build\app\outputs\flutter-apk\app-release.apk" (
    echo ✅ APK built successfully!
    echo 📱 APK location: build\app\outputs\flutter-apk\app-release.apk
    
    REM Copy to build_scripts directory for easy access
    copy "build\app\outputs\flutter-apk\app-release.apk" "build_scripts\mvp_sign_app_release.apk"
    echo 📋 APK copied to: build_scripts\mvp_sign_app_release.apk
    
    echo.
    echo 🎉 Build completed successfully!
    echo 📱 Next steps:
    echo    1. Transfer APK to your local PC
    echo    2. Install on Android device
    echo    3. See README.md for detailed instructions
) else (
    echo ❌ APK build failed!
    pause
    exit /b 1
)

pause 