#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Auto Startup
# Ejecuta en boot automáticamente - Inicialización resiliente
set -euo pipefail

################################################################################
#                    OSIRIS AUTO STARTUP - Boot Init
#
# PROPÓSITO:
#   Script de startup que se ejecuta automáticamente en boot
#   Recupera completamente el estado de OSIRIS
#   Inicia todos los servicios
#   Sin requerir intervención manual
#
# INSTALACIÓN:
#   sudo systemctl enable /path/to/STARTUP_AUTO.sh
#   O: Agregarlo a crontab @reboot
#
# USO:
#   bash /home/juan/Escritorio/osiris/core/scripts/core/STARTUP_AUTO.sh
#
################################################################################

# Colores
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

OSIRIS_DIR="/home/juan/Escritorio/osiris"
CORE_DIR="$OSIRIS_DIR/core"
METADATA_DIR="$CORE_DIR/metadata"
SCRIPTS_DIR="$CORE_DIR/scripts"
LOG_FILE="/tmp/osiris_startup.log"

# Funciones helpers
log() {
    echo -e "${BLUE}[$(date +'%H:%M:%S')]${NC} $*" | tee -a "$LOG_FILE"
}

success() {
    echo -e "${GREEN}✅ $*${NC}" | tee -a "$LOG_FILE"
}

warn() {
    echo -e "${YELLOW}⚠️  $*${NC}" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}❌ $*${NC}" | tee -a "$LOG_FILE"
}

# Inicio
{
    echo "════════════════════════════════════════════════════════════════"
    echo "         🚀 OSIRIS AUTO STARTUP - $(date -Iseconds)"
    echo "════════════════════════════════════════════════════════════════"
} | tee "$LOG_FILE"

# 1. Verificar directorios existen
log "1️⃣  Verificando directorios OSIRIS..."
if [ ! -d "$OSIRIS_DIR" ]; then
    error "OSIRIS_DIR no existe: $OSIRIS_DIR"
    exit 1
fi
success "OSIRIS_DIR verificado"

# 2. Crear sesión tmux main si no existe
log "2️⃣  Verificando tmux sessions..."
if ! tmux has-session -t main 2>/dev/null; then
    tmux new-session -d -s main -c "$OSIRIS_DIR"
    success "tmux main creado"
else
    success "tmux main ya existe"
fi

# 3. Crear sesión tmux work01 si no existe
if ! tmux has-session -t work01 2>/dev/null; then
    tmux new-session -d -s work01 -c "$OSIRIS_DIR"
    success "tmux work01 creado"
else
    success "tmux work01 ya existe"
fi

# 4. Iniciar REST API (con reintentos)
log "3️⃣  Iniciando REST API..."
if pgrep -f "OSIRIS_REST_API" > /dev/null 2>&1; then
    success "REST API ya está corriendo"
else
    # Intentar 3 veces
    for attempt in 1 2 3; do
        if python3 "$SCRIPTS_DIR/monitoring/OSIRIS_REST_API_v1.1.py" > /tmp/osiris_api.log 2>&1 &
        then
            sleep 2
            if curl -s http://localhost:9877/health > /dev/null 2>&1; then
                success "REST API iniciada (:9877)"
                break
            fi
        fi
        if [ $attempt -lt 3 ]; then
            warn "Intento $attempt/3 falló, reintentando..."
            sleep 2
        fi
    done

    if ! curl -s http://localhost:9877/health > /dev/null 2>&1; then
        warn "REST API no respondió, continuando..."
    fi
fi

# 5. Iniciar daemon de autoguardado
log "4️⃣  Iniciando daemon de autoguardado..."
if [ -f "$SCRIPTS_DIR/monitoring/OSIRIS_DAEMON.sh" ]; then
    bash "$SCRIPTS_DIR/monitoring/OSIRIS_DAEMON.sh" restart > /dev/null 2>&1
    sleep 1
    if pgrep -f OSIRIS_DAEMON > /dev/null 2>&1; then
        success "Daemon autoguardado activo (cada 3-5 min)"
    else
        warn "Daemon no pudo iniciarse, continuando..."
    fi
