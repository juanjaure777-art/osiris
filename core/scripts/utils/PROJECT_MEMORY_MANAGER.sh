#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Project v1.1
set -euo pipefail

################################################################################
#                    PROJECT MEMORY MANAGER v1.0
#              Sistema Dinámico de Memoria por Proyecto
#
# PROPÓSITO:
#   Trackear avance de TODOS los proyectos automáticamente
#   Permitir cambiar entre proyectos sin perder contexto
#   Recuperar contexto automático cuando vuelves a un proyecto
#
# USO:
#   bash PROJECT_MEMORY_MANAGER.sh save <project_name> <context>
#   bash PROJECT_MEMORY_MANAGER.sh load <project_name>
#   bash PROJECT_MEMORY_MANAGER.sh track                    (muestra todos)
#   bash PROJECT_MEMORY_MANAGER.sh continue <project_name>  (carga y continúa)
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
PROYECTOS_DIR="/home/juan/Escritorio/osiris/proyectos"
CURRENT_PROJECT_FILE="$PROJECT_MEMORY_DIR/.current_project"
GLOBAL_TRACKER="$PROJECT_MEMORY_DIR/GLOBAL_TRACKER.json"

# Crear directorios si no existen
mkdir -p "$PROJECT_MEMORY_DIR"

# ============================================================================
# FUNCIÓN 1: Guardar contexto de sesión de un proyecto
# ============================================================================
save_session() {
    local project_name="$1"
    local session_data="$2"

    if [ -z "$project_name" ]; then
        echo -e "${RED}❌ Error: Nombre de proyecto requerido${NC}"
        return 1
    fi

    local project_memory="$PROJECT_MEMORY_DIR/${project_name}.memory.json"
    local timestamp=$(date +%s)
    local date_readable=$(date '+%Y-%m-%d %H:%M:%S')

    # Crear archivo si no existe
    if [ ! -f "$project_memory" ]; then
        cat > "$project_memory" <<EOF
{
    "project": "$project_name",
    "created": "$date_readable",
    "sessions": [],
    "last_session": null
}
EOF
    fi

    # Agregar nueva sesión (JSON array format)
    local session_json=$(cat <<EOF
{
    "date": "$date_readable",
    "context": "$session_data",
    "status": "active"
}
EOF
)

    # Actualizar archivo (formato array JSON correcto)
    # TODO: Implementar JSON array parsing en v1.2
    echo "$session_json" >> "$project_memory"

    # Actualizar tracker global
    update_global_tracker "$project_name" "session_saved" "$date_readable"

    echo -e "${GREEN}✅ Sesión guardada para $project_name${NC}"
    return 0
}

# ============================================================================
# FUNCIÓN 2: Cargar contexto de proyecto (última sesión)
# ============================================================================
load_session() {
    local project_name="$1"

    if [ -z "$project_name" ]; then
        echo -e "${RED}❌ Error: Nombre de proyecto requerido${NC}"
        return 1
    fi

    local project_memory="$PROJECT_MEMORY_DIR/${project_name}.memory.json"

    if [ ! -f "$project_memory" ]; then
        echo -e "${YELLOW}⚠️  No hay memoria registrada para $project_name${NC}"
        return 1
    fi

    # Mostrar última sesión (simple - busca "context" en el archivo)
    if grep -q "context" "$project_memory" 2>/dev/null; then
        echo -e "${GREEN}✅ Memoria de $project_name encontrada${NC}"
        echo ""
        echo -e "${CYAN}📝 Última sesión:${NC}"
        grep -A 1 '"date"' "$project_memory" | tail -2
        return 0
    else
        echo -e "${YELLOW}⚠️  No hay sesiones guardadas aún${NC}"
        return 1
    fi
}

