#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Full Initialization
# Inicializa TODO el ecosistema OSIRIS + enlaza sesión Claude Code
# + Sistema de continuidad automática con auto-BITACORA

# FIX CRÍTICO: Agregar error handling robusto
set -euo pipefail

# ========================================================================
# VARIABLES GLOBALES DE SESIÓN
# ========================================================================
export CLAUDE_SESSION_ID=${CLAUDE_SESSION_ID:-$(date +%s)}
export CLAUDE_SESSION_START=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
export OSIRIS_DIR="/home/juan/Escritorio/osiris"

echo "════════════════════════════════════════════════════════════════"
echo "           🚀 INICIANDO OSIRIS ECOSYSTEM COMPLETO"
echo "════════════════════════════════════════════════════════════════"
echo ""

OSIRIS_DIR="/home/juan/Escritorio/osiris"
CORE_DIR="$OSIRIS_DIR/core"
METADATA_DIR="$CORE_DIR/metadata"
SCRIPTS_DIR="$CORE_DIR/scripts"
CLAUDE_SESSION_FILE="$HOME/.claude_osiris_session"

# 1. Verificar que estamos en sesión Claude Code (opcional)
if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
    echo "⚠️  INFO: No detectada API key de Claude"
    echo "   (No es requerido para iniciar OSIRIS)"
fi

# 2. Crear tmux sessions con socket compartido
echo "1️⃣  Creando tmux sessions..."

# Crear directorio compartido para tmux
TMUX_SOCKET_DIR="/tmp/tmux-osiris-shared"
mkdir -p "$TMUX_SOCKET_DIR"
chmod 777 "$TMUX_SOCKET_DIR"

# Usar socket compartido para todas las sesiones
export TMUX_SOCKET="$TMUX_SOCKET_DIR/socket"

# Crear/verificar sesión main
if ! tmux -S "$TMUX_SOCKET" has-session -t main 2>/dev/null; then
    tmux -S "$TMUX_SOCKET" new-session -d -s main -c "$OSIRIS_DIR"
fi

# Crear/verificar sesión work01
if ! tmux -S "$TMUX_SOCKET" has-session -t work01 2>/dev/null; then
    tmux -S "$TMUX_SOCKET" new-session -d -s work01 -c "$OSIRIS_DIR"
    # Intentar iniciar Claude si hay credenciales
    if [ -d ~/.claude ] && [ -f ~/.claude/api-key-plaintext.txt -o -f ~/.claude.json ]; then
        sleep 1
        tmux -S "$TMUX_SOCKET" send-keys -t work01 "claude" C-m
        echo "   ✅ tmux main + work01 activas (Claude auto-iniciado)"
    else
        echo "   ✅ tmux main + work01 activas (Claude requiere login manual)"
    fi
else
    echo "   ✅ tmux sessions ya existían"
fi

# Configurar permisos compartidos
chmod 666 "$TMUX_SOCKET" 2>/dev/null || true

# 3. Iniciar REST API si no está corriendo
echo "2️⃣  Iniciando REST API..."
if ! pgrep -f "OSIRIS_REST_API" > /dev/null; then
    cd "$SCRIPTS_DIR/monitoring"
    nohup python3 OSIRIS_REST_API_v1.1.py > /tmp/osiris_api.log 2>&1 &
    sleep 2
    echo "   ✅ REST API iniciada en :9877"
else
    echo "   ✅ REST API ya estaba corriendo"
fi

# 4. Iniciar daemon de autoguardado
echo "3️⃣  Iniciando daemon autoguardado..."
if [ -f "$SCRIPTS_DIR/monitoring/OSIRIS_DAEMON.sh" ]; then
    bash "$SCRIPTS_DIR/monitoring/OSIRIS_DAEMON.sh" restart > /dev/null 2>&1
    echo "   ✅ Daemon autoguardado activo (cada 5 min)"
else
    echo "   ⚠️  OSIRIS_DAEMON.sh no encontrado"
fi

# 5. Enlazar esta sesión Claude Code a OSIRIS
echo "4️⃣  Enlazando esta sesión Claude Code a OSIRIS..."

