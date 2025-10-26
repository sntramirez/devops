# DevOps - Pipeline de CI/CD para Ubuntu

Pipeline de integración y despliegue continuo que automáticamente despliega tu aplicación Node.js a un servidor Ubuntu cuando haces commit en la rama `develop`.

## Características

- Despliegue automático al hacer push a `develop`
- Conexión segura por SSH al servidor Ubuntu
- Instalación automática de dependencias con npm
- Gestión de procesos con PM2
- Logs y monitoreo de la aplicación

## Inicio Rápido

1. Lee la guía de configuración completa en [SETUP.md](SETUP.md)
2. Configura los secrets en GitHub (UBUNTU_HOST, UBUNTU_USER, UBUNTU_SSH_KEY)
3. Haz push a la rama `develop` y observa el despliegue automático

## Documentación

- **[SETUP.md](SETUP.md)** - Guía completa de configuración paso a paso
- **[.github/workflows/deploy-ubuntu.yml](.github/workflows/deploy-ubuntu.yml)** - Configuración del pipeline
- **[scripts/deploy.sh](scripts/deploy.sh)** - Script de deployment alternativo

## Flujo de Trabajo

```
Commit → Push a develop → GitHub Actions → SSH a Ubuntu → Deploy → npm start
```

¡Tu aplicación estará corriendo automáticamente en tu servidor!
