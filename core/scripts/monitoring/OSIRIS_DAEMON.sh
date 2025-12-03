#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Project v1.1
set -euo pipefail

################################################################################
#                        OSIRIS AUTOSAVE DAEMON v1.0
#              Ejecuta continuamente en background cada 3 minutos
#
# PROPÓSITO:
#   Monitorear y guardar automáticamente el contexto del proyecto actual
#   Permite cambiar de proyecto sin perder datos
#   Autosave completamente transparente (sin intervención del usuario)
#
# USO:
#   bash /home/juan/Escritorio/osiris/../OSIRIS_DAEMON.sh start
#   bash /home/juan/Escritorio/osiris/../OSIRIS_DAEMON.sh stop
#   bash /home/juan/Escritorio/osiris/../OSIRIS_DAEMON.sh status
#   bash /home/juan/Escritorio/osiris/../OSIRIS_DAEMON.sh restart
#
################################################################################

set -e

# Colores
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# Directorios
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OSIRIS_DIR="$(cd "$CORE_DIR/.." && pwd)"
DAEMON_PID_FILE="/tmp/osiris_daemon.pid"
DAEMON_LOG="/tmp/osiris_daemon.log"
PROJECT_MEMORY_MANAGER="$CORE_DIR/scripts/utils/PROJECT_MEMORY_MANAGER.sh"

# ============================================================================
# FUNCIÓN: Iniciar el daemon
# ============================================================================
start_daemon() {
    # Verificar si ya está corriendo
    if [ -f "$DAEMON_PID_FILE" ]; then
        local old_pid=$(cat "$DAEMON_PID_FILE")
        if ps -p "$old_pid" > /dev/null 2>&1; then
            echo -e "${YELLOW}⚠️  Daemon ya está corriendo (PID: $old_pid)${NC}"
            return 0
        fi
    fi

    # Iniciar daemon en background
    daemon_loop > "$DAEMON_LOG" 2>&1 &
    local daemon_pid=$!

    # Guardar PID
    echo "$daemon_pid" > "$DAEMON_PID_FILE"

    echo -e "${GREEN}✅ Daemon iniciado (PID: $daemon_pid)${NC}"
    echo -e "${CYAN}   Autosave cada 3 minutos${NC}"
    echo -e "${CYAN}   Log: $DAEMON_LOG${NC}"

    return 0
}

# ============================================================================
# FUNCIÓN: Detener el daemon
# ============================================================================
stop_daemon() {
    if [ -f "$DAEMON_PID_FILE" ]; then
        local pid=$(cat "$DAEMON_PID_FILE")

        if ps -p "$pid" > /dev/null 2>&1; then
            kill "$pid" 2>/dev/null || true
            rm -f "$DAEMON_PID_FILE"
            echo -e "${GREEN}✅ Daemon detenido${NC}"
        else
            rm -f "$DAEMON_PID_FILE"
            echo -e "${YELLOW}⚠️  Daemon no estaba corriendo${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Daemon no estaba corriendo${NC}"
    fi
}

# ============================================================================
# FUNCIÓN: Verificar estado del daemon
# ============================================================================
status_daemon() {
    if [ -f "$DAEMON_PID_FILE" ]; then
        local pid=$(cat "$DAEMON_PID_FILE")

        if ps -p "$pid" > /dev/null 2>&1; then
            echo -e "${GREEN}✅ Daemon corriendo${NC}"
            echo -e "   PID: $pid"
            echo -e "   Log: tail -f $DAEMON_LOG"
            return 0
        else
            echo -e "${YELLOW}⚠️  Daemon no está corriendo (PID stale)${NC}"
            rm -f "$DAEMON_PID_FILE"
            return 1
        fi
    else
        echo -e "${RED}❌ Daemon no está corriendo${NC}"
        return 1
    fi
}