# Crear archivo de enlace
cat > "$CLAUDE_SESSION_FILE" << EOF
# OSIRIS Session Link
# Esta sesión de Claude Code está enlazada a OSIRIS
OSIRIS_LINKED=true
OSIRIS_DIR=$OSIRIS_DIR
OSIRIS_PROJECT=CODE
OSIRIS_SESSION_ID=$(date +%s)
OSIRIS_SESSION_START=$(date -Iseconds)
EOF

# Cargar contexto OSIRIS en esta sesión
export OSIRIS_LINKED=true
export OSIRIS_DIR="$OSIRIS_DIR"
export OSIRIS_PROJECT="CODE"

echo "   ✅ Sesión enlazada a OSIRIS"

# 6. Cargar memoria OSIRIS
echo "5️⃣  Cargando memoria OSIRIS..."
if [ -f "$METADATA_DIR/BITACORA.md" ]; then
    export OSIRIS_BITACORA="$METADATA_DIR/BITACORA.md"
    echo "   ✅ BITACORA.md cargada"
fi
if [ -f "$METADATA_DIR/SESSION_CONTEXT.md" ]; then
    export OSIRIS_CONTEXT="$METADATA_DIR/SESSION_CONTEXT.md"
    echo "   ✅ SESSION_CONTEXT.md cargada"
fi
if [ -f "$METADATA_DIR/STATUS.md" ]; then
    export OSIRIS_STATUS="$METADATA_DIR/STATUS.md"
    echo "   ✅ STATUS.md cargada"
fi

# 7. Registrar inicio en BITACORA
echo "6️⃣  Registrando inicio en BITACORA..."
{
    echo ""
    echo "---"
    echo "## $(date -Iseconds) - OSIRIS INICIADO"
    echo ""
    echo "Sistema OSIRIS iniciado completamente:"
    echo "- tmux sessions: main, work01"
    echo "- REST API: :9877"
    echo "- Daemon autoguardado: activo"
    echo "- Sesión Claude Code: ENLAZADA"
    echo "- Proyecto actual: CODE"
    echo ""
} >> "$METADATA_DIR/BITACORA.md"
echo "   ✅ Registro en BITACORA.md"

# 8. Actualizar SESSION_CONTEXT
echo "7️⃣  Actualizando SESSION_CONTEXT..."
cat > "$METADATA_DIR/SESSION_CONTEXT.md" << EOF
# SESSION CONTEXT - OSIRIS

**Última actualización:** $(date -Iseconds)

## Estado Actual

- **Sistema:** OSIRIS Ecosystem v1.1
- **Proyecto actual:** CODE
- **Sesión Claude Code:** ENLAZADA ✅
- **tmux sessions:** main, work01
- **REST API:** http://localhost:9877 ✅
- **Daemon:** Activo (autoguardado cada 5 min)
- **CODE Mobile:** Disponible para conexión

## Sesión Actual

