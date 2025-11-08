#!/bin/bash

# Master deployment script for Wappy
# Usage: ./scripts/deploy-all.sh

set -e  # Exit on error

echo "🚀 Iniciando deployment completo de Wappy..."
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print section header
print_header() {
    echo -e "\n${BLUE}================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================${NC}\n"
}

# Function to ask for confirmation
ask_confirmation() {
    read -p "$(echo -e ${YELLOW}$1 ${NC}[y/N]: )" -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        return 1
    fi
    return 0
}

# Start deployment
START_TIME=$(date +%s)

# Step 1: Pre-deployment checks
print_header "PASO 1: Verificaciones previas"

echo -e "${YELLOW}📋 Checklist:${NC}"
echo "  ✓ ¿Has actualizado la versión en pubspec.yaml?"
echo "  ✓ ¿Has ejecutado y pasado todos los tests?"
echo "  ✓ ¿Has revisado los cambios en git?"
echo "  ✓ ¿Están configuradas todas las claves y secretos?"
echo ""

if ! ask_confirmation "¿Continuar con el deployment?"; then
    echo -e "${YELLOW}Deployment cancelado${NC}"
    exit 0
fi

# Step 2: Clean and prepare
print_header "PASO 2: Limpieza y preparación"

echo -e "${YELLOW}🧹 Limpiando proyecto...${NC}"
flutter clean
flutter pub get

echo -e "${YELLOW}🔍 Ejecutando análisis de código...${NC}"
flutter analyze
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Análisis de código falló${NC}"
    if ! ask_confirmation "¿Continuar de todas formas?"; then
        exit 1
    fi
fi

# Step 3: Deploy Firebase
print_header "PASO 3: Deploy de Firebase"

if ask_confirmation "¿Desplegar Firebase (rules + functions)?"; then
    ./scripts/deploy-firebase.sh all
    echo -e "${GREEN}✅ Firebase desplegado${NC}"
else
    echo -e "${YELLOW}⏭️  Saltando deploy de Firebase${NC}"
fi

# Step 4: Build Android
print_header "PASO 4: Build de Android"

if ask_confirmation "¿Crear build de Android?"; then
    if ask_confirmation "  ¿App Bundle (recomendado para Play Store)?"; then
        ./scripts/build-android.sh appbundle
    else
        ./scripts/build-android.sh apk
    fi
    echo -e "${GREEN}✅ Build de Android completado${NC}"
else
    echo -e "${YELLOW}⏭️  Saltando build de Android${NC}"
fi

# Step 5: Build iOS (only on macOS)
print_header "PASO 5: Build de iOS"

if [[ "$OSTYPE" == "darwin"* ]]; then
    if ask_confirmation "¿Crear build de iOS?"; then
        ./scripts/build-ios.sh
        echo -e "${GREEN}✅ Build de iOS completado${NC}"
    else
        echo -e "${YELLOW}⏭️  Saltando build de iOS${NC}"
    fi
else
    echo -e "${YELLOW}⏭️  Saltando iOS (no es macOS)${NC}"
fi

# Step 6: Build Web
print_header "PASO 6: Build de Web"

if ask_confirmation "¿Crear build de Web?"; then
    ./scripts/build-web.sh

    if ask_confirmation "  ¿Desplegar a Firebase Hosting ahora?"; then
        cd firebase
        firebase deploy --only hosting
        cd ..
        echo -e "${GREEN}✅ Web desplegado a Firebase Hosting${NC}"
    fi
    echo -e "${GREEN}✅ Build de Web completado${NC}"
else
    echo -e "${YELLOW}⏭️  Saltando build de Web${NC}"
fi

# Step 7: Summary
print_header "RESUMEN DEL DEPLOYMENT"

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
MINUTES=$((DURATION / 60))
SECONDS=$((DURATION % 60))

echo -e "${GREEN}✨ Deployment completado en ${MINUTES}m ${SECONDS}s${NC}"
echo ""
echo -e "${YELLOW}📦 Archivos generados:${NC}"

if [ -f "build/app/outputs/bundle/release/app-release.aab" ]; then
    SIZE=$(du -h "build/app/outputs/bundle/release/app-release.aab" | cut -f1)
    echo -e "  📱 Android AAB: build/app/outputs/bundle/release/app-release.aab (${SIZE})"
fi

if [ -f "build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk" ]; then
    echo -e "  📱 Android APKs: build/app/outputs/flutter-apk/"
fi

if [ -d "build/ios/iphoneos/Runner.app" ]; then
    echo -e "  🍎 iOS: build/ios/iphoneos/Runner.app"
fi

if [ -d "build/web" ]; then
    SIZE=$(du -sh "build/web" | cut -f1)
    echo -e "  🌐 Web: build/web/ (${SIZE})"
fi

echo ""
echo -e "${YELLOW}📝 Próximos pasos:${NC}"
echo "  1. Probar los builds en dispositivos reales"
echo "  2. Subir Android AAB a Google Play Console"
echo "  3. Subir iOS desde Xcode a App Store Connect"
echo "  4. Verificar que Web está funcionando correctamente"
echo "  5. Monitorear Firebase Console para errores"
echo ""
echo -e "${GREEN}🎉 ¡Deployment completado exitosamente!${NC}"
