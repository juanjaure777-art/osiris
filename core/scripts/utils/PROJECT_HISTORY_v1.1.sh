#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Project v1.1
set -euo pipefail

################################################################################
#                      PROJECT HISTORY TRACKER v1.1
#                   Track Project Switches & Time Spent
#
# PROPÓSITO:
#   Registrar cambios de proyecto con timestamps
#   Mostrar tiempo gastado en cada proyecto
#   Recuperar historial de sesiones
#
# USO:
#   bash PROJECT_HISTORY_v1.1.sh log <project_name>   - Log project switch
#   bash PROJECT_HISTORY_v1.1.sh show                  - Show history
#   bash PROJECT_HISTORY_v1.1.sh stats <project>       - Show stats for project
#
################################################################################

# Colores
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# Directorios
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_MEMORY_DIR="$SCRIPT_DIR/PROJECT_MEMORY"
HISTORY_FILE="$PROJECT_MEMORY_DIR/.project_history"

# Crear archivo de historio si no existe
mkdir -p "$PROJECT_MEMORY_DIR"
if [ ! -f "$HISTORY_FILE" ]; then
    echo "[]" > "$HISTORY_FILE"  # JSON array
fi

# ============================================================================
# FUNCIÓN 1: Registrar cambio de proyecto
# ============================================================================
log_project_switch() {
    local project="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local unix_time=$(date +%s)

    # Agregar entrada al historial
    echo "{\"project\": \"$project\", \"switched_at\": \"$timestamp\", \"unix_time\": $unix_time}" >> "$HISTORY_FILE.log"

    echo -e "${GREEN}✅ Logged project switch: $project${NC}"
}

# ============================================================================
# FUNCIÓN 2: Mostrar historial completo
# ============================================================================
show_history() {
    echo ""
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}📖 PROJECT HISTORY${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""

    if [ -f "$HISTORY_FILE.log" ]; then
        echo -e "${CYAN}Latest 20 project switches:${NC}"
        echo ""
        tail -20 "$HISTORY_FILE.log" | sed 's/^/  /'
    else
        echo "No history recorded yet"
    fi

    echo ""
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# ============================================================================
# FUNCIÓN 3: Mostrar estadísticas por proyecto
# ============================================================================
show_project_stats() {
    local project="$1"

    if [ -z "$project" ]; then
        echo -e "${RED}❌ Uso: bash PROJECT_HISTORY_v1.1.sh stats <project_name>${NC}"
        return 1
    fi

    echo ""
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}📊 STATS: $project${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""

    if [ -f "$HISTORY_FILE.log" ]; then
        local switch_count=$(grep "\"project\": \"$project\"" "$HISTORY_FILE.log" 2>/dev/null | wc -l)
        local first_switch=$(grep "\"project\": \"$project\"" "$HISTORY_FILE.log" 2>/dev/null | head -1)
        local last_switch=$(grep "\"project\": \"$project\"" "$HISTORY_FILE.log" 2>/dev/null | tail -1)

        echo -e "${CYAN}Total switches to $project:${NC} ${YELLOW}$switch_count${NC}"
        echo ""

        if [ "$switch_count" -gt 0 ]; then
            echo -e "${CYAN}First switch:${NC} $(echo "$first_switch" | grep -o '"switched_at": "[^"]*"' | cut -d'"' -f4)"
            echo -e "${CYAN}Last switch:${NC} $(echo "$last_switch" | grep -o '"switched_at": "[^"]*"' | cut -d'"' -f4)"
        fi
    else
        echo "No history for $project"
    fi

    echo ""
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# ============================================================================
# MAIN
# ============================================================================
COMMAND="${1:-}"
ARG1="${2:-}"

case "$COMMAND" in
    log)
        if [ -z "$ARG1" ]; then
            echo -e "${RED}❌ Usage: bash PROJECT_HISTORY_v1.1.sh log <project_name>${NC}"
            exit 1
        fi
        log_project_switch "$ARG1"
        ;;
    show)
        show_history
        ;;
    stats)
        show_project_stats "$ARG1"
        ;;
    *)
        echo -e "${CYAN}PROJECT HISTORY TRACKER v1.1${NC}"
        echo ""
        echo "Comandos:"
        echo "  bash PROJECT_HISTORY_v1.1.sh log <name>    - Log project switch"
        echo "  bash PROJECT_HISTORY_v1.1.sh show          - Show full history"
        echo "  bash PROJECT_HISTORY_v1.1.sh stats <name>  - Show stats for project"
        echo ""
        ;;
esac