# ============================================================================
# FUNCIÓN 3: Detectar todos los proyectos automáticamente
# ============================================================================
discover_projects() {
    echo -e "${CYAN}🔍 Descubriendo proyectos...${NC}"

    if [ ! -d "$PROYECTOS_DIR" ]; then
        echo -e "${RED}❌ Directorio de proyectos no encontrado: $PROYECTOS_DIR${NC}"
        return 1
    fi

    local projects=()
    for dir in "$PROYECTOS_DIR"/*; do
        if [ -d "$dir" ]; then
            local project_name=$(basename "$dir")
            projects+=("$project_name")

            # Crear memory file si no existe
            if [ ! -f "$PROJECT_MEMORY_DIR/${project_name}.memory.json" ]; then
                cat > "$PROJECT_MEMORY_DIR/${project_name}.memory.json" <<EOF
{
    "project": "$project_name",
    "created": "$(date '+%Y-%m-%d %H:%M:%S')",
    "sessions": [],
    "last_session": null
}
EOF
            fi
        fi
    done

    echo "${projects[@]}"
}

# ============================================================================
# FUNCIÓN 4: Tracker global - qué proyectos hay, estado, última sesión
# ============================================================================
update_global_tracker() {
    local project_name="$1"
    local action="$2"
    local timestamp="$3"

    if [ ! -f "$GLOBAL_TRACKER" ]; then
        cat > "$GLOBAL_TRACKER" <<EOF
{
    "total_projects": 0,
    "projects": {},
    "last_update": "$(date '+%Y-%m-%d %H:%M:%S')"
}
EOF
    fi

    # Actualizar (simple - solo agrega info)
    echo "Project: $project_name | Action: $action | Time: $timestamp" >> "$GLOBAL_TRACKER.log"
}

# ============================================================================
# FUNCIÓN 5: Mostrar estado de TODOS los proyectos
# ============================================================================
show_all_projects() {
    echo ""
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}📊 TRACKEO DE TODOS LOS PROYECTOS${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""

    local projects_count=0

    for memory_file in "$PROJECT_MEMORY_DIR"/*.memory.json; do
        if [ -f "$memory_file" ]; then
            local project_name=$(basename "$memory_file" .memory.json)
            local project_path="$PROYECTOS_DIR/$project_name"

            # Información del proyecto
            echo -e "${CYAN}📁 Proyecto: $project_name${NC}"

            # Última sesión
            if grep -q "date" "$memory_file" 2>/dev/null; then
                local last_date=$(grep '"date"' "$memory_file" 2>/dev/null | tail -1 | sed 's/.*"date": "//' | sed 's/".*//')
                echo "   📅 Última sesión: $last_date"
            fi

            # Número de sesiones (contar líneas con "context" en memory file)
            local session_count=$(grep -c '"context"' "$memory_file" 2>/dev/null || echo "0")
            echo "   📝 Sesiones registradas: $session_count"

            # Estado (si existe el directorio)
            if [ -d "$project_path" ]; then
                echo -e "   ${GREEN}✅ Directorio disponible${NC}"
            else
                echo -e "   ${YELLOW}⚠️  Directorio no encontrado${NC}"
            fi

            echo ""
            ((projects_count++))
        fi
    done

    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Total: $projects_count proyectos bajo seguimiento${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# ============================================================================
# FUNCIÓN 6: Continuar con un proyecto (cargar contexto automático)
# ============================================================================
continue_project() {
    local project_name="$1"

    if [ -z "$project_name" ]; then
        echo -e "${RED}❌ Error: Nombre de proyecto requerido${NC}"
        echo "Uso: bash PROJECT_MEMORY_MANAGER.sh continue <project_name>"
        echo ""
        echo "Proyectos disponibles:"
        discover_projects | tr ' ' '\n' | sed 's/^/  - /'
        return 1
    fi

    # Verificar que el proyecto existe
    if [ ! -d "$PROYECTOS_DIR/$project_name" ]; then
        echo -e "${RED}❌ Proyecto no encontrado: $project_name${NC}"
        return 1
    fi

    # Guardar como proyecto actual
    echo "$project_name" > "$CURRENT_PROJECT_FILE"

    # Mostrar bienvenida
    echo ""
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}🚀 CONTINUANDO CON PROYECTO: $project_name${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""

    # Cargar y mostrar última sesión
    local project_memory="$PROJECT_MEMORY_DIR/${project_name}.memory.json"
    if [ -f "$project_memory" ]; then
        echo -e "${CYAN}📖 Historial de sesiones:${NC}"
        if grep -q "date" "$project_memory" 2>/dev/null; then
            grep '"date"' "$project_memory" 2>/dev/null | tail -3 | sed 's/.*"date": "/  📅 /' | sed 's/".*//'
        else
            echo "  Aún no hay sesiones registradas"
        fi
    fi

    echo ""
    echo -e "${GREEN}✅ Proyecto cargado. Sin pérdida de contexto.${NC}"
    echo ""
    echo -e "Ruta: ${YELLOW}$PROYECTOS_DIR/$project_name${NC}"
    echo ""

    # Retornar el path para que BRAIN.sh lo use
    echo "$PROYECTOS_DIR/$project_name"
}

# ============================================================================
# FUNCIÓN 7: Mostrar proyecto actual
# ============================================================================
get_current_project() {
    if [ -f "$CURRENT_PROJECT_FILE" ]; then
        cat "$CURRENT_PROJECT_FILE"
    else
        echo ""
    fi
}

# ============================================================================
# FUNCIÓN 8: Listar proyectos dinámicamente
# ============================================================================
list_projects() {
    echo -e "${CYAN}📚 Proyectos disponibles:${NC}"
    echo ""
    discover_projects | tr ' ' '\n' | nl | sed 's/^/  /'
    echo ""
}

# ============================================================================
# MAIN - Procesar argumentos
# ============================================================================

COMMAND="${1:-}"
ARG1="${2:-}"
ARG2="${3:-}"

case "$COMMAND" in
    save)
        save_session "$ARG1" "$ARG2"
        ;;
    load)
        load_session "$ARG1"
        ;;
    track)
        show_all_projects
        ;;
    continue)
        continue_project "$ARG1"
        ;;
    current)
        get_current_project
        ;;
    discover)
        discover_projects
        ;;
    list)
        list_projects
        ;;
    *)
        echo -e "${BLUE}🧠 PROJECT MEMORY MANAGER v1.0${NC}"
        echo ""
        echo "Comandos disponibles:"
        echo "  bash PROJECT_MEMORY_MANAGER.sh save <name> <context>  - Guardar sesión"
        echo "  bash PROJECT_MEMORY_MANAGER.sh load <name>            - Cargar última sesión"
        echo "  bash PROJECT_MEMORY_MANAGER.sh track                  - Ver todos los proyectos"
        echo "  bash PROJECT_MEMORY_MANAGER.sh continue <name>        - Continuar proyecto (auto-contexto)"
        echo "  bash PROJECT_MEMORY_MANAGER.sh current                - Proyecto actual"
        echo "  bash PROJECT_MEMORY_MANAGER.sh discover               - Detectar proyectos"
        echo "  bash PROJECT_MEMORY_MANAGER.sh list                   - Listar proyectos"
        echo ""
        ;;
esac
