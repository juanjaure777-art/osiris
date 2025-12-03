#!/bin/bash

################################################################################
# BITACORA_SAVER.sh - Guarda historial cada 5 minutos
# Proposito: Mantener historial persistente sin backups automáticos
# Uso: Ejecutar con cron cada 5 minutos
################################################################################

# FIX CRÍTICO: Agregar error handling robusto
set -euo pipefail

OSIRIS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BITACORA_FILE="$OSIRIS_ROOT/metadata/BITACORA.md"
GIT_DIR="$OSIRIS_ROOT/.git"

# Crear BITACORA si no existe
if [ ! -f "$BITACORA_FILE" ]; then
    mkdir -p "$(dirname "$BITACORA_FILE")"
    cat > "$BITACORA_FILE" << 'EOF'
# BITACORA - Historial de Eventos OSIRIS

Formato: `[YYYY-MM-DD HH:MM:SS] [TIPO] - Descripción`

## Tipos de eventos:
- INICIO: Inicio de sesión/proceso
- CAMBIO: Modificación de código o configuración
- MEMORIA: Actualización de contexto/memoria
- ERROR: Errores o problemas
- INFO: Información general
- LOGRO: Tareas completadas

---

EOF
fi

# Agregar marca de tiempo si hay cambios
if [ -d "$GIT_DIR" ]; then
    CHANGES=$(git -C "$OSIRIS_ROOT" status --short 2>/dev/null)
    if [ -n "$CHANGES" ]; then
        TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
        echo "" >> "$BITACORA_FILE"
        echo "[\`$TIMESTAMP\`] \`MEMORIA\` - Cambios detectados y almacenados en Git" >> "$BITACORA_FILE"

        # Hacer commit automático si hay cambios
        git -C "$OSIRIS_ROOT" add . 2>/dev/null
        git -C "$OSIRIS_ROOT" commit -m "Auto: BITACORA update - $TIMESTAMP" --quiet 2>/dev/null
    fi
fi

echo "✅ BITACORA actualizado: $(date '+%H:%M:%S')"
