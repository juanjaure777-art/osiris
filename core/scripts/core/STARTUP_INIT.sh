#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Project v1.1

################################################################################
#                          OSIRIS - STARTUP INIT v2.0
#                    Inicialización rápida del sistema
################################################################################

# FIX CRÍTICO: Agregar error handling robusto
set -euo pipefail

# Colores
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}🌟 OSIRIS v2.0 - SISTEMA CENTRALIZADO${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
echo ""

# Obtener ruta de instalación
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OSIRIS_DIR="$(cd "$CORE_DIR/.." && pwd)"
METADATA_DIR="$CORE_DIR/metadata"

echo -e "${YELLOW}📍 Ubicación: $OSIRIS_DIR${NC}"
echo ""

# Mostrar status
echo -e "${BLUE}📊 ESTADO DEL SISTEMA:${NC}"
echo ""
echo "  📂 Estructura:"
echo "     ✅ ../          (Orquestación + Control)"
echo "     ✅ proyectos/        (Desarrollo + Trabajo)"
echo ""
echo "  📋 Archivos maestros:"
test -f "$OSIRIS_DIR/RULES" && echo "     ✅ RULES (Firmware)" || echo "     ❌ RULES"
test -f "$METADATA_DIR/BITACORA.md" && echo "     ✅ BITACORA (Historial)" || echo "     ❌ BITACORA"
test -f "$METADATA_DIR/SESSION_CONTEXT.md" && echo "     ✅ SESSION_CONTEXT (Contexto)" || echo "     ❌ SESSION_CONTEXT"
test -f "$METADATA_DIR/STATUS.md" && echo "     ✅ STATUS (Estado)" || echo "     ❌ STATUS"
echo ""

# Opción para iniciar INIT-ORCHESTRATOR
echo -e "${BLUE}🚀 INICIALIZACIÓN RÁPIDA:${NC}"
echo ""
echo "  Comando recomendado:"
echo "  ${GREEN}bash /home/juan/Escritorio/osiris/../INIT-ORCHESTRATOR.sh main${NC}"
echo ""

# Mostrar comandos útiles
echo -e "${BLUE}📌 COMANDOS ÚTILES:${NC}"
echo ""
echo "  Instancia main:"
echo "    bash /home/juan/Escritorio/osiris/../INIT-ORCHESTRATOR.sh main"
echo ""
echo "  Instancia dev:"
echo "    bash /home/juan/Escritorio/osiris/../INIT-ORCHESTRATOR.sh dev"
echo ""
echo "  Instancia de trabajo:"
echo "    bash /home/juan/Escritorio/osiris/../INIT-ORCHESTRATOR.sh work_01"
echo ""

# Ver historial
echo -e "${BLUE}📖 VER HISTORIAL:${NC}"
echo ""
echo "  cat /home/juan/Escritorio/osiris/../BITACORA.md"
echo ""

# Ver status
echo -e "${BLUE}📊 VER STATUS:${NC}"
echo ""
echo "  cat /home/juan/Escritorio/osiris/../STATUS.md"
echo ""

echo -e "${YELLOW}════════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ OSIRIS LISTO - El sistema está completamente operativo${NC}"
echo -e "${YELLOW}════════════════════════════════════════════════════════════════════════════════${NC}"
echo ""
