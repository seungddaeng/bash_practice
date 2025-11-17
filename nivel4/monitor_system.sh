set -euo pipefail

THRESHOLD_CPU=80
THRESHOLD_RAM=80
THRESHOLD_DISK=80

ALERTS_LOG="./alerts.log"
METRICS_LOG="./metrics_$(date +%Y%m%d).log"

EMAIL="pattyquisbert26@gmail.com"       
WEBHOOK_URL=""   

GREEN="\e[32m"
YELLOW="\e[33m"
RED="\e[31m"
RESET="\e[0m"

timestamp() {
  date +"%Y-%m-%d %H:%M:%S"
}

send_alert() {
  local message="$1"

  if [[ -n "$EMAIL" ]]; then
    echo "$message" | mail -s "Alerta de sistema" "$EMAIL" || true
  fi

  if [[ -n "$WEBHOOK_URL" ]]; then
    curl -s -X POST -H "Content-Type: application/json" \
      -d "{\"text\":\"$message\"}" "$WEBHOOK_URL" >/dev/null 2>&1 || true
  fi
}

CPU_USAGE="$(top -bn1 | grep 'Cpu(s)' | awk '{print 100 - $8}' | cut -d. -f1)"
RAM_USAGE="$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')"
DISK_USAGE="$(df / | awk 'END {gsub(/%/,"",$5); print $5}')"

TS="$(timestamp)"

echo "$TS CPU=${CPU_USAGE}% RAM=${RAM_USAGE}% DISK=${DISK_USAGE}%" >> "$METRICS_LOG"

colored() {
  local value="$1"
  local threshold="$2"
  if (( value >= threshold )); then
    echo -e "${RED}${value}%${RESET}"
  elif (( value >= threshold - 20 )); then
    echo -e "${YELLOW}${value}%${RESET}"
  else
    echo -e "${GREEN}${value}%${RESET}"
  fi
}

echo "[$TS] Métricas del sistema:"
echo -e "CPU:  $(colored "$CPU_USAGE" "$THRESHOLD_CPU")"
echo -e "RAM:  $(colored "$RAM_USAGE" "$THRESHOLD_RAM")"
echo -e "DISK: $(colored "$DISK_USAGE" "$THRESHOLD_DISK")"

ALERT_MSG=""

if (( CPU_USAGE >= THRESHOLD_CPU )); then
  ALERT_MSG+="CPU alta (${CPU_USAGE}%). "
fi
if (( RAM_USAGE >= THRESHOLD_RAM )); then
  ALERT_MSG+="RAM alta (${RAM_USAGE}%). "
fi
if (( DISK_USAGE >= THRESHOLD_DISK )); then
  ALERT_MSG+="Disco alto (${DISK_USAGE}%). "
fi

if [[ -n "$ALERT_MSG" ]]; then
  FULL_MSG="$TS - ALERTA: $ALERT_MSG"
  echo "$FULL_MSG" | tee -a "$ALERTS_LOG"
  send_alert "$FULL_MSG"
else
  echo "$TS - Sistema dentro de límites normales." >> "$ALERTS_LOG"
fi