# ============================================================================
# FUNCIÓN: Loop principal del daemon (se ejecuta cada 3 minutos)
# ============================================================================
daemon_loop() {
    local last_save_time=0
    local save_interval=180  # 3 minutos en segundos

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] 🧠 Daemon OSIRIS iniciado"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ⏱️  Autosave cada 3 minutos"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] 📁 Monitorando proyectos..."

    # Loop infinito
    while true; do
        local current_time=$(date +%s)
        local time_elapsed=$((current_time - last_save_time))

        # Si pasaron 3 minutos o más, hacer autosave
        if [ $time_elapsed -ge $save_interval ]; then
            # Obtener información del proyecto actual
            local current_project=$(get_current_project)

            if [ -n "$current_project" ]; then
                local context=$(generate_context "$current_project")

                # Usar PROJECT_MEMORY_MANAGER para guardar
                if [ -f "$PROJECT_MEMORY_MANAGER" ]; then
                    bash "$PROJECT_MEMORY_MANAGER" save "$current_project" "$context" 2>/dev/null || true
                fi

                echo "[$(date '+%Y-%m-%d %H:%M:%S')] 💾 Autosave: $current_project"
            fi

            last_save_time=$current_time
        fi

        # Esperar 10 segundos antes de verificar nuevamente
        # (No queremos hacer polling cada segundo)
        sleep 10
    done
}

# ============================================================================
# FUNCIÓN: Obtener el proyecto actual
# ============================================================================
get_current_project() {
    # Intenta leer del archivo .current_project
    local current_file="$SISTEMA_DIR/PROJECT_MEMORY/.current_project"

    if [ -f "$current_file" ]; then
        cat "$current_file"
    else
        # Si no existe, intenta detectar desde la rama git
        if git rev-parse --git-dir > /dev/null 2>&1; then
            basename "$(git rev-parse --show-toplevel)"
        fi
    fi
}

# ============================================================================
# FUNCIÓN: Generar contexto de sesión
# ============================================================================
generate_context() {
    local project="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    # Información básica del proyecto
    local context="📁 Proyecto: $project"
    context="$context | ⏰ Timestamp: $timestamp"

    # Intenta agregar información de git si está disponible
    if git rev-parse --git-dir > /dev/null 2>&1; then
        local branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
        local status=$(git status --short | wc -l)
        context="$context | 🌳 Branch: $branch | 📝 Changes: $status"
    fi

    # Agregar PWD
    context="$context | 📂 CWD: $(pwd)"

    echo "$context"
}

# ============================================================================
# FUNCIÓN: Mostrar ayuda
# ============================================================================
show_help() {
    echo -e "${CYAN}🧠 OSIRIS DAEMON v1.0${NC}"
    echo ""
    echo -e "${YELLOW}USO:${NC}"
    echo "   bash OSIRIS_DAEMON.sh [comando]"
    echo ""
    echo -e "${YELLOW}COMANDOS:${NC}"
    echo "   start     Iniciar daemon de autosave"
    echo "   stop      Detener daemon"
    echo "   status    Ver estado del daemon"
    echo "   restart   Reiniciar daemon"
    echo "   help      Mostrar esta ayuda"
    echo ""
    echo -e "${CYAN}CARACTERÍSTICAS:${NC}"
    echo "   • Autosave cada 3 minutos"
    echo "   • Corre silenciosamente en background"
    echo "   • Monitorea el proyecto actual"
    echo "   • Guarda contexto automáticamente"
    echo "   • Sin intervención del usuario"
    echo ""
}

# ============================================================================
# MAIN - Procesar argumentos
# ============================================================================

COMMAND="${1:-help}"

case "$COMMAND" in
    start)
        start_daemon
        ;;
    stop)
        stop_daemon
        ;;
    status)
        status_daemon
        ;;
    restart)
        stop_daemon
        sleep 1
        start_daemon
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo -e "${RED}❌ Comando desconocido: '$COMMAND'${NC}"
        echo ""
        show_help
        exit 1
        ;;
esac
