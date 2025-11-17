set -euo pipefail

BACKUP_DIR="/backup/logs"
LOG_FILE="/var/log/cleanup_logs.log" 

TIMESTAMP() {
  date +"%Y-%m-%d %H:%M:%S"
}

log() {
  local msg="$1"
  echo "$(TIMESTAMP) - $msg" | tee -a "$LOG_FILE"
}

if [[ ! -d "$BACKUP_DIR" ]]; then
  mkdir -p "$BACKUP_DIR"
  log "Creada carpeta de backups: $BACKUP_DIR"
fi

OLD_FILES="$(find /var/log -type f -mtime +7 2>/dev/null || true)"

if [[ -z "$OLD_FILES" ]]; then
  log "No se encontraron logs antiguos (> 7 días) en /var/log."
  exit 0
fi

ARCHIVE_NAME="logs_$(date +%Y%m%d_%H%M%S).tar.gz"
ARCHIVE_PATH="$BACKUP_DIR/$ARCHIVE_NAME"

log "Archivos antiguos encontrados:"
echo "$OLD_FILES" | tee -a "$LOG_FILE"

log "Comprimiendo archivos en $ARCHIVE_PATH ..."
tar -czf "$ARCHIVE_PATH" $OLD_FILES

log "Compresión completada. Verificando archivo..."
if [[ -f "$ARCHIVE_PATH" ]]; then
  log "Archivo de backup creado correctamente: $ARCHIVE_PATH"
  log "Eliminando archivos originales..."
  rm -f $OLD_FILES
  log "Archivos originales eliminados."
else
  log "ERROR: no se encontró el archivo de backup. No se eliminarán los logs originales."
  exit 1
fi

log "Limpieza de logs finalizada."