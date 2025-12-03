#!/bin/bash
set -euo pipefail

################################################################################
#                                                                              #
#              📊 SINCRONIZADOR DE LOGS CENTRALIZADO                         #
#                                                                              #
#  Centraliza todos los logs del sistema en /home/juan/Escritorio/osiris/DATOS/LOGS  #
#  y mantiene un historial unificado.                                        #
#                                                                              #
################################################################################

set -e

HUB_DIR="/home/juan/Escritorio/osiris"
LOGS_DIR="$HUB_DIR/DATOS/LOGS"
CENTRAL_LOG="$LOGS_DIR/system.log"
HISTORIAL_LOG="$HUB_DIR/HISTORIAL.log"

# Crear directorio de logs si no existe
mkdir -p "$LOGS_DIR"

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

################################################################################
#                          FUNCIONES DE SINCRONIZACIÓN                        #
################################################################################

# Función para agregar entrada al log central
log_event() {
    local category="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo "[$timestamp] [$category] $message" >> "$CENTRAL_LOG"
    echo "[$timestamp] [$category] $message" >> "$HISTORIAL_LOG"
}

# Sincronizar logs de servicios
sync_service_logs() {
    echo -e "${YELLOW}🔄 Sincronizando logs de servicios...${NC}"

    # Smart Autotune
    if systemctl is-active --quiet smart-autotune.service 2>/dev/null; then
        journalctl -u smart-autotune.service -n 10 --no-pager 2>/dev/null | while read line; do
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] [SERVICE] $line" >> "$CENTRAL_LOG"
        done
        log_event "SYNC" "Smart Autotune logs synced"
    fi

    # Network Optimize
    if systemctl is-active --quiet network-optimize.service 2>/dev/null; then
        journalctl -u network-optimize.service -n 5 --no-pager 2>/dev/null | while read line; do
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] [SERVICE] $line" >> "$CENTRAL_LOG"
        done
        log_event "SYNC" "Network Optimize logs synced"
    fi

    echo -e "${GREEN}✅ Logs de servicios sincronizados${NC}"
}

# Sincronizar logs de sistema
sync_system_logs() {
    echo -e "${YELLOW}🔄 Sincronizando logs del sistema...${NC}"

    # Temperatura
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        temp=$(cat /sys/class/thermal/thermal_zone0/temp | awk '{printf("%.1f", $1/1000)}')
        log_event "TEMPERATURE" "Current: ${temp}°C"
    fi

    # Memoria
    mem_used=$(free | grep "Mem:" | awk '{printf("%.1f", $3/$2*100)}')
    log_event "MEMORY" "Usage: ${mem_used}%"

    # CPU Load
    load=$(cat /proc/loadavg | awk '{print $1}')
    log_event "CPU" "Load: $load"

    echo -e "${GREEN}✅ Logs del sistema sincronizados${NC}"
}

# Rotar logs antiguos
rotate_logs() {
    echo -e "${YELLOW}🔄 Rotando logs antiguos...${NC}"

    # Crear backup del log central si es muy grande (>10MB)
    if [ -f "$CENTRAL_LOG" ] && [ $(stat -f%z "$CENTRAL_LOG" 2>/dev/null || stat -c%s "$CENTRAL_LOG") -gt 10485760 ]; then
        local backup_date=$(date '+%Y%m%d_%H%M%S')
        cp "$CENTRAL_LOG" "$LOGS_DIR/system.log.backup-$backup_date"
        > "$CENTRAL_LOG"  # Truncate
        log_event "MAINTENANCE" "Log rotated and backed up"
    fi

    echo -e "${GREEN}✅ Logs rotados${NC}"
}

# Generar reporte de logs
generate_log_report() {
    echo -e "${YELLOW}📊 Generando reporte de logs...${NC}"

    local report_file="$LOGS_DIR/reporte-$(date +%Y%m%d_%H%M%S).txt"

    {
        echo "╔════════════════════════════════════════════════════════════════╗"
        echo "║                    REPORTE DE LOGS                             ║"
        echo "╚════════════════════════════════════════════════════════════════╝"
        echo ""
        echo "Fecha: $(date)"
        echo "Periodo: Últimas 24 horas"
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "RESUMEN DE EVENTOS:"
        wc -l "$CENTRAL_LOG" | awk '{print "Total de eventos: " $1}'
        echo ""
        echo "Eventos por categoría:"
        grep -oP '\[\K[^]]+' "$CENTRAL_LOG" | sort | uniq -c | sort -rn
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "ÚLTIMAS 50 LÍNEAS:"
        tail -50 "$CENTRAL_LOG"

    } > "$report_file"

    echo -e "${GREEN}✅ Reporte guardado: $report_file${NC}"
    log_event "MAINTENANCE" "Log report generated: $report_file"
}

# Limpiar logs antiguos
cleanup_old_logs() {
    echo -e "${YELLOW}🧹 Limpiando logs antiguos (>30 días)...${NC}"

    find "$LOGS_DIR" -name "*.log" -type f -mtime +30 -delete
    find "$LOGS_DIR" -name "*.txt" -type f -mtime +30 -delete

    echo -e "${GREEN}✅ Limpieza completada${NC}"
    log_event "MAINTENANCE" "Old logs cleaned (>30 days)"
}

################################################################################
#                              EJECUCIÓN PRINCIPAL                            #
################################################################################

main() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║              📊 SINCRONIZADOR DE LOGS CENTRALIZADO             ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""

    sync_service_logs
    echo ""

    sync_system_logs
    echo ""

    rotate_logs
    echo ""

    generate_log_report
    echo ""

    cleanup_old_logs
    echo ""

    log_event "SYNC" "Complete sync cycle finished"

    echo -e "${GREEN}✅ Sincronización completada${NC}"
    echo ""
}

main "$@"
