#!/bin/bash
# Auto-inicialización de OSIRIS para Claude Code
# Este script se ejecuta automáticamente cuando inicia Claude Code

OSIRIS_DIR="/home/juan/Escritorio/osiris"

# Verificar si OSIRIS ya está iniciado
if pgrep -f "OSIRIS_DAEMON\|OSIRIS_REST_API" > /dev/null 2>&1; then
    echo "✅ OSIRIS ya está corriendo"
    exit 0
fi

# Iniciar OSIRIS completo
echo "🚀 Iniciando OSIRIS automáticamente..."
bash "$OSIRIS_DIR/core/scripts/core/INIT_OSIRIS_FULL.sh" > /tmp/osiris_auto_init.log 2>&1

echo "✅ OSIRIS iniciado"
