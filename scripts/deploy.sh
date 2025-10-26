#!/bin/bash

# Script de deployment para servidor Ubuntu
# Este script se ejecuta en el servidor después de hacer pull del código

set -e  # Detener en caso de error

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Iniciando proceso de deployment...${NC}"

# Directorio de la aplicación
APP_DIR="${APP_DIR:-$HOME/app}"
BRANCH="${BRANCH:-develop}"

echo -e "${YELLOW}📁 Directorio: $APP_DIR${NC}"
echo -e "${YELLOW}🌿 Rama: $BRANCH${NC}"

# Navegar al directorio
cd $APP_DIR

# Actualizar código
echo -e "${GREEN}🔄 Actualizando código desde Git...${NC}"
git fetch origin $BRANCH
git reset --hard origin/$BRANCH

# Mostrar último commit
echo -e "${YELLOW}📝 Último commit:${NC}"
git log -1 --oneline

# Instalar dependencias
echo -e "${GREEN}📚 Instalando dependencias de npm...${NC}"
npm install --production

# Verificar si PM2 está instalado
if command -v pm2 &> /dev/null; then
    echo -e "${GREEN}▶️ Reiniciando aplicación con PM2...${NC}"

    # Detener y eliminar proceso anterior
    pm2 stop app 2>/dev/null || true
    pm2 delete app 2>/dev/null || true

    # Iniciar con PM2
    pm2 start npm --name "app" -- start
    pm2 save

    echo -e "${GREEN}✅ Aplicación iniciada con PM2${NC}"
    pm2 status
else
    echo -e "${YELLOW}⚠️  PM2 no está instalado${NC}"
    echo -e "${YELLOW}💡 Instálalo con: npm install -g pm2${NC}"
    echo -e "${YELLOW}🔧 Iniciando aplicación en modo simple...${NC}"

    # Matar proceso anterior si existe
    pkill -f "npm start" || true

    # Iniciar en background
    nohup npm start > app.log 2>&1 &
    echo -e "${GREEN}✅ Aplicación iniciada (PID: $!)${NC}"
    echo -e "${YELLOW}📋 Logs en: $APP_DIR/app.log${NC}"
fi

echo -e "${GREEN}✅ Deployment completado exitosamente!${NC}"
