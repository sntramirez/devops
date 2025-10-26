# Configuración del Pipeline de CI/CD para Ubuntu

Este pipeline se activa automáticamente cuando haces commit en la rama `develop` y despliega tu aplicación Node.js en tu servidor Ubuntu.

## 📋 Requisitos Previos

### En tu Servidor Ubuntu:

1. **Node.js y npm instalados**
   ```bash
   curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
   sudo apt-get install -y nodejs
   ```

2. **PM2 instalado (recomendado para gestión de procesos)**
   ```bash
   sudo npm install -g pm2
   ```

3. **Git instalado**
   ```bash
   sudo apt-get update
   sudo apt-get install -y git
   ```

4. **Acceso SSH configurado**
   - El servidor debe aceptar conexiones SSH
   - Puerto SSH abierto (por defecto: 22)

## 🔐 Configuración de Secrets en GitHub

Debes agregar las siguientes secrets en tu repositorio de GitHub:

**Ir a: `Settings` → `Secrets and variables` → `Actions` → `New repository secret`**

### Secrets Requeridos:

1. **UBUNTU_HOST**
   - Descripción: IP o dominio de tu servidor Ubuntu
   - Ejemplo: `192.168.1.100` o `miservidor.com`

2. **UBUNTU_USER**
   - Descripción: Usuario SSH del servidor
   - Ejemplo: `ubuntu` o `root` o tu usuario

3. **UBUNTU_SSH_KEY**
   - Descripción: Clave privada SSH para conectarse al servidor
   - Cómo obtenerla:
     ```bash
     # En tu máquina local, genera una clave SSH si no tienes una
     ssh-keygen -t rsa -b 4096 -C "github-actions" -f ~/.ssh/github_actions

     # Copia la clave PRIVADA (todo el contenido)
     cat ~/.ssh/github_actions

     # Copia la clave PÚBLICA al servidor Ubuntu
     ssh-copy-id -i ~/.ssh/github_actions.pub usuario@servidor
     ```

### Secrets Opcionales:

4. **UBUNTU_PORT** (opcional)
   - Descripción: Puerto SSH (default: 22)
   - Ejemplo: `22` o `2222`

5. **APP_DIRECTORY** (opcional)
   - Descripción: Directorio donde se desplegará la app
   - Default: `~/app`
   - Ejemplo: `/var/www/miapp` o `/home/ubuntu/produccion`

## 🚀 Cómo Funciona

### Flujo Automático:

1. Haces commit y push a la rama `develop`
   ```bash
   git add .
   git commit -m "Mi cambio"
   git push origin develop
   ```

2. GitHub Actions se activa automáticamente

3. El workflow se conecta a tu servidor Ubuntu por SSH

4. Ejecuta los siguientes pasos en el servidor:
   - Clona el repositorio (primera vez) o actualiza el código
   - Ejecuta `npm install` para instalar dependencias
   - Detiene la aplicación anterior (si existe)
   - Inicia la aplicación con `npm start` usando PM2

5. La aplicación queda corriendo en el servidor

## 📁 Estructura del Proyecto

```
.
├── .github/
│   └── workflows/
│       └── deploy-ubuntu.yml    # Pipeline de GitHub Actions
├── scripts/
│   └── deploy.sh                # Script de deployment (alternativo)
├── README.md
└── SETUP.md                     # Este archivo
```

## 🔧 Preparar el Servidor Ubuntu (Primera Vez)

```bash
# Conectarse al servidor
ssh usuario@tu-servidor

# Crear directorio para la aplicación
mkdir -p ~/app

# Instalar PM2 globalmente
sudo npm install -g pm2

# Configurar PM2 para que inicie al arrancar el sistema
pm2 startup
# (ejecuta el comando que PM2 te indica)

# Configurar firewall si es necesario
sudo ufw allow 22        # SSH
sudo ufw allow 3000      # Puerto de tu app (ajusta según necesites)
sudo ufw enable
```

## 🧪 Probar el Pipeline

1. Asegúrate de tener configuradas todas las secrets en GitHub

2. Crea la rama `develop` si no existe:
   ```bash
   git checkout -b develop
   git push -u origin develop
   ```

3. Haz un cambio y súbelo:
   ```bash
   echo "console.log('Test deployment')" >> test.js
   git add test.js
   git commit -m "Test: probar pipeline"
   git push origin develop
   ```

4. Ve a la pestaña `Actions` en GitHub para ver el progreso

5. Verifica en tu servidor que la aplicación esté corriendo:
   ```bash
   ssh usuario@servidor
   pm2 status
   pm2 logs app
   ```

## 📊 Monitorear la Aplicación

```bash
# Ver estado de PM2
pm2 status

# Ver logs en tiempo real
pm2 logs app

# Ver logs de las últimas líneas
pm2 logs app --lines 100

# Reiniciar manualmente
pm2 restart app

# Detener la aplicación
pm2 stop app
```

## 🔍 Troubleshooting

### El workflow falla en GitHub Actions:

1. Verifica que todas las secrets estén configuradas correctamente
2. Revisa los logs en la pestaña `Actions` de GitHub
3. Verifica que puedas conectarte manualmente por SSH:
   ```bash
   ssh -i ~/.ssh/tu_clave usuario@servidor
   ```

### La aplicación no inicia en el servidor:

1. Conéctate al servidor y revisa los logs:
   ```bash
   ssh usuario@servidor
   pm2 logs app --err
   ```

2. Verifica que Node.js esté instalado:
   ```bash
   node --version
   npm --version
   ```

3. Prueba ejecutar manualmente:
   ```bash
   cd ~/app
   npm install
   npm start
   ```

### Problemas de permisos:

```bash
# Dar permisos al directorio de la app
sudo chown -R $USER:$USER ~/app
chmod -R 755 ~/app
```

## 🎯 Próximos Pasos

- Agregar variables de entorno (.env) como secrets
- Configurar nginx como reverse proxy
- Agregar pruebas automáticas antes del deploy
- Configurar notificaciones de Slack/Discord
- Agregar rollback automático en caso de fallo

## 📞 Soporte

Si tienes problemas, revisa los logs de GitHub Actions y los logs del servidor con `pm2 logs app`.
