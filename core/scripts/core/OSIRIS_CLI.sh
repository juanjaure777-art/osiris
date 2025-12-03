#!/bin/bash
set -euo pipefail

################################################################################
#                         OSIRIS INTERACTIVE CLI v1.1
#               © 2025 Juan F Jauregui - Intelligent Project Memory
#               Natural Language Command Interface for BRAIN System
#
# PROPÓSITO:
#   Interfaz interactiva que acepta comandos en lenguaje natural
#   y los traduce en operaciones del sistema OSIRIS/BRAIN
#
# USO:
#   bash /home/juan/Escritorio/osiris/../OSIRIS_CLI.sh
#   O simplemente: osiris
#
# COMANDOS (lenguaje natural):
#   "inicia osiris"           → Iniciar BRAIN con contexto
#   "abre una nueva ventana"  → Crear nueva instancia de trabajo
#   "muestra el historial"    → Mostrar BITACORA
#   "estado"                  → Ver STATUS del sistema
#   "contexto"                → Ver SESSION_CONTEXT
#   "ayuda"                   → Mostrar ayuda
#
################################################################################

# FIX: Agregar error handling robusto
set -euo pipefail

# Colores
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Directorios
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OSIRIS_DIR="$(cd "$CORE_DIR/.." && pwd)"

# Archivos de contexto
BITACORA="$CORE_DIR/metadata/BITACORA.md"
SESSION_CONTEXT="$CORE_DIR/metadata/SESSION_CONTEXT.md"
STATUS="$CORE_DIR/metadata/STATUS.md"
BRAIN_SCRIPT="$SCRIPT_DIR/BRAIN.sh"

# FIX: Validar archivos críticos antes de usar
if [ ! -f "$BRAIN_SCRIPT" ]; then
    echo -e "${RED}❌ ERROR: BRAIN.sh no encontrado en $BRAIN_SCRIPT${NC}" >&2
    exit 1
fi

# Función: Banner principal
show_welcome_banner() {
    clear
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${MAGENTA}╔════════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${MAGENTA}║${NC}                   ${GREEN}🧠 OSIRIS - INTELIGENCIA CENTRAL ${NC}                     ${MAGENTA}║${NC}"
    echo -e "${MAGENTA}║${NC}                    ${CYAN}Brain System - v1.0 Operativo${NC}                       ${MAGENTA}║${NC}"
    echo -e "${MAGENTA}╚════════════════════════════════════════════════════════════════════════════════╝${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${CYAN}Bienvenido al Centro de Control OSIRIS${NC}"
    echo -e "Escribe comandos en lenguaje natural para trabajar con el sistema"
    echo ""
}

# Función: Mostrar ayuda
show_help() {
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}🎯 COMANDOS DISPONIBLES${NC}"
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${CYAN}INICIALIZACIÓN:${NC}"
    echo "  • inicia osiris              → Iniciar BRAIN con contexto completo"
    echo "  • abre una nueva ventana     → Crear nueva instancia de trabajo"
    echo "  • abre una ventana dev       → Crear instancia de desarrollo"
    echo ""
    echo -e "${CYAN}INFORMACIÓN:${NC}"
    echo "  • muestra el historial       → Ver BITACORA (sesiones anteriores)"
    echo "  • muestra contexto           → Ver SESSION_CONTEXT (estado actual)"
    echo "  • estado                     → Ver STATUS (estado del sistema)"
    echo "  • info                       → Información completa del sistema"
    echo ""
    echo -e "${CYAN}PROYECTOS:${NC}"
    echo "  • continuemos con <nombre>   → Cambiar a un proyecto y cargar contexto"
    echo "  • proyectos                  → Ver todos los proyectos y su estado"
    echo ""
    echo -e "${CYAN}DAEMON (AUTOSAVE):${NC}"
    echo "  • iniciar daemon             → Iniciar autosave cada 3 minutos"
    echo "  • detener daemon             → Detener el daemon"
    echo "  • estado daemon              → Ver estado actual del daemon"
    echo ""
    echo -e "${CYAN}UTILIDADES:${NC}"
    echo "  • ayuda                      → Mostrar esta ayuda"
    echo "  • salir                      → Cerrar OSIRIS"
    echo ""
    echo -e "${YELLOW}═══════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Función: Mostrar BITACORA (historial)
