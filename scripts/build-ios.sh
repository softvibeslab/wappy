#!/bin/bash

# Build script for iOS
# Usage: ./scripts/build-ios.sh

set -e  # Exit on error

echo "🍎 Iniciando build de iOS para Wappy..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo -e "${RED}❌ Los builds de iOS solo se pueden hacer en macOS${NC}"
    exit 1
fi

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter no está instalado o no está en el PATH${NC}"
    exit 1
fi

# Check if CocoaPods is installed
if ! command -v pod &> /dev/null; then
    echo -e "${RED}❌ CocoaPods no está instalado${NC}"
    echo "Instálalo con: sudo gem install cocoapods"
    exit 1
fi

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo -e "${RED}❌ Xcode no está instalado o no está en el PATH${NC}"
    exit 1
fi

# Check Flutter version
echo -e "${YELLOW}📱 Versión de Flutter:${NC}"
flutter --version

# Check Xcode version
echo -e "${YELLOW}🔧 Versión de Xcode:${NC}"
xcodebuild -version

# Check if GoogleService-Info.plist exists
if [ ! -f "ios/Runner/GoogleService-Info.plist" ]; then
    echo -e "${RED}❌ ios/Runner/GoogleService-Info.plist no encontrado${NC}"
    echo "Descarga el archivo desde Firebase Console"
    exit 1
fi

# Clean previous builds
echo -e "${YELLOW}🧹 Limpiando builds anteriores...${NC}"
flutter clean

# Get dependencies
echo -e "${YELLOW}📦 Obteniendo dependencias...${NC}"
flutter pub get

# Update CocoaPods
echo -e "${YELLOW}🔄 Actualizando CocoaPods...${NC}"
cd ios
pod install --repo-update
cd ..

# Run code analysis
echo -e "${YELLOW}🔍 Ejecutando análisis de código...${NC}"
flutter analyze
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Análisis de código falló. Por favor, corrige los errores primero.${NC}"
    exit 1
fi

# Build iOS
echo -e "${GREEN}🚀 Building iOS Release...${NC}"
flutter build ios --release --no-codesign

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Build de iOS completado exitosamente!${NC}"
    echo -e "\n${YELLOW}📝 Próximos pasos:${NC}"
    echo "1. Abre el proyecto en Xcode:"
    echo -e "   ${GREEN}open ios/Runner.xcworkspace${NC}"
    echo "2. Selecciona el esquema 'Runner'"
    echo "3. Ve a Product > Archive"
    echo "4. Una vez archivado, haz clic en 'Distribute App'"
    echo "5. Selecciona 'App Store Connect' y sigue los pasos"
else
    echo -e "${RED}❌ Build falló${NC}"
    exit 1
fi

echo -e "\n${GREEN}🎉 Proceso completado!${NC}"
