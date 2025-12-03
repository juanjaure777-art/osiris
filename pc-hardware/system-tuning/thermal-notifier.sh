#!/bin/bash

# Mostrador de temperatura y fan en notificaciones
# Aparece cada 3 segundos en la esquina

while true; do
    # Temperatura
    TEMP=$(sensors 2>/dev/null | grep "Package id 0" | awk '{print $4}' | tr -d '+°C')
    if [ -z "$TEMP" ]; then
        TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null | awk '{printf "%.0f", $1/1000}')
    fi

    # Fan speed (Toshiba Z40)
    RPM=$(sensors 2>/dev/null | grep "^fan1:" | awk '{print $2}')
    if [ -n "$RPM" ]; then
        # Calcular porcentaje (0-6000 RPM - Toshiba Z40)
        FAN_PCT=$(echo "$RPM" | awk '{pct = ($1 * 100 / 6000); if (pct < 0) pct = 0; if (pct > 100) pct = 100; printf "%.0f", pct}')
    else
        FAN_PCT="--"
    fi

    # Determinar urgencia por temperatura
    TEMP_INT=$(echo "$TEMP" | awk '{printf "%.0f", $1}')

    if [ "$TEMP_INT" -ge 83 ]; then
        URGENCY="critical"
        TITLE="CRÍTICO"
    elif [ "$TEMP_INT" -ge 80 ]; then
        URGENCY="normal"
        TITLE="AGRESIVO"
    elif [ "$TEMP_INT" -ge 75 ]; then
        URGENCY="normal"
        TITLE="MODERADO"
    else
        URGENCY="low"
        TITLE="NORMAL"
    fi

    # Mostrar notificación
    notify-send -u "$URGENCY" -t 2500 "$TEMP°C | $FAN_PCT%" "$TITLE" 2>/dev/null

    sleep 3
done
