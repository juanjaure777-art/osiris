#!/bin/bash
set -euo pipefail

################################################################################
#                                                                              #
#           🔄 SISTEMA DE ACTUALIZACIÓN AUTOMÁTICA DE CONFIGURACIÓN          #
#                                                                              #
#  Actualiza CONFIG-MAESTRO.json, STATUS.json y sincroniza con el estado    #
#  real del sistema. Se ejecuta automáticamente cada sesión.                #
#                                                                              #
################################################################################

set -e

HUB_DIR="/home/juan/Escritorio/osiris"
CONFIG_MAESTRO="$HUB_DIR/CONFIG-MAESTRO.json"
STATUS_FILE="$HUB_DIR/STATUS.json"
HISTORIAL_LOG="$HUB_DIR/HISTORIAL.log"

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

################################################################################
#                          FUNCIONES DE ACTUALIZACIÓN                         #
################################################################################

# Función para logging
log_update() {
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local action="$1"
    echo "[$timestamp] [AUTO-UPDATE] $action" >> "$HISTORIAL_LOG"
}

# Actualizar temperatura en CONFIG
update_temperature_config() {
    echo -e "${YELLOW}🌡️  Actualizando temperatura...${NC}"

    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        temp=$(cat /sys/class/thermal/thermal_zone0/temp | awk '{printf("%.1f", $1/1000)}')

        if command -v jq &> /dev/null; then
            # Usar jq para actualizar JSON de forma segura
            jq --arg temp "${temp}°C" '.metricas.temperatura_actual = $temp' "$CONFIG_MAESTRO" > "${CONFIG_MAESTRO}.tmp"
            mv "${CONFIG_MAESTRO}.tmp" "$CONFIG_MAESTRO"

            echo -e "${GREEN}✅${NC} Temperatura actualizada: ${temp}°C"
            log_update "Temperature updated: ${temp}°C"
        fi
    fi
}

# Actualizar uso de memoria
update_memory_config() {
    echo -e "${YELLOW}💾 Actualizando memoria...${NC}"

    if command -v jq &> /dev/null; then
        mem_total=$(free -b | grep Mem | awk '{print $2}')
        mem_used=$(free -b | grep Mem | awk '{print $3}')
        mem_percent=$(echo "scale=2; ($mem_used / $mem_total) * 100" | bc 2>/dev/null || echo "N/A")

        if [ "$mem_percent" != "N/A" ]; then
            jq --arg mem "$mem_percent" '.metricas.memoria_usado_porcentaje = ($mem | tonumber)' "$CONFIG_MAESTRO" > "${CONFIG_MAESTRO}.tmp" 2>/dev/null || true
            mv "${CONFIG_MAESTRO}.tmp" "$CONFIG_MAESTRO"

            echo -e "${GREEN}✅${NC} Memoria actualizada: ${mem_percent}%"
            log_update "Memory updated: ${mem_percent}%"
        fi
    fi
}

# Actualizar estado de servicios
update_service_status() {
    echo -e "${YELLOW}⚙️  Actualizando estado de servicios...${NC}"

    if command -v jq &> /dev/null; then
        # Smart Autotune
        if systemctl is-active --quiet smart-autotune.service 2>/dev/null; then
            estado_autotune="RUNNING"
        else
            estado_autotune="STOPPED"
        fi

        # Network Optimize
        if systemctl is-active --quiet network-optimize.service 2>/dev/null; then
            estado_network="RUNNING"
        else
            estado_network="STOPPED"
        fi

        # Input Remapper
        if systemctl is-active --quiet input-remapper.service 2>/dev/null; then
            estado_input="RUNNING"
        else
            estado_input="STOPPED"
        fi

        # Actualizar JSON de forma segura
        jq --arg at "$estado_autotune" --arg net "$estado_network" --arg inp "$estado_input" \
           '.temperatura.estado = $at | .red.estado = $net | .teclado.estado = $inp' "$CONFIG_MAESTRO" > "${CONFIG_MAESTRO}.tmp"
        mv "${CONFIG_MAESTRO}.tmp" "$CONFIG_MAESTRO"

        echo -e "${GREEN}✅${NC} Estados de servicios actualizados"
        log_update "Service status updated"
    fi
}

