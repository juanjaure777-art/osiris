#!/bin/bash
set -euo pipefail

################################################################################
#              🚀 INICIAR AUTO-UPDATE - Se ejecuta al abrir Claude             #
################################################################################

AUTOUPDATE_SCRIPT="/home/juan/Escritorio/osiris/UTILIDADES/auto-update.sh"
PID_FILE="/tmp/claude-autoupdate.pid"
INTERVAL=300  # 5 minutos en segundos

# Verificar si ya está corriendo
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE")
    if kill -0 "$OLD_PID" 2>/dev/null; then
        exit 0  # Ya está corriendo
    fi
fi

# Función para ejecutar updates continuamente
run_autoupdate_loop() {
    while true; do
        bash "$AUTOUPDATE_SCRIPT" 2>/dev/null || true
        sleep "$INTERVAL"
    done
}

# Lanzar en background
(
    run_autoupdate_loop &
    echo $! > "$PID_FILE"
) &

exit 0
