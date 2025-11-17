set -euo pipefail

LOG_FILE="./service_status.log"
EMAIL="pattyquisbert@gmail.com" 

SERVICE="${1:-}"

if [[ -z "$SERVICE" ]]; then
  echo "Uso: $0 <nombre-servicio>"
  echo "Ejemplo: $0 nginx"
  exit 1
fi

TIMESTAMP="$(date +"%Y-%m-%d %H:%M:%S")"

STATUS="$(systemctl is-active "$SERVICE" 2>/dev/null || true)"

if [[ "$STATUS" == "active" ]]; then
  MSG="$TIMESTAMP - Servicio $SERVICE: ACTIVO"
  echo "$MSG"
else
  MSG="$TIMESTAMP - Servicio $SERVICE: INACTIVO"
  echo "$MSG"
  echo "⚠️  ALERTA: el servicio $SERVICE no está activo."

  if [[ -n "$EMAIL" ]]; then
    echo "$MSG" | mail -s "Alerta: servicio $SERVICE inactivo" "$EMAIL" || true
  fi
fi

echo "$MSG" >> "$LOG_FILE"
