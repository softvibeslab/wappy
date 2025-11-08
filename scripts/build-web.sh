#!/bin/bash

# Build script for Web
# Usage: ./scripts/build-web.sh

set -e  # Exit on error

echo "🌐 Iniciando build de Web para Wappy..."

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

# Build Web
echo -e "${GREEN}🚀 Building Web Production...${NC}"
flutter build web --release --web-renderer html

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Build de Web completado exitosamente!${NC}"
    echo -e "📍 Ubicación: ${YELLOW}build/web/${NC}"

    # Show directory size
    if [ -d "build/web" ]; then
        SIZE=$(du -sh "build/web" | cut -f1)
        echo -e "📊 Tamaño total: ${GREEN}$SIZE${NC}"
    fi

    echo -e "\n${YELLOW}📝 Opciones de deployment:${NC}"
    echo ""
    echo "1️⃣  Firebase Hosting:"
    echo -e "   ${GREEN}firebase deploy --only hosting${NC}"
    echo ""
    echo "2️⃣  Netlify:"
    echo "   - Arrastra la carpeta build/web a netlify.com/drop"
    echo "   - O usa el CLI:"
    echo -e "   ${GREEN}cd build/web && netlify deploy --prod${NC}"
    echo ""
    echo "3️⃣  Vercel:"
    echo -e "   ${GREEN}cd build/web && vercel --prod${NC}"
    echo ""
    echo "4️⃣  AWS S3:"
    echo -e "   ${GREEN}aws s3 sync build/web/ s3://tu-bucket/ --delete${NC}"
    echo ""
    echo "5️⃣  Servidor propio:"
    echo "   - Copia el contenido de build/web a tu servidor web"
    echo "   - Asegúrate de configurar el servidor para SPA routing"
else
    echo -e "${RED}❌ Build falló${NC}"
    exit 1
fi

echo -e "\n${GREEN}🎉 Build de Web completado!${NC}"