show_history() {
    echo ""
    echo -e "${YELLOW}📖 HISTORIAL DE SESIONES (BITACORA)${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    if [ -f "$BITACORA" ]; then
        tail -15 "$BITACORA"
    else
        echo -e "${RED}❌ Archivo BITACORA no encontrado${NC}"
    fi
    echo ""
}

# Función: Mostrar SESSION_CONTEXT
show_session_context() {
    echo ""
    echo -e "${YELLOW}🎯 CONTEXTO ACTUAL (SESSION_CONTEXT)${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    if [ -f "$SESSION_CONTEXT" ]; then
        head -30 "$SESSION_CONTEXT"
    else
        echo -e "${RED}❌ Archivo SESSION_CONTEXT no encontrado${NC}"
    fi
    echo ""
}

# Función: Mostrar STATUS
show_system_status() {
    echo ""
    echo -e "${YELLOW}📊 ESTADO DEL SISTEMA (STATUS)${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    if [ -f "$STATUS" ]; then
        head -20 "$STATUS"
    else
        echo -e "${RED}❌ Archivo STATUS no encontrado${NC}"
    fi
    echo ""
}

# Función: Mostrar información del sistema
show_system_info() {
    echo ""
    echo -e "${YELLOW}ℹ️  INFORMACIÓN COMPLETA DEL SISTEMA${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${CYAN}📍 Ubicación:${NC}"
    echo "   OSIRIS_DIR: $OSIRIS_DIR"
    echo "   CORE_DIR: $CORE_DIR"
    echo ""
    echo -e "${CYAN}📚 Archivos de Contexto:${NC}"
    [ -f "$BITACORA" ] && echo "   ✅ BITACORA.md ($(wc -l < $BITACORA) líneas)" || echo "   ❌ BITACORA.md"
    [ -f "$SESSION_CONTEXT" ] && echo "   ✅ SESSION_CONTEXT.md ($(wc -l < $SESSION_CONTEXT) líneas)" || echo "   ❌ SESSION_CONTEXT.md"
    [ -f "$STATUS" ] && echo "   ✅ STATUS.md ($(wc -l < $STATUS) líneas)" || echo "   ❌ STATUS.md"
    echo ""
    echo -e "${CYAN}⚙️  Sistema:${NC}"
    echo "   Hostname: $(hostname)"
    echo "   Usuario: $(whoami)"
    echo "   Fecha: $(date '+%Y-%m-%d %H:%M:%S')"
    echo ""
}

