#!/bin/bash
################################################################################
#              OSIRIS EXHAUSTIVE CODE REVIEW - BUSQUEDA EXHAUSTIVA DE BUGS     #
#                                                                              #
# Purpose: Detailed line-by-line code review searching for:                   #
#   - Bugs and logic errors                                                   #
#   - Security vulnerabilities                                                #
#   - Bad practices and anti-patterns                                          #
#   - Error handling issues                                                    #
#   - Resource leaks                                                           #
#   - Race conditions                                                          #
#   - Unhandled edge cases                                                     #
################################################################################
set -euo pipefail

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
ORANGE='\033[0;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Contadores
CRITICAL_BUGS=0
HIGH_SEVERITY=0
MEDIUM_SEVERITY=0
LOW_SEVERITY=0
WARNINGS=0
TOTAL_ISSUES=0

# Ubicación
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OSIRIS_DIR="$(cd "$CORE_DIR/.." && pwd)"

# Timestamps
REVIEW_START=$(date +%s)
REVIEW_DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Archivo de reportes
REVIEW_REPORT="/tmp/CODE_REVIEW_$(date +%s).txt"

################################################################################
# FUNCIONES DE REPORTE
################################################################################

section_header() {
    echo ""
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo "" | tee -a "$REVIEW_REPORT"
    echo "=== $1 ===" >> "$REVIEW_REPORT"
}

bug_critical() {
    local file="$1"
    local line="$2"
    local issue="$3"

    CRITICAL_BUGS=$((CRITICAL_BUGS + 1))
    TOTAL_ISSUES=$((TOTAL_ISSUES + 1))

    echo -e "${RED}🔴 CRÍTICO${NC} | $file:$line | $issue"
    echo "CRITICAL: $file:$line - $issue" >> "$REVIEW_REPORT"
}

bug_high() {
    local file="$1"
    local line="$2"
    local issue="$3"

    HIGH_SEVERITY=$((HIGH_SEVERITY + 1))
    TOTAL_ISSUES=$((TOTAL_ISSUES + 1))

    echo -e "${ORANGE}🔶 ALTO${NC} | $file:$line | $issue"
    echo "HIGH: $file:$line - $issue" >> "$REVIEW_REPORT"
}

bug_medium() {
    local file="$1"
    local line="$2"
    local issue="$3"

    MEDIUM_SEVERITY=$((MEDIUM_SEVERITY + 1))
    TOTAL_ISSUES=$((TOTAL_ISSUES + 1))

    echo -e "${YELLOW}🟡 MEDIO${NC} | $file:$line | $issue"
    echo "MEDIUM: $file:$line - $issue" >> "$REVIEW_REPORT"
}

bug_low() {
    local file="$1"
    local line="$2"
    local issue="$3"

    LOW_SEVERITY=$((LOW_SEVERITY + 1))
    TOTAL_ISSUES=$((TOTAL_ISSUES + 1))

    echo -e "${BLUE}🔵 BAJO${NC} | $file:$line | $issue"
    echo "LOW: $file:$line - $issue" >> "$REVIEW_REPORT"
}

warning() {
    local file="$1"
    local line="$2"
    local issue="$3"

    WARNINGS=$((WARNINGS + 1))

    echo -e "${GREEN}⚪ AVISO${NC} | $file:$line | $issue"
    echo "WARN: $file:$line - $issue" >> "$REVIEW_REPORT"
}

################################################################################
# INICIO DEL CODE REVIEW
################################################################################

> "$REVIEW_REPORT"  # Clear report file

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║       OSIRIS EXHAUSTIVE CODE REVIEW - BÚSQUEDA DE BUGS         ║"
echo "║          Análisis línea por línea de todos los scripts         ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo "🔍 Code review iniciado: $REVIEW_DATE"
echo "📁 Analizando: $OSIRIS_DIR"
echo ""

################################################################################
# SECCIÓN 1: ANÁLISIS DE BASH SCRIPTS
################################################################################

section_header "SECCIÓN 1: BASH SCRIPTS - BÚSQUEDA EXHAUSTIVA DE BUGS"

echo -e "${YELLOW}🔍 Buscando vulnerabilidades de seguridad comunes en Bash...${NC}"

