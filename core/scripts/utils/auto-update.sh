#!/bin/bash
set -euo pipefail

################################################################################
#                  🔄 AUTO-UPDATE - ACTUALIZACIÓN CADA 5 MIN                  #
#             Actualiza registro, estado y documenta cambios                  #
################################################################################

REGISTRO="/home/juan/Escritorio/osiris/DOCUMENTACION/REGISTRO-SESIONES.md"
STATUS="/home/juan/Escritorio/osiris/STATUS.json"
HISTORIAL="/home/juan/Escritorio/osiris/HISTORIAL.log"
MANIFEST="/home/juan/Escritorio/osiris/MANIFEST.json"
LOCK_FILE="/tmp/claude-autoupdate.lock"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Evitar ejecuciones simultáneas
if [ -f "$LOCK_FILE" ] && [ $(( $(date +%s) - $(stat -f%m "$LOCK_FILE" 2>/dev/null || stat -c%Y "$LOCK_FILE") )) -lt 60 ]; then
    exit 0
fi
touch "$LOCK_FILE"

# Función para obtener métricas del sistema
get_metrics() {
    # Temperatura
    local temp=$(sensors 2>/dev/null | grep "Package id 0" | awk '{print $4}' | tr -d '+°C' || echo "N/A")
    
    # Latencia
    local latency=$(ping -c 1 8.8.8.8 2>&1 | grep "time=" | awk -F'=' '{print $NF}' || echo "N/A")
    
    # CPU
    local cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | tr -d 'us,' || echo "N/A")
    
    # RAM
    local mem=$(free | grep Mem | awk '{printf("%.1f", $3/$2 * 100)}' || echo "N/A")
    
    echo "$temp|$latency|$cpu|$mem"
}

# Actualizar STATUS.json
update_status() {
    local metrics=$(get_metrics)
    local temp=$(echo "$metrics" | cut -d'|' -f1)
    local latency=$(echo "$metrics" | cut -d'|' -f2)
    local cpu=$(echo "$metrics" | cut -d'|' -f3)
    local mem=$(echo "$metrics" | cut -d'|' -f4)
    
    # Crear JSON actualizado
    cat > "$STATUS" <<STATUSEOF
{
  "sistema": {
    "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%S%z)",
    "hostname": "Star",
    "uptime": "activo",
    "sesion_activa": true
  },
  "metricas": {
    "temperatura": "$temp°C",
    "latencia": "$latency",
    "cpu_uso": "$cpu%",
    "memoria_uso": "$mem%"
  },
  "servicios": {
    "smart-autotune": "$(systemctl is-active smart-autotune.service 2>/dev/null | tr -d '\n' || echo 'unknown')",
    "network-optimize": "$(systemctl is-active network-optimize.service 2>/dev/null | tr -d '\n' || echo 'unknown')",
    "input-remapper": "$(systemctl is-active input-remapper.service 2>/dev/null | tr -d '\n' || echo 'unknown')"
  },
  "registro": {
    "ultima_actualizacion": "$(date -u +%Y-%m-%dT%H:%M:%S%z)",
    "estado": "actualizado_automaticamente"
  }
}
STATUSEOF
}

# Agregar línea al historial
add_to_historial() {
    local metrics=$(get_metrics)
    local temp=$(echo "$metrics" | cut -d'|' -f1)
    local latency=$(echo "$metrics" | cut -d'|' -f2)
    local cpu=$(echo "$metrics" | cut -d'|' -f3)
    local mem=$(echo "$metrics" | cut -d'|' -f4)
    
    echo "[$TIMESTAMP] Auto-update | Temp: $temp | Latency: $latency | CPU: $cpu% | Memory: $mem%" >> "$HISTORIAL"
}

# Verificar integridad
verify_integrity() {
    # Verificar que los archivos existen
    [ -f "$REGISTRO" ] || echo "[ALERTA] Registro no encontrado"
    [ -f "$STATUS" ] || echo "[ALERTA] Status no encontrado"
    [ -f "$HISTORIAL" ] || echo "[ALERTA] Historial no encontrado"
}

# Ejecutar actualizaciones
update_status
add_to_historial
verify_integrity

# Limpiar lock
rm -f "$LOCK_FILE"

exit 0