# Función: Procesar comando en lenguaje natural
process_command() {
    local command="$1"

    # Convertir a minúsculas para comparación
    local cmd_lower=$(echo "$command" | tr '[:upper:]' '[:lower:]')

    # Determinar qué hacer basado en el comando
    if [[ "$cmd_lower" =~ "inicia osiris" ]]; then
        echo -e "${GREEN}✅ Iniciando OSIRIS BRAIN en modo principal...${NC}"
        echo ""
        bash "$BRAIN_SCRIPT" main

    elif [[ "$cmd_lower" =~ "abre una ventana" ]] || [[ "$cmd_lower" =~ "nueva ventana" ]]; then
        echo -e "${GREEN}✅ Creando nueva instancia de trabajo...${NC}"
        echo ""
        bash "$BRAIN_SCRIPT" work_01

    elif [[ "$cmd_lower" =~ "ventana dev" ]]; then
        echo -e "${GREEN}✅ Creando instancia de desarrollo...${NC}"
        echo ""
        bash "$BRAIN_SCRIPT" dev

    elif [[ "$cmd_lower" =~ "historial" ]]; then
        show_history

    elif [[ "$cmd_lower" =~ "contexto" ]]; then
        show_session_context

    elif [[ "$cmd_lower" =~ "estado" ]] && [[ "$cmd_lower" =~ "daemon" ]]; then
        # FIX: Check "estado daemon" FIRST (more specific pattern)
        echo -e "${CYAN}📊 Estado del daemon${NC}"
        bash "$CORE_DIR/scripts/monitoring/OSIRIS_DAEMON.sh" status

    elif [[ "$cmd_lower" =~ "estado" ]]; then
        show_system_status

    elif [[ "$cmd_lower" =~ "info" ]]; then
        show_system_info

    elif [[ "$cmd_lower" =~ "ayuda" ]] || [[ "$cmd_lower" =~ "help" ]] || [[ "$cmd_lower" =~ "?" ]]; then
        show_help

    elif [[ "$cmd_lower" =~ "continuemos" ]] || [[ "$cmd_lower" =~ "cambiar a" ]] || [[ "$cmd_lower" =~ "switch" ]]; then
        # Extraer nombre del proyecto
        local project_name=$(echo "$command" | sed -E 's/.*continuemos con //i' | sed -E 's/.*cambiar a //i' | sed -E 's/.*switch //i' | awk '{print $1}')

        if [ -z "$project_name" ]; then
            echo -e "${YELLOW}⚠️  Uso: continuemos con <nombre_proyecto>${NC}"
            echo ""
            bash "$CORE_DIR/scripts/utils/PROJECT_MEMORY_MANAGER.sh" list
        else
            echo -e "${GREEN}✅ Cambiando a proyecto: $project_name${NC}"
            echo ""
            bash "$CORE_DIR/scripts/utils/PROJECT_MEMORY_MANAGER.sh" continue "$project_name"
        fi

    elif [[ "$cmd_lower" =~ "dashboard" ]] || [[ "$cmd_lower" =~ "realtime" ]] || [[ "$cmd_lower" =~ "status realtime" ]]; then
        bash "$CORE_DIR/scripts/utils/DASHBOARD_v1.1.sh"  # TODO: Script no existe aún

    elif [[ "$cmd_lower" =~ "historial" ]] && [[ ! "$cmd_lower" =~ "muestra" ]]; then
        bash "$CORE_DIR/scripts/utils/PROJECT_HISTORY_v1.1.sh" show

    elif [[ "$cmd_lower" =~ "add task" ]] || [[ "$cmd_lower" =~ "nueva tarea" ]]; then
        # Extract project and task
        local project=$(echo "$command" | sed -E 's/.*add task //i' | sed -E 's/.*nueva tarea //i' | awk '{print $1}')
        local task=$(echo "$command" | sed -E 's/.*add task [^ ]+ //i' | sed -E 's/.*nueva tarea [^ ]+ //i')
        if [ -n "$project" ] && [ -n "$task" ]; then
            bash "$CORE_DIR/scripts/utils/TODO_MANAGER_v1.1.sh"  # TODO: Script no existe aún add "$project" "$task"
        else
            echo -e "${YELLOW}⚠️  Usage: add task <project> \"description\"${NC}"
        fi

    elif [[ "$cmd_lower" =~ "tasks" ]] || [[ "$cmd_lower" =~ "tareas" ]]; then
        local project=$(echo "$command" | sed -E 's/.*tasks //i' | sed -E 's/.*tareas //i' | awk '{print $1}')
        if [ -n "$project" ]; then
            bash "$CORE_DIR/scripts/utils/TODO_MANAGER_v1.1.sh"  # TODO: Script no existe aún list "$project"
        else
            bash "$CORE_DIR/scripts/utils/TODO_MANAGER_v1.1.sh"  # TODO: Script no existe aún all
        fi

    elif [[ "$cmd_lower" =~ "done task" ]] || [[ "$cmd_lower" =~ "tarea hecha" ]]; then
        local project=$(echo "$command" | sed -E 's/.*done task //i' | sed -E 's/.*tarea hecha //i' | awk '{print $1}')
        local task_id=$(echo "$command" | sed -E 's/.*done task [^ ]+ //i' | sed -E 's/.*tarea hecha [^ ]+ //i' | awk '{print $1}')
        if [ -n "$project" ] && [ -n "$task_id" ]; then
            bash "$CORE_DIR/scripts/utils/TODO_MANAGER_v1.1.sh"  # TODO: Script no existe aún done "$project" "$task_id"
        fi

    elif [[ "$cmd_lower" =~ "proyectos" ]] || [[ "$cmd_lower" =~ "trackear" ]] || [[ "$cmd_lower" =~ "todos los proyectos" ]]; then
        echo -e "${GREEN}📊 Trackeo de todos los proyectos${NC}"
        echo ""
        bash "$CORE_DIR/scripts/utils/PROJECT_MEMORY_MANAGER.sh" track

    elif [[ "$cmd_lower" =~ "daemon" ]] || [[ "$cmd_lower" =~ "autosave" ]]; then
        # Procesar subcomandos del daemon
        if [[ "$cmd_lower" =~ "iniciar" ]] || [[ "$cmd_lower" =~ "start" ]]; then
            echo -e "${GREEN}✅ Iniciando daemon de autosave${NC}"
            bash "$CORE_DIR/scripts/monitoring/OSIRIS_DAEMON.sh" start
        elif [[ "$cmd_lower" =~ "detener" ]] || [[ "$cmd_lower" =~ "stop" ]]; then
            echo -e "${GREEN}✅ Deteniendo daemon${NC}"
            bash "$CORE_DIR/scripts/monitoring/OSIRIS_DAEMON.sh" stop
        elif [[ "$cmd_lower" =~ "estado" ]] || [[ "$cmd_lower" =~ "status" ]]; then
            echo -e "${CYAN}📊 Estado del daemon${NC}"
            bash "$CORE_DIR/scripts/monitoring/OSIRIS_DAEMON.sh" status
        else
            echo -e "${YELLOW}⚠️  Comandos disponibles:${NC}"
            echo "   • iniciar daemon    → Iniciar autosave"
            echo "   • detener daemon    → Detener daemon"
            echo "   • estado daemon     → Ver estado"
        fi

    elif [[ "$cmd_lower" =~ "salir" ]] || [[ "$cmd_lower" =~ "exit" ]] || [[ "$cmd_lower" =~ "quit" ]]; then
        echo ""
        echo -e "${GREEN}👋 OSIRIS se mantiene en espera. Hasta luego.${NC}"
        echo ""
        exit 0

    else
        echo -e "${RED}❌ Comando no reconocido: '$command'${NC}"
        echo ""
        echo -e "${CYAN}Escribe 'ayuda' para ver los comandos disponibles${NC}"
        echo ""
    fi
}

# Función: Prompt interactivo
interactive_prompt() {
    show_welcome_banner
    show_help

    while true; do
        echo -n -e "${GREEN}OSIRIS>${NC} "
        read -r user_input

        # Skip si está vacío
        if [ -z "$user_input" ]; then
            continue
        fi

        # Procesar el comando
        process_command "$user_input"
    done
}

# Función: Modo comando directo (para ejecutar un solo comando)
# FIX ALTO RIESGO: Usar "$@" para preservar argumentos correctamente
direct_command_mode() {
    # Pasar argumentos directamente sin word splitting
    process_command "$@"
}

# MAIN
if [ $# -eq 0 ]; then
    # Modo interactivo
    interactive_prompt
else
    # Modo comando directo
    direct_command_mode "$@"
fi
