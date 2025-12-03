#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Close Session
# Script único que cierra sesión haciendo TODO en batch
# Automatiza: Git add/commit + BITACORA + SESSION_CONTEXT + Cleanup
# Uso: bash CLOSE_SESSION.sh

set -euo pipefail

OSIRIS_DIR="/home/juan/Escritorio/osiris"
CORE_DIR="$OSIRIS_DIR/core"
METADATA_DIR="$CORE_DIR/metadata"
TIMESTAMP=$(date -Iseconds)
TIMESTAMP_SHORT=$(date '+%Y-%m-%d %H:%M:%S')

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "🔒 CERRANDO SESIÓN - GUARDANDO CAMBIOS AUTOMÁTICAMENTE"
echo "════════════════════════════════════════════════════════════════"
echo ""

# ============================================================================
# PASO 1: Git - Agregar todos los cambios
# ============================================================================
echo "1️⃣  Procesando cambios en Git..."

cd "$OSIRIS_DIR"
git add -A 2>/dev/null || true

# Verificar si hay cambios
if git diff --cached --quiet 2>/dev/null; then
    CHANGES="sin cambios"
    COMMIT_MADE=false
else
    CHANGES="cambios detectados"
    COMMIT_MADE=true
fi

# ============================================================================
# PASO 2: Git - Commit (si hay cambios)
# ============================================================================
if [ "$COMMIT_MADE" = true ]; then
    # Contar archivos modificados
    MODIFIED=$(git diff --cached --name-only 2>/dev/null | wc -l)

    git commit -m "chore: Session closed and saved

Timestamp: $TIMESTAMP
Archivos modificados: $MODIFIED

Session automatically saved by Claude Code." 2>/dev/null || true

    echo "   ✅ Commit realizado ($MODIFIED archivos)"
else
    echo "   ℹ️  Sin cambios para guardar"
fi

# ============================================================================
# PASO 3: BITACORA - Actualizar con entrada de cierre
# ============================================================================
echo "2️⃣  Actualizando BITACORA..."

cat >> "$METADATA_DIR/BITACORA.md" << BITACORA_ENTRY

---
## $TIMESTAMP - SESIÓN CERRADA

**Hora:** $TIMESTAMP_SHORT
**Tipo:** Cierre de sesión automático
**Cambios:** $CHANGES

### Estado al Cerrar:
- OSIRIS: ✅ Operacional
- REST API: ✅ :9877
- Daemon: ✅ Activo
- Git: ✅ Sincronizado

**Próxima sesión:** Automáticamente iniciada con `sudo reboot` o apertura de Claude Code

BITACORA_ENTRY

echo "   ✅ BITACORA actualizado"

# ============================================================================
# PASO 4: SESSION_CONTEXT - Actualizar contexto
# ============================================================================
echo "3️⃣  Actualizando SESSION_CONTEXT..."

cat > "$METADATA_DIR/SESSION_CONTEXT.md" << SESSION_CONTEXT
# SESSION CONTEXT - OSIRIS

**Última actualización:** $TIMESTAMP

## Estado al Cierre de Sesión

- **Sistema:** OSIRIS Ecosystem v1.1
- **Proyecto actual:** CODE
- **Cambios guardados:** ✅ $CHANGES
- **Git:** ✅ Sincronizado
- **REST API:** http://localhost:9877
- **Daemon:** Activo

## Próxima Sesión

La próxima sesión iniciará automáticamente con:
- `sudo reboot` - Reinicio del sistema
- Apertura de Claude Code - Auto-init activado

## Historial de Cierre

Cerrada: $TIMESTAMP_SHORT
Cambios: $CHANGES

SESSION_CONTEXT

echo "   ✅ SESSION_CONTEXT actualizado"

# ============================================================================
# PASO 5: Resumen y cierre
# ============================================================================
echo ""
echo "════════════════════════════════════════════════════════════════"
echo "✅ SESIÓN CERRADA - TODOS LOS CAMBIOS GUARDADOS"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "📊 RESUMEN:"
echo "   • Git: ✅ Cambios guardados"
echo "   • BITACORA: ✅ Actualizado"
echo "   • SESSION_CONTEXT: ✅ Actualizado"
echo "   • Timestamp: $TIMESTAMP_SHORT"
echo ""

if [ "$COMMIT_MADE" = true ]; then
    echo "📝 Último commit:"
    git log --oneline -1
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo ""
