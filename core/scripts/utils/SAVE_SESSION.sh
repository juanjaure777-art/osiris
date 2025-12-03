#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Session Save
# Script simplificado para que Claude guarde la sesión
# Uso: bash SAVE_SESSION.sh

set -euo pipefail

OSIRIS_DIR="/home/juan/Escritorio/osiris"
METADATA_DIR="$OSIRIS_DIR/core/metadata"

echo "🔒 Guardando sesión..."
echo ""

# 1. Git add + commit
cd "$OSIRIS_DIR"
git add -A 2>/dev/null || true

if ! git diff --cached --quiet 2>/dev/null; then
    TIMESTAMP=$(date -Iseconds)
    git commit -m "Session saved: $TIMESTAMP" 2>/dev/null || true
    echo "✅ Git commit realizado"
else
    echo "ℹ️  Sin cambios para guardar"
fi

# 2. Actualizar BITACORA
cat >> "$METADATA_DIR/BITACORA.md" << EOF

---
## $(date -Iseconds) - SESIÓN GUARDADA

Sesión guardada automáticamente por Claude.

EOF

echo "✅ BITACORA actualizado"

# 3. Git log último commit
echo ""
echo "📝 Último commit:"
git log --oneline -1

echo ""
echo "════════════════════════════════════════════"
echo "✅ SESIÓN GUARDADA"
echo "════════════════════════════════════════════"
echo ""
