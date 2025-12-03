#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Project v1.1
set -euo pipefail

################################################################################
#                            OSIRIS BRAIN v1.0
#              Sistema Inteligente de Inicialización Centralizado
#
# PROPÓSITO:
#   Inicializar OSIRIS cargando automáticamente TODO el contexto necesario
#   para trabajar en proyectos de nivel profesional.
#
# CARACTERÍSTICAS:
#   • Carga BITACORA (historial de sesiones)
#   • Carga SESSION_CONTEXT (contexto actual)
#   • Carga STATUS (estado del sistema)
#   • Inicia orchestrator_manager.py como cerebro central
#   • Muestra contexto actual al usuario
#   • Indica próximos pasos
#
# USO:
#   bash /home/juan/Escritorio/osiris/../BRAIN.sh [opciones]
#
# Opciones:
#   main      Inicializar como instancia principal
#   dev       Inicializar como instancia de desarrollo
#   work_XX   Inicializar como instancia de trabajo
#   context   Solo mostrar contexto actual (no inicia orchestrator)
#   info      Mostrar información del sistema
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
NC='\033[0m'

# Directorios
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OSIRIS_DIR="$(cd "$CORE_DIR/.." && pwd)"

# Archivos de contexto
BITACORA="$CORE_DIR/metadata/BITACORA.md"
SESSION_CONTEXT="$CORE_DIR/metadata/SESSION_CONTEXT.md"
STATUS="$CORE_DIR/metadata/STATUS.md"
RULES="$OSIRIS_DIR/RULES"
ORCHESTRATOR_JSON="$CORE_DIR/config/ORCHESTRATOR.json"
ORCHESTRATOR_MANAGER="$SCRIPT_DIR/orchestrator_manager.py"

# Parámetro
COMMAND="${1:-main}"

# FIX: Validar archivos críticos antes de usar
if [ ! -d "$CORE_DIR/metadata" ]; then
    echo -e "${RED}❌ ERROR: Directorio metadata no encontrado${NC}" >&2
    exit 1
fi

if [ ! -f "$SCRIPT_DIR/INIT-ORCHESTRATOR.sh" ]; then
    echo -e "${YELLOW}⚠️  ADVERTENCIA: INIT-ORCHESTRATOR.sh no encontrado${NC}" >&2
fi

# Función: Mostrar banner
show_banner() {
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}🧠 OSIRIS BRAIN v1.0 - Sistema Inteligente Centralizado${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Función: Cargar y mostrar BITACORA
load_bitacora() {
    echo -e "${YELLOW}📖 CARGANDO BITACORA (Historial de Sesiones)${NC}"
    echo ""

    if [ -f "$BITACORA" ]; then
        # Mostrar últimas 10 líneas del BITACORA
        echo -e "${CYAN}Últimas entradas del historial:${NC}"
        tail -10 "$BITACORA" | sed 's/^/   /'
        echo ""
    else
        echo -e "${RED}❌ BITACORA no encontrado${NC}"
        echo ""
    fi
}

# Función: Cargar y mostrar SESSION_CONTEXT
load_session_context() {
    echo -e "${YELLOW}🎯 CARGANDO SESSION_CONTEXT (Contexto Actual)${NC}"
    echo ""

    if [ -f "$SESSION_CONTEXT" ]; then
        # Extraer información clave
        echo -e "${CYAN}Contexto actual:${NC}"

        # Proyecto actual
        PROJECT=$(grep -i "proyecto actual" "$SESSION_CONTEXT" | head -1 | sed 's/.*: //' || echo "N/A")
        echo "   📁 Proyecto: $PROJECT"

        # Cambios sin commitear
        CHANGES=$(grep -i "cambios sin" "$SESSION_CONTEXT" | head -1 | sed 's/.*: //' || echo "N/A")
        echo "   📝 Cambios: $CHANGES"

        # Próximos pasos
        NEXT=$(grep -i "próximos" "$SESSION_CONTEXT" | head -1 | sed 's/.*: //' || echo "N/A")
        echo "   ➡️  Próximo: $NEXT"

        echo ""
    else
        echo -e "${RED}❌ SESSION_CONTEXT no encontrado${NC}"
        echo ""
    fi
}

# Función: Cargar y mostrar STATUS
load_status() {
    echo -e "${YELLOW}📊 CARGANDO STATUS (Estado del Sistema)${NC}"
    echo ""

    if [ -f "$STATUS" ]; then
        # Mostrar primera sección del STATUS
        echo -e "${CYAN}Estado del sistema:${NC}"
        grep -E "^[^#]" "$STATUS" | head -15 | sed 's/^/   /' || echo "   (vacío)"
        echo ""
    else
        echo -e "${RED}❌ STATUS no encontrado${NC}"
        echo ""
    fi
}

# Función: Mostrar contexto completo
show_context() {
    echo ""
    load_bitacora
    load_session_context
    load_status
}

# Función: Mostrar información del sistema
show_info() {
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}📋 INFORMACIÓN DEL SISTEMA${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}🏠 Ubicación:${NC}"
    echo "   OSIRIS_DIR: $OSIRIS_DIR"
    echo "   SISTEMA_DIR: $SISTEMA_DIR"
    echo ""

    echo -e "${YELLOW}📚 Archivos de Contexto:${NC}"
    [ -f "$BITACORA" ] && echo "   ✅ BITACORA.md ($(wc -l < $BITACORA) líneas)" || echo "   ❌ BITACORA.md"
    [ -f "$SESSION_CONTEXT" ] && echo "   ✅ SESSION_CONTEXT.md ($(wc -l < $SESSION_CONTEXT) líneas)" || echo "   ❌ SESSION_CONTEXT.md"
    [ -f "$STATUS" ] && echo "   ✅ STATUS.md ($(wc -l < $STATUS) líneas)" || echo "   ❌ STATUS.md"
    echo ""

    echo -e "${YELLOW}⚙️  Componentes:${NC}"
    [ -f "$RULES" ] && echo "   ✅ RULES (Firmware)" || echo "   ❌ RULES"
    [ -f "$ORCHESTRATOR_JSON" ] && echo "   ✅ ORCHESTRATOR.json" || echo "   ❌ ORCHESTRATOR.json"
    [ -f "$ORCHESTRATOR_MANAGER" ] && echo "   ✅ orchestrator_manager.py" || echo "   ❌ orchestrator_manager.py"
    echo ""
}