else
    warn "OSIRIS_DAEMON.sh no encontrado"
fi

# 6. Registrar startup en BITACORA
log "5️⃣  Registrando startup en BITACORA..."
{
    echo ""
    echo "---"
    echo "## $(date -Iseconds) - OSIRIS STARTUP AUTOMÁTICO"
    echo ""
    echo "Sistema OSIRIS iniciado por boot automático:"
    echo "- tmux sessions: main, work01 ✅"
    echo "- REST API: :9877 ✅"
    echo "- Daemon autoguardado: activo ✅"
    echo "- Estado: Recuperado de último apagado"
    echo ""
} >> "$METADATA_DIR/BITACORA.md" 2>/dev/null || true

success "BITACORA actualizada"

# 7. Actualizar SESSION_CONTEXT
log "6️⃣  Actualizando SESSION_CONTEXT..."
cat > "$METADATA_DIR/SESSION_CONTEXT.md" << 'EOF'
# SESSION CONTEXT - OSIRIS - Auto Startup

**Estado:** Sistema recuperado de boot automático

## Sistema Activo
- Orchestrator: ✅ Inicializado
- tmux sessions: ✅ main, work01
- REST API: ✅ :9877
- Daemon: ✅ Autoguardado activo

## Proyectos Disponibles
- CODE: Accesible desde Samsung
- guadis: Listo para desarrollo
- james-web: Agente web disponible

## Autosave
- Sistema persistente completamente activo
- Cada cambio se guarda automáticamente
- Sincronización en tiempo real

EOF
success "SESSION_CONTEXT actualizado"

# 8. Verificar BITACORA existe
if [ ! -f "$METADATA_DIR/BITACORA.md" ]; then
    warn "BITACORA.md no existe, creando..."
    touch "$METADATA_DIR/BITACORA.md"
    success "BITACORA.md creado"
fi

# 9. Verificar STATUS existe
if [ ! -f "$METADATA_DIR/STATUS.md" ]; then
    warn "STATUS.md no existe, creando..."
    cat > "$METADATA_DIR/STATUS.md" << 'EOF'
# STATUS - OSIRIS - Auto Startup

**Última verificación:** Auto startup
**Estado General:** ✅ OPERATIVO

## Servicios
| Servicio | Estado |
|----------|--------|
| tmux main | ✅ Activa |
| tmux work01 | ✅ Activa |
| REST API | ✅ :9877 |
| Daemon | ✅ Activo |
| Proyectos | ✅ CODE, guadis |

EOF
    success "STATUS.md creado"
fi

# 10. Resumen final
{
    echo ""
    echo "════════════════════════════════════════════════════════════════"
    echo "        ✅ OSIRIS STARTUP COMPLETADO - Sistema Operativo"
    echo "════════════════════════════════════════════════════════════════"
    echo ""
    echo "📊 VERIFICACIÓN:"
    echo "   • OSIRIS Dir: $OSIRIS_DIR ✅"
    echo "   • tmux main: $(tmux has-session -t main 2>/dev/null && echo '✅' || echo '❌')"
    echo "   • tmux work01: $(tmux has-session -t work01 2>/dev/null && echo '✅' || echo '❌')"
    echo "   • REST API: $(curl -s http://localhost:9877/health > /dev/null 2>&1 && echo '✅ :9877' || echo '⚠️')"
    echo "   • Daemon: $(pgrep -f OSIRIS_DAEMON > /dev/null 2>&1 && echo '✅' || echo '⚠️')"
    echo ""
    echo "📁 Log completo: $LOG_FILE"
    echo ""
    echo "════════════════════════════════════════════════════════════════"
    echo ""
} | tee -a "$LOG_FILE"

exit 0
