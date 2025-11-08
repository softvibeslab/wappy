#!/bin/bash

# Deploy script for Firebase
# Usage: ./scripts/deploy-firebase.sh [all|rules|functions|hosting]

set -e  # Exit on error

echo "🔥 Iniciando deploy de Firebase para Wappy..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo -e "${RED}❌ Firebase CLI no está instalado${NC}"
    echo "Instálalo con: npm install -g firebase-tools"
    exit 1
fi

# Check Firebase version
echo -e "${YELLOW}🔥 Versión de Firebase CLI:${NC}"
firebase --version

# Get deploy target from argument (default: all)
DEPLOY_TARGET="${1:-all}"

# Validate deploy target
VALID_TARGETS=("all" "rules" "functions" "hosting" "firestore" "storage")
if [[ ! " ${VALID_TARGETS[@]} " =~ " ${DEPLOY_TARGET} " ]]; then
    echo -e "${RED}❌ Target de deploy inválido: $DEPLOY_TARGET${NC}"
    echo "Targets válidos: ${VALID_TARGETS[*]}"
    exit 1
fi

# Login check
echo -e "${YELLOW}🔐 Verificando autenticación...${NC}"
firebase login:list

# Change to firebase directory
cd firebase

# Deploy based on target
case $DEPLOY_TARGET in
    "all")
        echo -e "${GREEN}🚀 Desplegando todo (rules, functions, hosting)...${NC}"

        # Deploy Firestore rules
        echo -e "\n${YELLOW}📜 Desplegando Firestore rules...${NC}"
        firebase deploy --only firestore:rules

        # Deploy Firestore indexes
        echo -e "\n${YELLOW}🔍 Desplegando Firestore indexes...${NC}"
        firebase deploy --only firestore:indexes

        # Deploy Storage rules
        echo -e "\n${YELLOW}📦 Desplegando Storage rules...${NC}"
        firebase deploy --only storage:rules

        # Install function dependencies
        echo -e "\n${YELLOW}📦 Instalando dependencias de Cloud Functions...${NC}"
        cd functions
        npm install
        cd ..

        # Deploy Functions
        echo -e "\n${YELLOW}⚡ Desplegando Cloud Functions...${NC}"
        firebase deploy --only functions

        # Deploy Hosting (if web is built)
        if [ -d "../build/web" ]; then
            echo -e "\n${YELLOW}🌐 Desplegando Hosting...${NC}"
            firebase deploy --only hosting
        else
            echo -e "\n${YELLOW}⚠️  Saltando Hosting: build/web no existe${NC}"
            echo "Ejecuta primero: ./scripts/build-web.sh"
        fi
        ;;

    "rules")
        echo -e "${GREEN}🚀 Desplegando reglas de seguridad...${NC}"
        firebase deploy --only firestore:rules,firestore:indexes,storage:rules
        ;;

    "functions")
        echo -e "${GREEN}🚀 Desplegando Cloud Functions...${NC}"
        cd functions
        echo -e "${YELLOW}📦 Instalando dependencias...${NC}"
        npm install

        echo -e "${YELLOW}🔍 Ejecutando linter...${NC}"
        npm run lint || true

        cd ..
        firebase deploy --only functions
        ;;

    "hosting")
        echo -e "${GREEN}🚀 Desplegando Hosting...${NC}"
        if [ ! -d "../build/web" ]; then
            echo -e "${RED}❌ build/web no existe${NC}"
            echo "Ejecuta primero: ./scripts/build-web.sh"
            exit 1
        fi
        firebase deploy --only hosting
        ;;

    "firestore")
        echo -e "${GREEN}🚀 Desplegando Firestore (rules + indexes)...${NC}"
        firebase deploy --only firestore:rules,firestore:indexes
        ;;

    "storage")
        echo -e "${GREEN}🚀 Desplegando Storage rules...${NC}"
        firebase deploy --only storage:rules
        ;;
esac

if [ $? -eq 0 ]; then
    echo -e "\n${GREEN}✅ Deploy completado exitosamente!${NC}"

    # Show deployed URLs
    echo -e "\n${YELLOW}📍 URLs del proyecto:${NC}"
    firebase hosting:channel:list 2>/dev/null || true
else
    echo -e "\n${RED}❌ Deploy falló${NC}"
    exit 1
fi

cd ..

echo -e "\n${GREEN}🎉 Deploy de Firebase completado!${NC}"

# Show Cloud Functions logs command
echo -e "\n${YELLOW}💡 Para ver logs de Cloud Functions:${NC}"
echo -e "   ${GREEN}firebase functions:log${NC}"
