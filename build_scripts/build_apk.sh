#!/bin/bash

# MVP Sign App APK Build Script
# This script sets environment variables and builds a release APK

set -e  # Exit on any error

echo "🚀 Starting MVP Sign App APK build..."

# Set environment variables
export FLUTTER_BUILD_NAME="1.0.0"
export FLUTTER_BUILD_NUMBER="1"
export FLUTTER_TARGET="lib/main.dart"

# Set Android-specific variables
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$ANDROID_HOME/ndk}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"

# Verify Flutter installation
echo "📱 Verifying Flutter installation..."
flutter --version

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Analyze code
echo "🔍 Analyzing code..."
flutter analyze

# Run tests
echo "🧪 Running tests..."
flutter test

# Build APK
echo "🔨 Building release APK..."
flutter build apk --release

# Check if build was successful
if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
    echo "✅ APK built successfully!"
    echo "📱 APK location: build/app/outputs/flutter-apk/app-release.apk"
    echo "📏 APK size: $(du -h build/app/outputs/flutter-apk/app-release.apk | cut -f1)"
    
    # Copy to build_scripts directory for easy access
    cp build/app/outputs/flutter-apk/app-release.apk build_scripts/mvp_sign_app_release.apk
    echo "📋 APK copied to: build_scripts/mvp_sign_app_release.apk"
    
    echo ""
    echo "🎉 Build completed successfully!"
    echo "📱 Next steps:"
    echo "   1. Transfer APK to your local PC"
    echo "   2. Install on Android device"
    echo "   3. See README.md for detailed instructions"
else
    echo "❌ APK build failed!"
    exit 1
fi 