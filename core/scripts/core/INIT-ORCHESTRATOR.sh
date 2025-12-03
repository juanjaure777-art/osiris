#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Project v1.1
set -euo pipefail

################################################################################
#                    INIT-ORCHESTRATOR.sh - PUNTO DE ENTRADA ÚNICO             #
#                                                                              #
# Uso:     bash INIT-ORCHESTRATOR.sh [instance_type]                          #
# Tipos:   main (default), dev, testing, api                                  #
#                                                                              #
# Ejemplo: bash INIT-ORCHESTRATOR.sh main                                     #
#          bash INIT-ORCHESTRATOR.sh dev                                      #
#                                                                              #
# Este es el ÚNICO comando necesario para inicializar el sistema completo     #
################################################################################

set -e  # Exit on error

# ════════════════════════════════════════════════════════════════════════════
# 1. CONFIGURACIÓN INICIAL
# ════════════════════════════════════════════════════════════════════════════

# Detectar ubicación del script (portabilidad)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OSIRIS_DIR="$(cd "$CORE_DIR/.." && pwd)"
ORCHESTRATOR_FILE="$CORE_DIR/config/ORCHESTRATOR.json"
ORCHESTRATOR_MANAGER="$SCRIPT_DIR/orchestrator_manager.py"
CODE_BACKEND="$OSIRIS_DIR/proyectos/CODE/backend"

# Parámetros
INSTANCE_TYPE="${1:-main}"
INSTANCE_ID="${INSTANCE_TYPE}_$(date +%s | tail -c 3)"  # ej: main_541, dev_123

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ════════════════════════════════════════════════════════════════════════════
# 2. VALIDACIÓN
# ════════════════════════════════════════════════════════════════════════════

echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}  🚀 INIT-ORCHESTRATOR - Sistema de Coordinación Centralizado${NC}"
echo -e "${BLUE}════════════════════════════════════════════════════════════════════════════════${NC}"
echo ""

# Verificar que existan archivos necesarios
if [ ! -f "$ORCHESTRATOR_FILE" ]; then
    echo -e "${RED}❌ ERROR: ORCHESTRATOR.json no encontrado en $SCRIPT_DIR${NC}"
    exit 1
fi

if [ ! -f "$ORCHESTRATOR_MANAGER" ]; then
    echo -e "${RED}❌ ERROR: orchestrator_manager.py no encontrado en $SCRIPT_DIR${NC}"
    exit 1
fi

echo -e "${YELLOW}📍 Ubicación base: $SCRIPT_DIR${NC}"
echo -e "${YELLOW}📌 Tipo de instancia: $INSTANCE_TYPE${NC}"
echo -e "${YELLOW}📌 ID de instancia: $INSTANCE_ID${NC}"
echo ""

# ════════════════════════════════════════════════════════════════════════════
# 3. AUTO-DESCUBRIMIENTO DE INSTANCIAS
# ════════════════════════════════════════════════════════════════════════════

echo -e "${BLUE}[1/5] Detectando instancias activas...${NC}"
echo ""

