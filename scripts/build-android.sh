#!/bin/bash

# Build script for Android
# Usage: ./scripts/build-android.sh [appbundle|apk]

set -e  # Exit on error

echo "🤖 Iniciando build de Android para Wappy..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter no está instalado o no está en el PATH${NC}"
    exit 1
fi

# Check Flutter version
echo -e "${YELLOW}📱 Versión de Flutter:${NC}"
flutter --version

# Get build type from argument (default: appbundle)
BUILD_TYPE="${1:-appbundle}"

# Validate build type
if [[ "$BUILD_TYPE" != "appbundle" && "$BUILD_TYPE" != "apk" ]]; then
    echo -e "${RED}❌ Tipo de build inválido: $BUILD_TYPE${NC}"
    echo "Uso: ./scripts/build-android.sh [appbundle|apk]"
    exit 1
fi

# Check if key.properties exists
if [ ! -f "android/key.properties" ]; then
    echo -e "${YELLOW}⚠️  Warning: android/key.properties no encontrado.${NC}"
    echo "El build se firmará con claves de debug."
    echo "Para producción, crea android/key.properties desde el template."
    read -p "¿Continuar de todas formas? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Clean previous builds
echo -e "${YELLOW}🧹 Limpiando builds anteriores...${NC}"
flutter clean

# Get dependencies
echo -e "${YELLOW}📦 Obteniendo dependencias...${NC}"
flutter pub get

# Run code analysis
echo -e "${YELLOW}🔍 Ejecutando análisis de código...${NC}"
flutter analyze
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Análisis de código falló. Por favor, corrige los errores primero.${NC}"
    exit 1
fi

# Build based on type
if [ "$BUILD_TYPE" == "appbundle" ]; then
    echo -e "${GREEN}🚀 Building App Bundle (para Google Play)...${NC}"
    flutter build appbundle --release

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ App Bundle creado exitosamente!${NC}"
        echo -e "📍 Ubicación: ${YELLOW}build/app/outputs/bundle/release/app-release.aab${NC}"

        # Show file size
        if [ -f "build/app/outputs/bundle/release/app-release.aab" ]; then
            SIZE=$(du -h "build/app/outputs/bundle/release/app-release.aab" | cut -f1)
            echo -e "📊 Tamaño: ${GREEN}$SIZE${NC}"
        fi
    else
        echo -e "${RED}❌ Build falló${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}🚀 Building APK (split por ABI)...${NC}"
    flutter build apk --release --split-per-abi

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ APKs creados exitosamente!${NC}"
        echo -e "📍 Ubicación: ${YELLOW}build/app/outputs/flutter-apk/${NC}"

        # List APK files and sizes
        echo -e "\n📱 APKs generados:"
        for file in build/app/outputs/flutter-apk/app-*-release.apk; do
            if [ -f "$file" ]; then
                SIZE=$(du -h "$file" | cut -f1)
                FILENAME=$(basename "$file")
                echo -e "  - ${GREEN}$FILENAME${NC} ($SIZE)"
            fi
        done
    else
        echo -e "${RED}❌ Build falló${NC}"
        exit 1
    fi
fi

echo -e "\n${GREEN}🎉 Build de Android completado!${NC}"