# Función: Iniciar orchestrator
start_orchestrator() {
    echo -e "${YELLOW}🚀 Iniciando Orchestrator en modo: $COMMAND${NC}"
    echo ""

    # Ejecutar INIT-ORCHESTRATOR.sh
    if [ -f "$SCRIPT_DIR/INIT-ORCHESTRATOR.sh" ]; then
        bash "$SCRIPT_DIR/INIT-ORCHESTRATOR.sh" "$COMMAND"
    else
        echo -e "${RED}❌ INIT-ORCHESTRATOR.sh no encontrado${NC}"
        exit 1
    fi
}

# MAIN LOGIC
show_banner

case "$COMMAND" in
    main|dev|work_*)
        # Modo: Iniciar con orchestrator
        echo -e "${GREEN}✅ Modo: Inicialización Completa con Orchestrator${NC}"
        echo ""

        # Cargar contexto
        show_context

        echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
        echo -e "${GREEN}🧠 BRAIN LISTO - Iniciando Orchestrator${NC}"
        echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
        echo ""

        # Iniciar orchestrator
        start_orchestrator
        ;;

    context)
        # Modo: Solo mostrar contexto
        echo -e "${GREEN}✅ Modo: Mostrar Contexto${NC}"
        echo ""

        show_context

        echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
        echo -e "${GREEN}✅ Contexto Cargado${NC}"
        echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
        echo ""
        ;;

    info)
        # Modo: Mostrar información del sistema
        show_info
        ;;

    help|--help|-h)
        # Modo: Ayuda
        echo -e "${YELLOW}USO:${NC}"
        echo "   bash $SCRIPT_DIR/BRAIN.sh [comando]"
        echo ""
        echo -e "${YELLOW}COMANDOS:${NC}"
        echo "   main          Iniciar como instancia principal (default)"
        echo "   dev           Iniciar como instancia de desarrollo"
        echo "   work_XX       Iniciar como instancia de trabajo"
        echo "   context       Solo cargar y mostrar contexto"
        echo "   info          Mostrar información del sistema"
        echo "   help          Mostrar esta ayuda"
        echo ""
        ;;

    *)
        echo -e "${RED}❌ Comando desconocido: $COMMAND${NC}"
        echo ""
        echo "Usa 'bash $SCRIPT_DIR/BRAIN.sh help' para ver las opciones disponibles"
        exit 1
        ;;
esac
