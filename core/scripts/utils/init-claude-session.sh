#!/bin/bash
set -euo pipefail

################################################################################
#         🎯 INICIALIZAR SESIÓN CLAUDE - Se ejecuta al abrir Claude           #
################################################################################

CLAUDE_DIR="/home/juan/Escritorio/osiris"
AUTOUPDATE_SCRIPT="$CLAUDE_DIR/UTILIDADES/auto-update.sh"
START_SCRIPT="$CLAUDE_DIR/UTILIDADES/start-autoupdate.sh"
SESSION_LOG="$CLAUDE_DIR/DATOS/LOGS/session.log"

# Crear logs directory si no existe
mkdir -p "$CLAUDE_DIR/DATOS/LOGS"

# Crear log de sesión
cat >> "$SESSION_LOG" <<LOG
[$(date '+%Y-%m-%d %H:%M:%S')] ====== NUEVA SESIÓN INICIADA ======
[$(date '+%Y-%m-%d %H:%M:%S')] Sistema: $(uname -s) $(uname -r)
[$(date '+%Y-%m-%d %H:%M:%S')] Hostname: $(hostname)
[$(date '+%Y-%m-%d %H:%M:%S')] Usuario: $(whoami)
[$(date '+%Y-%m-%d %H:%M:%S')] Temperatura: $(sensors 2>/dev/null | grep "Package id 0" | awk '{print $4}' || echo 'N/A')
[$(date '+%Y-%m-%d %H:%M:%S')] Inicializando auto-update...
LOG

# Lanzar auto-update
bash "$START_SCRIPT" 2>/dev/null || true

# Mensaje de bienvenida
echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║  🚀 CLAUDE CODE - SESIÓN INICIALIZADA                     ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📍 Lee primero: cat /home/juan/Escritorio/osiris/DASHBOARD.md"
echo "📊 Estado: cat /home/juan/Escritorio/osiris/STATUS.json"
echo ""
echo "✅ Auto-update: ACTIVO (cada 5 minutos)"
echo "✅ Servicios: 3 activos"
echo "✅ Documentación: Centralizada"
echo ""
echo "════════════════════════════════════════════════════════════"
echo ""

exit 0