# Actualizar tiempo de uptime
update_uptime() {
    echo -e "${YELLOW}⏱️  Actualizando uptime...${NC}"

    if command -v jq &> /dev/null; then
        uptime_seconds=$(cat /proc/uptime | awk '{print int($1)}')
        uptime_formatted=$(printf '%d days, %02d:%02d:%02d' \
            $((uptime_seconds / 86400)) \
            $((uptime_seconds % 86400 / 3600)) \
            $((uptime_seconds % 3600 / 60)) \
            $((uptime_seconds % 60)))

        jq --arg ut "$uptime_formatted" '.sistema.uptime = $ut' "$CONFIG_MAESTRO" > "${CONFIG_MAESTRO}.tmp"
        mv "${CONFIG_MAESTRO}.tmp" "$CONFIG_MAESTRO"

        echo -e "${GREEN}✅${NC} Uptime actualizado: $uptime_formatted"
        log_update "Uptime updated: $uptime_formatted"
    fi
}

# Actualizar información del kernel
update_kernel_info() {
    echo -e "${YELLOW}🐧 Actualizando información del kernel...${NC}"

    if command -v jq &> /dev/null; then
        kernel=$(uname -r)
        hostname=$(hostname)

        jq --arg k "$kernel" --arg h "$hostname" '.sistema.kernel = $k | .sistema.hostname = $h' "$CONFIG_MAESTRO" > "${CONFIG_MAESTRO}.tmp"
        mv "${CONFIG_MAESTRO}.tmp" "$CONFIG_MAESTRO"

        echo -e "${GREEN}✅${NC} Información del kernel actualizada"
        log_update "Kernel info updated"
    fi
}

# Actualizar último acceso
update_last_access() {
    echo -e "${YELLOW}🕐 Actualizando última actualización...${NC}"

    if command -v jq &> /dev/null; then
        last_update=$(date '+%Y-%m-%d %H:%M:%S')

        jq --arg lu "$last_update" '.ultima_actualizacion = $lu' "$CONFIG_MAESTRO" > "${CONFIG_MAESTRO}.tmp"
        mv "${CONFIG_MAESTRO}.tmp" "$CONFIG_MAESTRO"

        echo -e "${GREEN}✅${NC} Timestamp actualizado"
        log_update "Timestamp updated"
    fi
}

# Generar reporte de cambios
generate_change_report() {
    echo -e "${YELLOW}📊 Generando reporte de cambios...${NC}"

    # Si existe git, registrar cambios
    if [ -d "$HUB_DIR/.git" ]; then
        cd "$HUB_DIR"

        changed_files=$(git diff --name-only 2>/dev/null | wc -l)

        if [ "$changed_files" -gt 0 ]; then
            echo -e "${YELLOW}⚠️  Cambios detectados:${NC}"
            git diff --name-only 2>/dev/null | sed 's/^/  - /'

            # Auto-commit de cambios de configuración
            if git diff --quiet 2>/dev/null || true; then
                :
            else
                git add CONFIG-MAESTRO.json STATUS.json 2>/dev/null || true
                git commit -m "Auto-update: Configuration sync at $(date '+%Y-%m-%d %H:%M:%S')" 2>/dev/null || true
                log_update "Auto-commit: Configuration changes"
            fi
        fi
    fi

    echo -e "${GREEN}✅${NC} Reporte de cambios completado"
}

################################################################################
#                              CICLO COMPLETO DE ACTUALIZACIÓN               #
################################################################################

main() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║        🔄 ACTUALIZACIÓN AUTOMÁTICA DE CONFIGURACIÓN            ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""

    # Verificar que jq está instalado
    if ! command -v jq &> /dev/null; then
        echo -e "${YELLOW}⚠️  jq no instalado, instalando...${NC}"
        sudo apt-get update >/dev/null 2>&1
        sudo apt-get install -y jq >/dev/null 2>&1
        echo -e "${GREEN}✅ jq instalado${NC}"
    fi

    # Ejecutar todas las actualizaciones
    update_temperature_config
    echo ""

    update_memory_config
    echo ""

    update_service_status
    echo ""

    update_uptime
    echo ""

    update_kernel_info
    echo ""

    update_last_access
    echo ""

    generate_change_report
    echo ""

    echo "╔════════════════════════════════════════════════════════════════╗"
    echo -e "║${GREEN}                  ✅ ACTUALIZACIÓN COMPLETADA${NC}                    ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
}

# Ejecutar si se llama directamente
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main "$@"
fi
