#!/bin/bash
# © 2025 - Alias para Claude Code + OSIRIS
# Source este archivo en tu sesión para tener comandos OSIRIS
set -euo pipefail

# Alias principal
alias claude-inicia-osiris='bash /home/juan/Escritorio/osiris/core/scripts/core/INIT_OSIRIS_FULL.sh'

# Comandos OSIRIS útiles
osiris() {
    OSIRIS_DIR="/home/juan/Escritorio/osiris"
    CORE_DIR="$OSIRIS_DIR/core"

    case "$1" in
        status)
            echo "════════════════════════════════════════════════════════════════"
            echo "           📊 OSIRIS STATUS"
            echo "════════════════════════════════════════════════════════════════"
            echo ""
            echo "tmux sessions:"
            tmux list-sessions 2>/dev/null || echo "  No tmux sessions"
            echo ""
            echo "REST API:"
            curl -s http://localhost:9877/status | jq 2>/dev/null || echo "  API no responde"
            echo ""
            echo "Sesión Claude:"
            if [ -f "$HOME/.claude_osiris_session" ]; then
                cat "$HOME/.claude_osiris_session"
            else
                echo "  No enlazada"
            fi
            ;;
        save)
            echo "💾 Guardando memoria OSIRIS..."
            cd "$OSIRIS_DIR"
            git add ../*.md proyectos/
            git commit -m "Manual save: $(date -Iseconds)" 2>/dev/null
            echo "✅ Guardado"
            ;;
        project)
            if [ -z "$2" ]; then
                echo "Proyectos disponibles:"
                ls -1 "$OSIRIS_DIR/proyectos/"
            else
                export OSIRIS_PROJECT="$2"
                echo "✅ Proyecto cambiado a: $2"
            fi
            ;;
        *)
            echo "Comandos OSIRIS:"
            echo "  osiris status   - Ver estado del sistema"
            echo "  osiris save     - Guardar manualmente"
            echo "  osiris project  - Cambiar proyecto"
            ;;
    esac
}

# Auto-cargar contexto si existe - FIX CRÍTICO: Validar antes de source
if [ -f "$HOME/.claude_osiris_session" ]; then
    if ! source "$HOME/.claude_osiris_session"; then
        echo "⚠️ Advertencia: No se pudo cargar sesión OSIRIS" >&2
    else
        echo "✅ Sesión OSIRIS cargada"
    fi
elif [ -n "$OSIRIS_DEBUG" ]; then
    echo "🔍 Debug: No existe $HOME/.claude_osiris_session"
fi

echo "💡 Comandos disponibles:"
echo "   claude-inicia-osiris   - Iniciar OSIRIS completo"
echo "   osiris status          - Ver estado"
echo "   osiris save            - Guardar manualmente"
echo "   osiris project         - Gestionar proyectos"
