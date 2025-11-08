#!/bin/bash

# Quick APK build script
# Usage: ./scripts/quick-build-apk.sh

set -e

echo "🚀 Building APK with debug keystore..."

# Clean
echo "🧹 Cleaning..."
flutter clean

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Build APK
echo "🔨 Building APK (split per ABI)..."
flutter build apk --release --split-per-abi

# Show results
echo ""
echo "✅ APKs generados exitosamente!"
echo ""
echo "📱 Ubicación de los APKs:"
ls -lh build/app/outputs/flutter-apk/app-*-release.apk

echo ""
echo "📊 Tamaños:"
du -h build/app/outputs/flutter-apk/app-*-release.apk

echo ""
echo "✨ ¡Build completado!"
