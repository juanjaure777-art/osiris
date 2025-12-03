#!/bin/bash
# OSIRIS File Monitor System
# Monitorea archivos críticos y alerta sobre cambios inesperados
# Usa inotifywait para monitoreo en tiempo real
# Uso: bash ../file_monitor.sh {start|stop|status|log}
set -euo pipefail

MONITOR_PID_FILE="../.file_monitor.pid"
MONITOR_LOG="../.file_monitor.log"

COLOR_RED='\033[0;31m'
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[1;33m'
COLOR_BLUE='\033[0;34m'
COLOR_NC='\033[0m'

# Archivos a monitorear
MONITORED_FILES=(
  "RULES"
  "../BRAIN.sh"
  "../BITACORA.md"
  ".gitignore"
  "AUDIT_CHECKLIST.md"
)

# Inicializar log
init_log() {
  if [ ! -f "$MONITOR_LOG" ]; then
    {
      echo "# OSIRIS File Monitor Log"
      echo "# Created: $(date '+%Y-%m-%d %H:%M:%S')"
      echo "# Monitors critical files for unexpected changes"
      echo ""
    } > "$MONITOR_LOG"
  fi
}

# Iniciar monitoreo
start_monitor() {
  echo -e "${COLOR_BLUE}Starting OSIRIS File Monitor...${COLOR_NC}"

  # Verificar si inotifywait está instalado
  if ! command -v inotifywait &> /dev/null; then
    echo -e "${COLOR_YELLOW}⚠ inotify-tools not installed${COLOR_NC}"
    echo "Install with: sudo apt-get install inotify-tools"
    return 1
  fi

  # Verificar si ya está corriendo
  if [ -f "$MONITOR_PID_FILE" ]; then
    local OLD_PID=$(cat "$MONITOR_PID_FILE")
    if kill -0 "$OLD_PID" 2>/dev/null; then
      echo -e "${COLOR_YELLOW}Monitor already running (PID: $OLD_PID)${COLOR_NC}"
      return 0
    fi
  fi

  init_log

  # Iniciar monitoreo en background
  (
    # Esperar a que inotifywait esté listo
    sleep 1

    echo -e "${COLOR_GREEN}✓ Monitor started (monitoring ${#MONITORED_FILES[@]} files)${COLOR_NC}"
    {
      echo "$(date '+%Y-%m-%d %H:%M:%S') - Monitor started"
      echo "Monitoring files: ${MONITORED_FILES[*]}"
    } >> "$MONITOR_LOG"

    # Iniciar inotifywait
    inotifywait -m -e modify,delete,move "${MONITORED_FILES[@]}" 2>/dev/null | while read path action file; do
      TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
      LOG_LINE="$TIMESTAMP - EVENT[$action] on $file"

      # Log
      echo "$LOG_LINE" >> "$MONITOR_LOG"

      # Mostrar en terminal si está en foreground
      echo -e "${COLOR_RED}⚠️  $LOG_LINE${COLOR_NC}"

      # Crear snapshot automático en caso de cambio
      if [ "$action" != "OPEN" ]; then
        SNAPSHOT_DIR="backups/file_change_snapshot_$(date +%Y%m%d_%H%M%S)"
        mkdir -p "$SNAPSHOT_DIR"
        cp -r sistema "$SNAPSHOT_DIR/" 2>/dev/null || true
        echo -e "${COLOR_YELLOW}   Snapshot saved to: $SNAPSHOT_DIR${COLOR_NC}"
        echo "$(date '+%Y-%m-%d %H:%M:%S') - Snapshot created: $SNAPSHOT_DIR" >> "$MONITOR_LOG"
      fi
    done
  ) &

  local MONITOR_PID=$!
  echo "$MONITOR_PID" > "$MONITOR_PID_FILE"

  sleep 1
  echo -e "${COLOR_GREEN}✓ Monitor running (PID: $MONITOR_PID)${COLOR_NC}"
}

# Detener monitoreo
stop_monitor() {
  echo -e "${COLOR_BLUE}Stopping OSIRIS File Monitor...${COLOR_NC}"

  if [ ! -f "$MONITOR_PID_FILE" ]; then
    echo -e "${COLOR_YELLOW}Monitor not running${COLOR_NC}"
    return 0
  fi

  local MONITOR_PID=$(cat "$MONITOR_PID_FILE")

  if kill -0 "$MONITOR_PID" 2>/dev/null; then
    kill "$MONITOR_PID" 2>/dev/null
    sleep 1

    # Matar inotifywait también
    pkill -f inotifywait || true

    rm -f "$MONITOR_PID_FILE"
    echo -e "${COLOR_GREEN}✓ Monitor stopped${COLOR_NC}"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Monitor stopped" >> "$MONITOR_LOG"
  else
    echo -e "${COLOR_RED}Monitor process not found${COLOR_NC}"
    rm -f "$MONITOR_PID_FILE"
  fi
}

# Mostrar estado
status_monitor() {
  echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
  echo -e "${COLOR_BLUE}           OSIRIS File Monitor Status${COLOR_NC}"
  echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
  echo ""

  if [ -f "$MONITOR_PID_FILE" ]; then
    local MONITOR_PID=$(cat "$MONITOR_PID_FILE")
    if kill -0 "$MONITOR_PID" 2>/dev/null; then
      echo -e "${COLOR_GREEN}Status: RUNNING${COLOR_NC}"
      echo "PID: $MONITOR_PID"
    else
      echo -e "${COLOR_RED}Status: STOPPED (stale PID file)${COLOR_NC}"
      rm -f "$MONITOR_PID_FILE"
    fi
  else
    echo -e "${COLOR_YELLOW}Status: NOT RUNNING${COLOR_NC}"
  fi

  echo ""
  echo -e "${COLOR_BLUE}Monitored Files (${#MONITORED_FILES[@]}):${COLOR_NC}"
  for file in "${MONITORED_FILES[@]}"; do
    if [ -f "$file" ]; then
      echo "  ✓ $file"
    else
      echo "  ✗ $file (not found)"
    fi
  done

  echo ""
  echo -e "${COLOR_BLUE}Log File:${COLOR_NC} $MONITOR_LOG"

  if [ -f "$MONITOR_LOG" ]; then
    local LOG_SIZE=$(wc -l < "$MONITOR_LOG")
    echo "Log Size: $LOG_SIZE lines"
    echo ""
    echo -e "${COLOR_BLUE}Recent Activity (last 5 events):${COLOR_NC}"
    tail -5 "$MONITOR_LOG" | grep -v "^#" | grep -v "^$" || echo "No events yet"
  fi

  echo ""
  echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
}

# Mostrar log
show_log() {
  if [ ! -f "$MONITOR_LOG" ]; then
    echo "No log file found"
    return 1
  fi

  echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
  echo -e "${COLOR_BLUE}           OSIRIS File Monitor Log${COLOR_NC}"
  echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
  echo ""

  if [ "$2" = "follow" ]; then
    tail -f "$MONITOR_LOG"
  else
    tail -100 "$MONITOR_LOG"
  fi
}

# Main
case "$1" in
  start)
    start_monitor
    ;;
  stop)
    stop_monitor
    ;;
  status)
    status_monitor
    ;;
  log)
    show_log "$@"
    ;;
  restart)
    stop_monitor
    sleep 1
    start_monitor
    ;;
  *)
    echo "OSIRIS File Monitor System"
    echo ""
    echo "Usage: bash ../file_monitor.sh {start|stop|status|log|restart}"
    echo ""
    echo "Commands:"
    echo "  start       Start monitoring critical files"
    echo "  stop        Stop monitoring"
    echo "  status      Show monitor status and recent activity"
    echo "  log         Show full monitor log"
    echo "  log follow  Stream log in real-time"
    echo "  restart     Restart monitoring"
    echo ""
    echo "Note: Requires inotify-tools (install with: sudo apt-get install inotify-tools)"
    exit 1
    ;;
esac
