#!/bin/bash
#
# VALIDATE_STRUCTURE.sh - Enforce OSIRIS directory structure
# Prevents loose files from accumulating in OSIRIS root
#
# Run before committing: ./core/scripts/utils/VALIDATE_STRUCTURE.sh
#

set -e

OSIRIS_ROOT="/home/juan/Escritorio/osiris"
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "🔍 Validando estructura de OSIRIS..."
echo ""

# Allowed files in root
ALLOWED_FILES=(
    ".git"
    ".gitignore"
    "README.md"
)

# Allowed directories in root
ALLOWED_DIRS=(
    "core"
    "docs"
    "pc-hardware"
    "proyectos"
    "sistema"
)

ERRORS=0

echo "📋 Verificando archivos en raíz..."
for file in "$OSIRIS_ROOT"/*; do
    filename=$(basename "$file")

    # Skip hidden files and .git
    if [[ "$filename" == .* ]]; then
        continue
    fi

    # Check if it's a file
    if [ -f "$file" ]; then
        # Check if it's in allowed list
        if [[ ! " ${ALLOWED_FILES[@]} " =~ " ${filename} " ]]; then
            echo -e "${RED}❌ ARCHIVO SUELTO NO PERMITIDO: $filename${NC}"
            echo "   Acción: Mueve a docs/ o elimina si es obsoleto"
            ((ERRORS++))
        fi
    fi
done

echo ""
echo "📁 Verificando carpetas en raíz..."
for dir in "$OSIRIS_ROOT"/*/; do
    dirname=$(basename "$dir")

    # Skip .git
    if [[ "$dirname" == ".git" ]]; then
        continue
    fi

    if [[ ! " ${ALLOWED_DIRS[@]} " =~ " ${dirname} " ]]; then
        echo -e "${RED}❌ CARPETA NO PERMITIDA: $dirname${NC}"
        echo "   Acción: Mueve a proyectos/ si es un proyecto"
        ((ERRORS++))
    fi
done

echo ""
echo "✅ Verificando directorios requeridos..."
for dir in "${ALLOWED_DIRS[@]}"; do
    if [ ! -d "$OSIRIS_ROOT/$dir" ]; then
        echo -e "${YELLOW}⚠️  FALTA CARPETA: $dir${NC}"
        mkdir -p "$OSIRIS_ROOT/$dir"
        echo "   Creada: $dir"
    fi
done

echo ""
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✅ ESTRUCTURA VÁLIDA - Todos los archivos están en su lugar${NC}"
    echo ""
    echo "Estructura actual:"
    echo "OSIRIS/"
    echo "├── .git/"
    echo "├── .gitignore"
    echo "├── README.md"
    echo "├── core/              (OSIRIS system)"
    echo "├── docs/              (Documentation)"
    echo "├── pc-hardware/       (Hardware tools)"
    echo "├── proyectos/         (All projects)"
    echo "└── sistema/           (System state: BITACORA.md, SESSION_CONTEXT.md)"
    exit 0
else
    echo -e "${RED}❌ SE ENCONTRARON $ERRORS PROBLEMAS DE ESTRUCTURA${NC}"
    echo ""
    echo "Para corregir:"
    echo "1. Mueve archivos sueltos a docs/ o proyectos/"
    echo "2. Elimina archivos obsoletos"
    echo "3. No crees archivos directamente en raíz"
    exit 1
fi