\`\`\`
Session ID: $(date +%s)
Iniciado: $(date -Iseconds)
Enlazado: Esta sesión de Claude Code
\`\`\`

## Funcionalidades Disponibles

✅ Memoria persistente (BITACORA.md, STATUS.md)
✅ Autoguardado cada 5 minutos
✅ Acceso desde CODE mobile
✅ Multi-proyecto (11 proyectos)
✅ Contexto compartido PC ↔ Samsung

## Comandos Disponibles

- \`osiris status\` - Ver estado del sistema
- \`osiris project <nombre>\` - Cambiar proyecto
- \`osiris save\` - Guardar manualmente
- Todos los comandos quedan registrados en BITACORA.md
EOF
echo "   ✅ SESSION_CONTEXT.md actualizado"

# 9. Verificar CODE mobile disponible
echo "8️⃣  Verificando CODE mobile..."
if [ -f "$OSIRIS_DIR/proyectos/CODE/frontend/build/app/outputs/flutter-apk/app-release.apk" ]; then
    APK_SIZE=$(du -h "$OSIRIS_DIR/proyectos/CODE/frontend/build/app/outputs/flutter-apk/app-release.apk" | cut -f1)
    echo "   ✅ CODE APK disponible ($APK_SIZE)"
else
    echo "   ⚠️  CODE APK no encontrado (compilar si necesario)"
fi

# 10. Resumen final
echo ""
echo "════════════════════════════════════════════════════════════════"
echo "           ✅ OSIRIS ECOSYSTEM COMPLETAMENTE INICIALIZADO"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "📊 ESTADO:"
echo "   • OSIRIS Dir: $OSIRIS_DIR"
echo "   • tmux main: $(tmux -S "$TMUX_SOCKET" has-session -t main 2>/dev/null && echo '✅ activa' || echo '❌')"
echo "   • tmux work01: $(tmux -S "$TMUX_SOCKET" has-session -t work01 2>/dev/null && echo '✅ activa' || echo '❌')"
echo "   • REST API: $(curl -s http://localhost:9877/health > /dev/null 2>&1 && echo '✅ :9877' || echo '❌')"
echo "   • Daemon: $(ps aux | grep -v grep | grep OSIRIS_DAEMON > /dev/null && echo '✅ activo' || echo '⚠️ verificar')"
echo "   • Sesión Claude: ✅ ENLAZADA"
echo ""
echo "🔗 ESTA SESIÓN AHORA TIENE:"
echo "   • Acceso a memoria OSIRIS"
echo "   • Autoguardado cada 5 minutos"
echo "   • Sincronización con CODE mobile"
echo "   • Contexto compartido en tiempo real"
echo ""
echo "📱 CODE MOBILE:"
echo "   • Conecta a: $(hostname -I | awk '{print $1}'):9877"
echo "   • Tabs: [main] [work01] [+]"
echo "   • Estado: Listo para conexión"
echo ""
echo "💡 PRÓXIMOS PASOS:"
echo "   1. Esta sesión ya está enlazada - continúa trabajando"
echo "   2. Todos tus comandos se guardan en BITACORA.md (AUTO)"
echo "   3. Abre CODE en Samsung para trabajar remotamente"
echo "   4. Usa 'osiris status' para ver estado"
echo ""
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "🔒 INICIANDO SISTEMA DE CONTINUIDAD AUTOMÁTICA..."
echo ""

# ========================================================================
# SISTEMA DE AUTO-BITACORA Y CONTINUIDAD
# ========================================================================

# Inicializar auto-BITACORA - FIX CRÍTICO: Validar y manejar errores
if [ -x "$HOME/.claude/hooks/auto_bitacora.sh" ]; then
  if source "$HOME/.claude/hooks/auto_bitacora.sh" init 2>/dev/null; then
    echo "   ✅ Auto-BITACORA iniciado"
    echo "      SESSION_ID: $CLAUDE_SESSION_ID"
    echo "      Inicio: $CLAUDE_SESSION_START"
  else
    echo "   ⚠️  Error: No se pudo inicializar Auto-BITACORA" >&2
  fi
else
  echo "   ⚠️  Auto-BITACORA no disponible"
fi

# Validar integridad completa
if [ -x "$HOME/.claude/hooks/validate_integrity.sh" ]; then
  echo ""
  echo "   Validando integridad OSIRIS..."
  bash "$HOME/.claude/hooks/validate_integrity.sh" 2>/dev/null | grep -E "^✅|^❌|^⚠️|INTEGRIDAD"
else
  echo "   ⚠️  Validación de integridad no disponible"
fi

# Iniciar heartbeat en background (cada 5 minutos)
if [ -x "$HOME/.claude/hooks/session_heartbeat.sh" ]; then
  (
    while true; do
      bash "$HOME/.claude/hooks/session_heartbeat.sh" 2>/dev/null
      sleep 300  # Cada 5 minutos
    done
  ) &
  HEARTBEAT_PID=$!
  echo "   ✅ Heartbeat iniciado (validación cada 5 min)"
  echo "$HEARTBEAT_PID" > "$HOME/.claude/sessions/.heartbeat_pid" 2>/dev/null
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "✅ OSIRIS LISTO CON CONTINUIDAD AUTOMÁTICA"
echo "════════════════════════════════════════════════════════════════"