# Buscar eval sin sanitizar - FIX: Refactorizar búsqueda
echo -e "\n${YELLOW}1.1 Búsqueda: eval() sin protección${NC}"
search_pattern="eval[[:space:]]*\(|eval[[:space:]]*\""
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null | grep -v "/venv/"); do
    if grep -En "$search_pattern" "$file" 2>/dev/null | grep -v "^[[:space:]]*#"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# && "$line_content" =~ eval ]]; then
                bug_critical "$file" "$line_num" "eval() puede ejecutar código injected - VERIFICAR SANITIZACIÓN"
            fi
        done < <(grep -En "$search_pattern" "$file" 2>/dev/null)
    fi
done

# Buscar source/. sin validar archivo
echo -e "\n${YELLOW}1.2 Búsqueda: source/. sin validación de archivo${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if grep -n "^\s*\.\s\|^\s*source\s" "$file" 2>/dev/null | grep -v "#"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                # Verificar si hay validación antes
                if ! grep -B3 "$line_num" "$file" 2>/dev/null | grep -q "test\|if\|\["; then
                    bug_high "$file" "$line_num" "source/. sin validación previa de existencia del archivo"
                fi
            fi
        done < <(grep -n "^\s*\.\s\|^\s*source\s" "$file" 2>/dev/null)
    fi
done

