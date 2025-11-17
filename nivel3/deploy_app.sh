set -euo pipefail

REPO_URL="https://github.com/rayner-villalba-coderoad-com/clash-of-clan"
APP_DIR="/opt/clash-of-clan"
LOG_FILE="./deploy.log"
SERVICE_NAME="nginx"  

TIMESTAMP() {
  date +"%Y-%m-%d %H:%M:%S"
}

log() {
  local msg="$1"
  echo "$(TIMESTAMP) - $msg" | tee -a "$LOG_FILE"
}

log "==== Inicio de despliegue ===="

if [[ ! -d "$APP_DIR/.git" ]]; then
  log "Repositorio no encontrado en $APP_DIR. Clonando..."
  sudo mkdir -p "$APP_DIR"
  sudo chown "$(whoami)":"$(whoami)" "$APP_DIR"
  git clone "$REPO_URL" "$APP_DIR" >>"$LOG_FILE" 2>&1
  log "Repositorio clonado."
else
  log "Repositorio encontrado. Actualizando con git pull..."
  (
    cd "$APP_DIR"
    git pull origin main >>"$LOG_FILE" 2>&1
  ) || {
    log "ERROR: git pull falló. Abortando despliegue."
    exit 1
  }
  log "Repositorio actualizado."
fi

log "Reiniciando servicio $SERVICE_NAME ..."
if sudo systemctl restart "$SERVICE_NAME"; then
  log "Servicio $SERVICE_NAME reiniciado correctamente."
else
  log "ERROR: no se pudo reiniciar el servicio $SERVICE_NAME."
  exit 1
fi

log "Despliegue completado correctamente :D"