# Leer ORCHESTRATOR.json y contar instancias
ACTIVE_INSTANCES=$(python3 -c "
import json
try:
    with open('$ORCHESTRATOR_FILE', 'r') as f:
        data = json.load(f)
        count = len(data.get('active_instances', []))
        print(count)
except:
    print(0)
" 2>/dev/null || echo "0")

echo -e "${YELLOW}   Instancias activas encontradas: $ACTIVE_INSTANCES${NC}"

if [ "$ACTIVE_INSTANCES" -gt 0 ]; then
    echo -e "${GREEN}   ✅ Modo MULTI-VENTANA habilitado automáticamente${NC}"
    MULTIWINDOW=true
else
    echo -e "${YELLOW}   ℹ️  Primera instancia - Modo STANDALONE${NC}"
    MULTIWINDOW=false
fi

echo ""

# ════════════════════════════════════════════════════════════════════════════
# 4. REGISTRACIÓN EN ORCHESTRATOR
# ════════════════════════════════════════════════════════════════════════════

echo -e "${BLUE}[2/5] Registrando instancia en orchestrator...${NC}"
echo ""

python3 "$ORCHESTRATOR_MANAGER" register "$INSTANCE_ID" "$INSTANCE_TYPE" 2>&1 | tail -5

echo ""
echo -e "${GREEN}   ✅ Instancia registrada${NC}"
echo ""

# ════════════════════════════════════════════════════════════════════════════
# 5. INICIAR BRIDGE (solo si es la primera instancia)
# ════════════════════════════════════════════════════════════════════════════

if [ "$MULTIWINDOW" = false ]; then
    echo -e "${BLUE}[3/5] Iniciando Backend Bridge...${NC}"
    echo ""

    if [ -d "$CODE_BACKEND" ]; then
        cd "$CODE_BACKEND"

        # Kill any old processes
        pkill -f "claude_code_bridge" 2>/dev/null || true
        sleep 1

        # Start new Bridge
        python3 -u claude_code_bridge_v54_final.py --port 14441 > /tmp/bridge_orchestrator.log 2>&1 &
        BRIDGE_PID=$!

        echo -e "${YELLOW}   Backend Bridge iniciado (PID: $BRIDGE_PID)${NC}"
        sleep 2

        # Verificar que esté corriendo
        if grep -q "escuchando\|listening" /tmp/bridge_orchestrator.log 2>/dev/null; then
            echo -e "${GREEN}   ✅ Bridge listo en puerto 14441${NC}"
        else
            echo -e "${YELLOW}   ⏳ Bridge iniciando... (verificar /tmp/bridge_orchestrator.log)${NC}"
        fi
    else
        echo -e "${YELLOW}   ℹ️  Backend no encontrado en $CODE_BACKEND${NC}"
    fi

    echo ""
else
    echo -e "${BLUE}[3/5] Bridge ya está activo (instancia previa)${NC}"
    echo ""
fi

# ════════════════════════════════════════════════════════════════════════════
# 6. HABILITAR MULTI-VENTANA
# ════════════════════════════════════════════════════════════════════════════

echo -e "${BLUE}[4/5] Configurando modo multi-ventana...${NC}"
echo ""

if [ "$MULTIWINDOW" = true ]; then
    echo -e "${GREEN}   ✅ Instancia enlazada con otras${NC}"
    echo -e "${YELLOW}   Las instancias comparten contexto automáticamente${NC}"
else
    echo -e "${YELLOW}   ℹ️  Única instancia activa${NC}"
fi

echo ""

# ════════════════════════════════════════════════════════════════════════════
# 7. MOSTRAR STATUS DEL SISTEMA
# ════════════════════════════════════════════════════════════════════════════

echo -e "${BLUE}[5/5] Estado del sistema${NC}"
echo ""

python3 "$ORCHESTRATOR_MANAGER" system-status 2>&1 | head -20

echo ""

# ════════════════════════════════════════════════════════════════════════════
# 8. INSTRUCCIONES FINALES
# ════════════════════════════════════════════════════════════════════════════

echo -e "${GREEN}════════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ SISTEMA INICIALIZADO${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════════════════════════════${NC}"
echo ""

echo -e "${BLUE}📍 Información de la Instancia:${NC}"
echo -e "   • ID: ${GREEN}$INSTANCE_ID${NC}"
echo -e "   • Tipo: ${GREEN}$INSTANCE_TYPE${NC}"
echo -e "   • Multi-Ventana: ${GREEN}$([ "$MULTIWINDOW" = true ] && echo "SÍ" || echo "NO")${NC}"
echo ""

if [ "$MULTIWINDOW" = false ]; then
    echo -e "${BLUE}🌉 Backend Bridge:${NC}"
    echo -e "   • Puerto: ${GREEN}14441${NC}"
    echo -e "   • Protocolo: ${GREEN}WSS (WebSocket Secure)${NC}"
    echo -e "   • Encriptación: ${GREEN}ChaCha20-Poly1305${NC}"
    echo ""
fi

echo -e "${BLUE}📱 Conexión desde App Móvil:${NC}"
echo -e "   • IP local: ${GREEN}$(hostname -I | awk '{print $1}')${NC}"
echo -e "   • Puerto: ${GREEN}14441${NC}"
echo -e "   • URL: ${GREEN}wss://$(hostname -I | awk '{print $1}'):14441${NC}"
echo ""

echo -e "${BLUE}🔧 Comandos Útiles:${NC}"
echo -e "   • Ver instancias: ${GREEN}python3 orchestrator_manager.py list-instances${NC}"
echo -e "   • Ver tareas: ${GREEN}python3 orchestrator_manager.py list-tasks${NC}"
echo -e "   • Detectar conflictos: ${GREEN}python3 orchestrator_manager.py detect-conflicts${NC}"
echo -e "   • Status: ${GREEN}python3 orchestrator_manager.py system-status${NC}"
echo ""

echo -e "${BLUE}🔌 Para cerrar esta instancia:${NC}"
echo -e "   • Ejecutar: ${GREEN}python3 orchestrator_manager.py unregister $INSTANCE_ID${NC}"
echo -e "   • O presionar: ${GREEN}Ctrl+C${NC}"
echo ""

echo -e "${YELLOW}================================================${NC}"
echo -e "${YELLOW}  Sistema listo para trabajar 🎉${NC}"
echo -e "${YELLOW}  App móvil puede conectarse en cualquier momento${NC}"
echo -e "${YELLOW}================================================${NC}"
echo ""

# ════════════════════════════════════════════════════════════════════════════
# 9. MANTENER VIVA LA INSTANCIA (Heartbeat)
# ════════════════════════════════════════════════════════════════════════════

echo -e "${BLUE}🔄 Iniciando heartbeat cada 10 segundos...${NC}"
echo ""

# Trap para limpiar al salir
cleanup() {
    echo ""
    echo -e "${YELLOW}🛑 Deteniendo instancia $INSTANCE_ID...${NC}"
    python3 "$ORCHESTRATOR_MANAGER" unregister "$INSTANCE_ID" 2>/dev/null || true
    echo -e "${GREEN}✅ Instancia desregistrada${NC}"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Heartbeat loop
while true; do
    # Actualizar status
    python3 "$ORCHESTRATOR_MANAGER" status "$INSTANCE_ID" idle 2>/dev/null || true

    # Detectar conflictos periódicamente
    if [ $((RANDOM % 6)) -eq 0 ]; then
        python3 "$ORCHESTRATOR_MANAGER" detect-conflicts 2>/dev/null | grep -q "conflict" && \
            echo -e "${YELLOW}⚠️  Conflictos detectados - revisa con: python3 orchestrator_manager.py detect-conflicts${NC}"
    fi

    sleep 10
done