# Buscar command injection via variables sin comillas
echo -e "\n${YELLOW}1.3 Búsqueda: Variables sin comillas (command injection)${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    grep -n '\$[a-zA-Z_][a-zA-Z0-9_]*[^"]' "$file" 2>/dev/null | while IFS=: read -r line_num line_content; do
        if [[ ! "$line_content" =~ ^[[:space:]]*# && "$line_content" =~ cd\|rm\|mv\|cp\|exec ]]; then
            bug_high "$file" "$line_num" "Variable sin comillas en comando peligroso - posible command injection"
        fi
    done
done

# Buscar hardcoded passwords/secrets - FIX: Excluir venv y librerías externas
echo -e "\n${YELLOW}1.4 Búsqueda: Passwords o secrets hardcodeados${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null | grep -v "/venv/"); do
    if grep -in "password\|secret\|token\|api.key\|apikey" "$file" 2>/dev/null | grep -v "^#" | grep -v "example" | grep -v "VARIABLE\|variable"; then
        while IFS=: read -r line_num line_content; do
            # Solo reportar si contiene = (asignación real, no documentación)
            if [[ ! "$line_content" =~ ^[[:space:]]*# && "$line_content" =~ = ]]; then
                bug_critical "$file" "$line_num" "POSIBLE SECRET HARDCODEADO - Verificar si contiene credenciales reales"
            fi
        done < <(grep -in "password\|secret\|token\|api.key" "$file" 2>/dev/null)
    fi
done

# Buscar error handling incompleto
echo -e "\n${YELLOW}1.5 Búsqueda: Falta de error handling${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    # Contar líneas de comando vs líneas de chequeo de error
    total_lines=$(wc -l < "$file")
    error_checks=$(grep -c "|| exit\||| return\|&& {\|if \[\|if grep" "$file" 2>/dev/null || echo "0")

    if [ "$error_checks" -lt $((total_lines / 10)) ]; then
        bug_medium "$file" "1" "Muy pocos chequeos de error (solo $error_checks encontrados en $total_lines líneas)"
    fi
done

# Buscar pipes sin set -o pipefail
echo -e "\n${YELLOW}1.6 Búsqueda: Pipes complejos sin pipefail handling${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if ! grep -q "set -o pipefail" "$file" 2>/dev/null; then
        if grep -q " | " "$file" 2>/dev/null; then
            bug_medium "$file" "1" "Script tiene pipes pero no usa 'set -o pipefail' - errores pueden pasar desapercibidos"
        fi
    fi
done

# Buscar unquoted variables en contextos peligrosos
echo -e "\n${YELLOW}1.7 Búsqueda: Variables sin comillas en contextos críticos${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    grep -n 'rm .*\$\|mv .*\$\|cp .*\$' "$file" 2>/dev/null | while IFS=: read -r line_num line_content; do
        if [[ ! "$line_content" =~ \" && ! "$line_content" =~ ^[[:space:]]*# ]]; then
            bug_critical "$file" "$line_num" "Variable sin comillas en comando 'rm'/'mv'/'cp' - PELIGRO DE PÉRDIDA DE DATOS"
        fi
    done
done

# Buscar uso de $* sin comillas (debe ser $@)
echo -e "\n${YELLOW}1.8 Búsqueda: Uso de \$* en lugar de \$@ ${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if grep -n '\$\*' "$file" 2>/dev/null | grep -v "#" | grep -v 'echo \|printf'; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_high "$file" "$line_num" "Usa \$* en lugar de \$@ - puede causar word splitting incorrecto"
            fi
        done < <(grep -n '\$\*' "$file" 2>/dev/null | grep -v "#")
    fi
done

################################################################################
# SECCIÓN 2: ANÁLISIS DE PYTHON SCRIPTS
################################################################################

section_header "SECCIÓN 2: PYTHON SCRIPTS - BÚSQUEDA EXHAUSTIVA DE BUGS"

echo -e "${YELLOW}🔍 Buscando vulnerabilidades de seguridad en Python...${NC}"

# Buscar exec/eval en Python - FIX: Excluir venv
echo -e "\n${YELLOW}2.1 Búsqueda: exec()/eval() sin sanitización${NC}"
for file in $(find "$OSIRIS_DIR" -name "*.py" -type f 2>/dev/null | grep -v "/venv/" | head -30); do
    if grep -n "eval\|exec(" "$file" 2>/dev/null | grep -v "#" | grep -v "test\|example"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_critical "$file" "$line_num" "eval()/exec() puede ejecutar código arbitrario - VERIFICAR SANITIZACIÓN"
            fi
        done < <(grep -n "eval\|exec(" "$file" 2>/dev/null | grep -v "#")
    fi
done

# Buscar SQL injection - FIX: Excluir venv
echo -e "\n${YELLOW}2.2 Búsqueda: Posible SQL injection${NC}"
for file in $(find "$OSIRIS_DIR" -name "*.py" -type f 2>/dev/null | grep -v "/venv/" | head -30); do
    if grep -n "execute.*\+" "$file" 2>/dev/null | grep -v "#" | grep -v "parameterized\|%s"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_critical "$file" "$line_num" "Posible SQL injection - usar parameterized queries"
            fi
        done < <(grep -n "execute.*\+" "$file" 2>/dev/null | grep -v "#")
    fi
done

# Buscar hardcoded secrets en Python - FIX: Excluir venv
echo -e "\n${YELLOW}2.3 Búsqueda: Secrets o passwords hardcodeados en Python${NC}"
for file in $(find "$OSIRIS_DIR" -name "*.py" -type f 2>/dev/null | grep -v "/venv/" | head -30); do
    if grep -in "password.*=\|secret.*=\|token.*=\|api_key.*=" "$file" 2>/dev/null | grep -v "#" | grep -v "example\|test"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_critical "$file" "$line_num" "POSIBLE SECRET HARDCODEADO - Verificar credenciales"
            fi
        done < <(grep -in "password.*=\|secret.*=\|token.*=" "$file" 2>/dev/null | grep -v "#")
    fi
done

# Buscar exception handling incompleto
echo -e "\n${YELLOW}2.4 Búsqueda: Exception handling incompleto${NC}"
for file in $(find "$OSIRIS_DIR" -name "*.py" -type f 2>/dev/null | head -30); do
    if grep -n "except:" "$file" 2>/dev/null | grep -v "#"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_high "$file" "$line_num" "except: sin especificar tipo de excepción - demasiado general"
            fi
        done < <(grep -n "except:" "$file" 2>/dev/null | grep -v "#")
    fi
done

# Buscar uso de pickle sin validación
echo -e "\n${YELLOW}2.5 Búsqueda: Uso de pickle sin validación${NC}"
for file in $(find "$OSIRIS_DIR" -name "*.py" -type f 2>/dev/null | head -30); do
    if grep -n "pickle.load\|pickle.loads" "$file" 2>/dev/null | grep -v "#"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_critical "$file" "$line_num" "pickle.load() con datos no confiables - RIESGO DE EJECUCIÓN ARBITRARIA"
            fi
        done < <(grep -n "pickle.load" "$file" 2>/dev/null | grep -v "#")
    fi
done

# Buscar uso de os.system
echo -e "\n${YELLOW}2.6 Búsqueda: Uso de os.system() inseguro${NC}"
for file in $(find "$OSIRIS_DIR" -name "*.py" -type f 2>/dev/null | head -30); do
    if grep -n "os.system\|subprocess.call" "$file" 2>/dev/null | grep -v "#" | grep -v "list\|shell=False"; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_high "$file" "$line_num" "os.system() es inseguro - usar subprocess.run() con lista de args"
            fi
        done < <(grep -n "os.system\|subprocess.call" "$file" 2>/dev/null | grep -v "#")
    fi
done

################################################################################
# SECCIÓN 3: BÚSQUEDA GLOBAL DE ANTI-PATTERNS
################################################################################

section_header "SECCIÓN 3: ANTI-PATTERNS GLOBALES Y BAD PRACTICES"

echo -e "${YELLOW}🔍 Buscando anti-patterns en todo el codebase...${NC}"

# Buscar números mágicos sin constantes
echo -e "\n${YELLOW}3.1 Búsqueda: Números mágicos sin documentación${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if grep -n "[0-9]\{2,\}" "$file" | grep -v "#" | grep -v "2025\|2024\|timeout\|port\|line_num"; then
        count=$(grep -c "[0-9]\{4\}" "$file" 2>/dev/null || echo "0")
        if [ "$count" -gt 5 ]; then
            warning "$file" "1" "Múltiples números sin explicación ($count encontrados) - usar constantes nombradas"
        fi
    fi
done

# Buscar hardcoded paths absolutos
echo -e "\n${YELLOW}3.2 Búsqueda: Hardcoded absolute paths${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if grep -n '"/home/\|"/root/\|"/tmp/' "$file" 2>/dev/null | grep -v "#" | head -3; then
        warning "$file" "1" "Paths absolutos hardcodeados - usar variables de entorno"
    fi
done

# Buscar loops infinitos potenciales
echo -e "\n${YELLOW}3.3 Búsqueda: Loops potencialmente infinitos${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if grep -n "while true\|while :;" "$file" 2>/dev/null; then
        # Verificar si hay break condition
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                # Check next 50 lines for break/exit
                if ! sed -n "${line_num},$((line_num+50))p" "$file" | grep -q "break\|exit\|return"; then
                    bug_medium "$file" "$line_num" "Loop infinito sin condición clara de salida"
                fi
            fi
        done < <(grep -n "while true\|while :;" "$file" 2>/dev/null)
    fi
done

# Buscar race conditions potenciales
echo -e "\n${YELLOW}3.4 Búsqueda: Race conditions potenciales${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if grep -n "test -f\|test -d" "$file" 2>/dev/null | grep -v "#"; then
        # Verificar si después hace operación en el archivo
        if grep -A3 "test -f" "$file" 2>/dev/null | grep -q "rm \|mv \|cp \|chmod"; then
            warning "$file" "1" "Posible race condition entre test y operación en archivo"
        fi
    fi
done

# Buscar variables globales innecesarias
echo -e "\n${YELLOW}3.5 Búsqueda: Variables globales excesivas${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    global_vars=$(grep -E "^[A-Z_]+=|^[a-z_]+=" "$file" 2>/dev/null | wc -l)
    if [ "$global_vars" -gt 20 ]; then
        warning "$file" "1" "Muchas variables globales ($global_vars) - considerar usar funciones locales"
    fi
done

################################################################################
# SECCIÓN 4: BÚSQUEDA DE DEPENDENCIAS FALTANTES
################################################################################

section_header "SECCIÓN 4: DEPENDENCIAS Y RECURSOS FALTANTES"

echo -e "${YELLOW}🔍 Buscando dependencias no verificadas...${NC}"

# Buscar comandos externos sin verificar si existen
echo -e "\n${YELLOW}4.1 Búsqueda: Comandos externos sin validación${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    for cmd in python3 git tmux curl wget grep sed awk; do
        if grep -q "$cmd" "$file" 2>/dev/null; then
            if ! grep -q "command -v $cmd\|which $cmd" "$file" 2>/dev/null; then
                warning "$file" "1" "Usa comando '$cmd' sin verificar si está disponible"
            fi
        fi
    done
done

# Buscar archivos/directorios que se presuponen existen
echo -e "\n${YELLOW}4.2 Búsqueda: Archivos/directorios sin validación${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    if grep -n 'cat \|source \|\. ' "$file" 2>/dev/null | grep -v "test\|if\|\["; then
        while IFS=: read -r line_num line_content; do
            if [[ ! "$line_content" =~ ^[[:space:]]*# ]]; then
                bug_medium "$file" "$line_num" "Acceso a archivo sin validar existencia previa"
            fi
        done < <(grep -n 'cat \|source \|\. ' "$file" 2>/dev/null | grep -v "test\|if")
    fi
done

################################################################################
# SECCIÓN 5: BÚSQUEDA DE PROBLEMAS DE MANTENIBILIDAD
################################################################################

section_header "SECCIÓN 5: PROBLEMAS DE MANTENIBILIDAD Y DOCUMENTACIÓN"

echo -e "${YELLOW}🔍 Buscando problemas de mantenibilidad...${NC}"

# Funciones sin documentación
echo -e "\n${YELLOW}5.1 Búsqueda: Funciones sin documentación${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    grep -n "^[a-z_].*() {" "$file" 2>/dev/null | while IFS=: read -r line_num line_content; do
        # Check if there's a comment before the function
        if ! sed -n "$((line_num-3)),${line_num}p" "$file" | grep -q "#"; then
            warning "$file" "$line_num" "Función sin documentación"
        fi
    done
done

# Funciones demasiado largas
echo -e "\n${YELLOW}5.2 Búsqueda: Funciones demasiado largas${NC}"
for file in $(find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null); do
    awk '
        /^[a-z_]+\(\) \{/ {
            func_start = NR
            func_name = $1
            brace_count = 1
        }
        func_start && /\{/ { brace_count++ }
        func_start && /\}/ { brace_count-- }
        func_start && brace_count == 0 {
            func_length = NR - func_start
            if (func_length > 100) {
                print "Función " func_name " es demasiado larga (" func_length " líneas)"
            }
            func_start = 0
        }
    ' "$file"
done | while read msg; do
    warning "$file" "1" "$msg"
done

################################################################################
# RESUMEN FINAL
################################################################################

REVIEW_END=$(date +%s)
REVIEW_DURATION=$((REVIEW_END - REVIEW_START))

section_header "RESUMEN DE CODE REVIEW"

echo -e "${BLUE}📊 ESTADÍSTICAS DE ISSUES ENCONTRADOS${NC}"
echo ""
echo -e "   ${RED}🔴 Críticos:${NC}      $CRITICAL_BUGS"
echo -e "   ${ORANGE}🔶 Alto Riesgo:${NC}    $HIGH_SEVERITY"
echo -e "   ${YELLOW}🟡 Severidad Media:${NC} $MEDIUM_SEVERITY"
echo -e "   ${BLUE}🔵 Bajo Riesgo:${NC}    $LOW_SEVERITY"
echo -e "   ${GREEN}⚪ Avisos:${NC}         $WARNINGS"
echo ""
echo -e "   ${CYAN}TOTAL ISSUES: $TOTAL_ISSUES${NC}"
echo -e "   ${CYAN}Duración: ${REVIEW_DURATION}s${NC}"
echo ""

if [ "$CRITICAL_BUGS" -eq 0 ] && [ "$HIGH_SEVERITY" -eq 0 ]; then
    echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}✅ NO SE ENCONTRARON BUGS CRÍTICOS O DE ALTO RIESGO${NC}"
    echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
    EXIT_CODE=0
elif [ "$CRITICAL_BUGS" -eq 0 ]; then
    echo -e "${YELLOW}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}⚠️  SE ENCONTRARON ISSUES DE ALTO RIESGO - REVISAR${NC}"
    echo -e "${YELLOW}════════════════════════════════════════════════════════════════${NC}"
    EXIT_CODE=1
else
    echo -e "${RED}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${RED}❌ BUGS CRÍTICOS ENCONTRADOS - SOLUCIONAR INMEDIATAMENTE${NC}"
    echo -e "${RED}════════════════════════════════════════════════════════════════${NC}"
    EXIT_CODE=2
fi

echo ""
echo -e "📄 Reporte completo: ${YELLOW}$REVIEW_REPORT${NC}"
echo ""

# Guardar resumen en reportes
{
    echo "CODE REVIEW SUMMARY"
    echo "=================="
    echo "Date: $REVIEW_DATE"
    echo "Duration: ${REVIEW_DURATION}s"
    echo ""
    echo "Issues Found:"
    echo "  Critical: $CRITICAL_BUGS"
    echo "  High: $HIGH_SEVERITY"
    echo "  Medium: $MEDIUM_SEVERITY"
    echo "  Low: $LOW_SEVERITY"
    echo "  Warnings: $WARNINGS"
    echo "  Total: $TOTAL_ISSUES"
    echo ""
    echo "Recommendation:"
    if [ "$CRITICAL_BUGS" -gt 0 ]; then
        echo "  CRITICAL - Fix immediately before production"
    elif [ "$HIGH_SEVERITY" -gt 0 ]; then
        echo "  HIGH - Fix before next release"
    elif [ "$MEDIUM_SEVERITY" -gt 0 ]; then
        echo "  MEDIUM - Consider fixing in near future"
    else
        echo "  LOW - Optional improvements"
    fi
} >> "$REVIEW_REPORT"

# Show last 30 lines
echo -e "${CYAN}📋 ÚLTIMOS ISSUES ENCONTRADOS:${NC}"
echo "---"
tail -30 "$REVIEW_REPORT"

exit $EXIT_CODE
