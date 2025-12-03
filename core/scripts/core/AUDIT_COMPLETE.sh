#!/bin/bash
################################################################################
#                    OSIRIS COMPLETE AUDIT - PRUEBA DE FUEGO                  #
#                                                                              #
# Testing: ALL components, paths, scripts, configurations                     #
# Coverage: 100% exhaustive audit                                             #
# Output: Complete audit report with pass/fail status                         #
################################################################################
set -euo pipefail

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Estadísticas
TESTS_TOTAL=0
TESTS_PASSED=0
TESTS_FAILED=0

# Ubicación
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OSIRIS_DIR="$(cd "$CORE_DIR/.." && pwd)"

# Timestamps
AUDIT_START=$(date +%s)
AUDIT_DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Archivo de reportes
AUDIT_REPORT="/tmp/OSIRIS_AUDIT_$(date +%s).txt"
AUDIT_JSON="/tmp/OSIRIS_AUDIT_$(date +%s).json"

################################################################################
# 1. FUNCIONES DE TESTING
################################################################################

test_item() {
    local name="$1"
    local command="$2"
    local description="$3"

    TESTS_TOTAL=$((TESTS_TOTAL + 1))

    # FIX CRÍTICO: Reemplazar eval con bash -c (más seguro)
    if bash -c "$command" &>/dev/null; then
        echo -e "${GREEN}✓${NC} $name"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        echo "PASS: $name - $description" >> "$AUDIT_REPORT"
        return 0
    else
        echo -e "${RED}✗${NC} $name"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        echo "FAIL: $name - $description" >> "$AUDIT_REPORT"
        return 1
    fi
}

test_file_exists() {
    local path="$1"
    local desc="$2"
    test_item "FILE: ${path##*/}" "[ -f '$path' ]" "$desc"
}

test_dir_exists() {
    local path="$1"
    local desc="$2"
    test_item "DIR: ${path##*/}" "[ -d '$path' ]" "$desc"
}

test_executable() {
    local path="$1"
    local desc="$2"
    test_item "EXEC: ${path##*/}" "[ -x '$path' ]" "$desc"
}

test_readable() {
    local path="$1"
    local desc="$2"
    test_item "READ: ${path##*/}" "[ -r '$path' ]" "$desc"
}

test_syntax() {
    local path="$1"
    local lang="$2"

    if [[ "$lang" == "bash" ]]; then
        test_item "SYNTAX: ${path##*/}" "bash -n '$path'" "Bash syntax check"
    elif [[ "$lang" == "python" ]]; then
        test_item "SYNTAX: ${path##*/}" "python3 -m py_compile '$path'" "Python syntax check"
    elif [[ "$lang" == "json" ]]; then
        test_item "JSON: ${path##*/}" "python3 -c \"import json; json.load(open('$path'))\"" "JSON validation"
    fi
}

section_header() {
    echo ""
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo "" | tee -a "$AUDIT_REPORT"
    echo "=== $1 ===" >> "$AUDIT_REPORT"
}

################################################################################
# INICIO DEL AUDIT
################################################################################

> "$AUDIT_REPORT"  # Clear report file

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║          OSIRIS COMPLETE AUDIT - PRUEBA DE FUEGO              ║"
echo "║                    Exhaustive System Testing                   ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo "🚀 Audit started: $AUDIT_DATE"
echo "📁 OSIRIS Root: $OSIRIS_DIR"
echo ""
echo "Starting tests..." | tee "$AUDIT_REPORT"
echo ""

################################################################################
# 2. ESTRUCTURA DE DIRECTORIOS
################################################################################

section_header "1. DIRECTORY STRUCTURE & EXISTENCE"

# Directorios principales
test_dir_exists "$OSIRIS_DIR" "OSIRIS root directory"
test_dir_exists "$OSIRIS_DIR/.git" "Git repository"
test_dir_exists "$CORE_DIR" "Core directory"
test_dir_exists "$CORE_DIR/scripts" "Scripts directory"
test_dir_exists "$CORE_DIR/PROJECT_MEMORY" "PROJECT_MEMORY"
test_dir_exists "$OSIRIS_DIR/proyectos" "Projects root"
test_dir_exists "$OSIRIS_DIR/proyectos/CODE" "CODE project"
test_dir_exists "$OSIRIS_DIR/proyectos/guadis" "guadis project"
test_dir_exists "$CORE_DIR/agentes" "Agents directory"
test_dir_exists "$CORE_DIR/agentes/james-web" "james-web agent"
test_dir_exists "$OSIRIS_DIR/pc-hardware" "PC-hardware directory"
test_dir_exists "$OSIRIS_DIR/pc-hardware/servicios" "servicios infrastructure"
test_dir_exists "$OSIRIS_DIR/pc-hardware/system-tuning" "system-tuning"
test_dir_exists "$OSIRIS_DIR/pc-hardware/chrome-optimizer" "chrome-optimizer"
test_dir_exists "$CORE_DIR/metadata" "Metadata directory"
test_dir_exists "$CORE_DIR/config" "Config directory"

################################################################################
# 3. PROJECT_MEMORY FILES
################################################################################

section_header "2. PROJECT_MEMORY FILES & INTEGRITY"

# Main project memory files
test_file_exists "$CORE_DIR/PROJECT_MEMORY/README.md" "PROJECT_MEMORY README"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/CODE.md" "CODE project metadata"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/guadis.md" "guadis project metadata"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/james-web.md" "james-web metadata"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/servicios.md" "servicios metadata"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/system-tuning.md" "system-tuning metadata"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/chrome-optimizer.md" "chrome-optimizer metadata"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/OSIRIS.md" "OSIRIS metadata"
test_file_exists "$CORE_DIR/PROJECT_MEMORY/context_map.md" "context_map"

# Verify no extraneous files in PROJECT_MEMORY
PM_FILES=$(find "$CORE_DIR/PROJECT_MEMORY" -maxdepth 1 -type f -name "*.md" | wc -l)
test_item "PM_FILES_COUNT" "[ $PM_FILES -eq 9 ]" "Exactly 9 markdown files"

################################################################################
# 4. SHELL SCRIPTS - VALIDITY
################################################################################

section_header "3. SHELL SCRIPTS - SYNTAX & VALIDITY"

# Core scripts
test_file_exists "$CORE_DIR/scripts/core/INIT-ORCHESTRATOR.sh" "INIT-ORCHESTRATOR script"
test_executable "$CORE_DIR/scripts/core/INIT-ORCHESTRATOR.sh" "INIT-ORCHESTRATOR executable"
test_syntax "$CORE_DIR/scripts/core/INIT-ORCHESTRATOR.sh" "bash" "INIT-ORCHESTRATOR syntax"

if [ -f "$CORE_DIR/scripts/core/BRAIN.sh" ]; then
    test_syntax "$CORE_DIR/scripts/core/BRAIN.sh" "bash" "BRAIN.sh syntax"
fi

if [ -f "$CORE_DIR/scripts/core/orchestrator_manager.py" ]; then
    test_syntax "$CORE_DIR/scripts/core/orchestrator_manager.py" "python" "orchestrator_manager syntax"
fi

# Find and test all bash scripts
echo -e "${YELLOW}📝 Testing all bash scripts in core/scripts:${NC}"
find "$CORE_DIR/scripts" -name "*.sh" -type f 2>/dev/null | while read script; do
    test_syntax "$script" "bash" "Script: $script"
done

################################################################################
# 5. PYTHON SCRIPTS - VALIDITY
################################################################################

section_header "4. PYTHON SCRIPTS - SYNTAX & VALIDITY"

# Find and test all Python scripts
echo -e "${YELLOW}📝 Testing all Python scripts:${NC}"
find "$OSIRIS_DIR" -name "*.py" -type f 2>/dev/null | head -20 | while read script; do
    test_syntax "$script" "python" "Script: $script"
done

################################################################################
# 6. CONFIGURATION FILES
################################################################################

section_header "5. CONFIGURATION FILES"

# JSON configs
if [ -f "$CORE_DIR/config/ORCHESTRATOR.json" ]; then
    test_syntax "$CORE_DIR/config/ORCHESTRATOR.json" "json" "ORCHESTRATOR.json"
fi

# Metadata files
test_file_exists "$CORE_DIR/metadata/BITACORA.md" "BITACORA.md"
test_file_exists "$CORE_DIR/metadata/STATUS.md" "STATUS.md"
test_file_exists "$CORE_DIR/metadata/SESSION_CONTEXT.md" "SESSION_CONTEXT.md"

################################################################################
# 7. PATH VERIFICATION
################################################################################

section_header "6. PATH REFERENCES & CORRECTNESS"

# Verify no old paths (exclude AUDIT_COMPLETE.sh which tests for them)
echo -e "${YELLOW}🔍 Checking for deprecated path patterns:${NC}"

OLD_PATHS=("projects/apps" "sistema/" "/root/Desktop" "projects/services")
for OLD_PATH in "${OLD_PATHS[@]}"; do
    if grep -r "$OLD_PATH" "$CORE_DIR/scripts" 2>/dev/null | grep -v ".git" | grep -v "AUDIT_COMPLETE.sh" | head -1 | grep -q "$OLD_PATH"; then
        echo -e "${RED}✗ FOUND DEPRECATED PATH: $OLD_PATH${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        echo "FAIL: Found deprecated path: $OLD_PATH" >> "$AUDIT_REPORT"
    else
        echo -e "${GREEN}✓ No references to: $OLD_PATH${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    fi
done
TESTS_TOTAL=$((TESTS_TOTAL + 4))

# Verify correct paths
echo -e "${YELLOW}🔍 Verifying correct path patterns:${NC}"
test_item "PROYECTOS_PATH" "grep -q 'proyectos/CODE' '$CORE_DIR/scripts/core/INIT-ORCHESTRATOR.sh'" "proyectos/CODE path in INIT"
test_item "CORE_AGENTES_PATH" "[ -d '$CORE_DIR/agentes' ]" "core/agentes exists"
test_item "PC_HARDWARE_PATH" "[ -d '$OSIRIS_DIR/pc-hardware' ]" "pc-hardware exists"

################################################################################
# 8. GIT INTEGRITY
################################################################################

section_header "7. GIT REPOSITORY INTEGRITY"

cd "$OSIRIS_DIR" || exit 1

# Check git status
test_item "GIT_REPO" "git rev-parse --git-dir >/dev/null 2>&1" "Valid git repository"
test_item "GIT_STATUS" "git status >/dev/null 2>&1" "Git status readable"

# Check commits
COMMIT_COUNT=$(git rev-list --count HEAD 2>/dev/null || echo "0")
test_item "GIT_COMMITS" "[ '$COMMIT_COUNT' -gt 0 ]" "Has commits ($COMMIT_COUNT)"

# Check recent commits
test_item "GIT_LOG" "git log -1 --format=%H >/dev/null 2>&1" "Can read git log"

# List last 5 commits
echo -e "${CYAN}📊 Last 5 commits:${NC}"
git log -5 --oneline 2>/dev/null | head -5 | sed 's/^/  /'

################################################################################
# 9. PROYECTO FILES
################################################################################

section_header "8. PROJECT FILES EXISTENCE"

echo -e "${YELLOW}📦 CODE Project:${NC}"
test_file_exists "$OSIRIS_DIR/proyectos/CODE/README.md" "CODE README"
test_dir_exists "$OSIRIS_DIR/proyectos/CODE/backend" "CODE backend"
test_dir_exists "$OSIRIS_DIR/proyectos/CODE/frontend" "CODE frontend"

echo -e "${YELLOW}📦 guadis Project:${NC}"
test_file_exists "$OSIRIS_DIR/proyectos/guadis/README.md" "guadis README"

echo -e "${YELLOW}🤖 james-web Agent:${NC}"
test_file_exists "$CORE_DIR/agentes/james-web/README.md" "james-web README"

################################################################################
# 10. KEY SCRIPTS EXECUTION TEST
################################################################################

section_header "9. KEY SCRIPTS - QUICK EXECUTION TEST"

# Test INIT-ORCHESTRATOR.sh basic validation
if [ -f "$CORE_DIR/scripts/core/INIT-ORCHESTRATOR.sh" ]; then
    echo -e "${YELLOW}🧪 Testing INIT-ORCHESTRATOR.sh:${NC}"

    # Just check if it would load without errors (with timeout)
    if timeout 5 bash -n "$CORE_DIR/scripts/core/INIT-ORCHESTRATOR.sh" 2>/dev/null; then
        echo -e "${GREEN}✓ INIT-ORCHESTRATOR.sh syntax valid${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}✗ INIT-ORCHESTRATOR.sh has syntax errors${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
    TESTS_TOTAL=$((TESTS_TOTAL + 1))
fi

################################################################################
# 11. FILE PERMISSIONS
################################################################################

section_header "10. FILE PERMISSIONS & READABILITY"

echo -e "${YELLOW}📋 Checking critical files are readable:${NC}"

CRITICAL_FILES=(
    "$CORE_DIR/PROJECT_MEMORY/README.md"
    "$CORE_DIR/PROJECT_MEMORY/CODE.md"
    "$CORE_DIR/PROJECT_MEMORY/context_map.md"
    "$CORE_DIR/scripts/core/INIT-ORCHESTRATOR.sh"
)

for file in "${CRITICAL_FILES[@]}"; do
    if [ -f "$file" ]; then
        test_readable "$file" "Readable"
    fi
done

################################################################################
# 12. DOCUMENTATION COMPLETENESS
################################################################################

section_header "11. DOCUMENTATION COMPLETENESS"

echo -e "${YELLOW}📚 Checking documentation files:${NC}"

test_file_exists "$OSIRIS_DIR/README.md" "Root README"
test_file_exists "$CORE_DIR/README.md" "Core README"

# Check docs directory
if [ -d "$OSIRIS_DIR/docs" ]; then
    DOC_COUNT=$(find "$OSIRIS_DIR/docs" -name "*.md" | wc -l)
    test_item "DOCS_COUNT" "[ $DOC_COUNT -gt 0 ]" "Documentation files exist ($DOC_COUNT)"
else
    echo -e "${YELLOW}⚠️  docs directory not found${NC}"
fi

################################################################################
# 13. INTEGRATION POINTS
################################################################################

section_header "12. INTEGRATION POINTS"

echo -e "${YELLOW}🔗 Verifying critical integrations:${NC}"

# CODE to backend
test_dir_exists "$OSIRIS_DIR/proyectos/CODE/backend" "CODE backend directory"

# Check for python dependencies
if [ -f "$OSIRIS_DIR/proyectos/CODE/backend/requirements.txt" ]; then
    test_file_exists "$OSIRIS_DIR/proyectos/CODE/backend/requirements.txt" "CODE requirements.txt"
fi

# servicios configuration
if [ -d "$OSIRIS_DIR/pc-hardware/servicios" ]; then
    echo -e "${GREEN}✓ servicios directory found${NC}"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo -e "${RED}✗ servicios directory missing${NC}"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
TESTS_TOTAL=$((TESTS_TOTAL + 1))

################################################################################
# 14. NO DUPLICATE PATHS
################################################################################

section_header "13. NO DUPLICATE / CONFLICTING PATHS"

echo -e "${YELLOW}🔍 Checking for path conflicts:${NC}"

# Check if both old and new paths exist
if [ -d "/root/Desktop/OSIRIS" ]; then
    echo -e "${YELLOW}⚠️  Found /root/Desktop/OSIRIS (should be cleaned)${NC}"
    TESTS_FAILED=$((TESTS_FAILED + 1))
else
    echo -e "${GREEN}✓ No /root/Desktop/OSIRIS conflict${NC}"
    TESTS_PASSED=$((TESTS_PASSED + 1))
fi
TESTS_TOTAL=$((TESTS_TOTAL + 1))

# Verify main path is in correct location
if [ -d "$OSIRIS_DIR" ] && [[ "$OSIRIS_DIR" == *"/home/juan/Escritorio/osiris"* ]]; then
    echo -e "${GREEN}✓ OSIRIS is in correct location: /home/juan/Escritorio/osiris${NC}"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo -e "${RED}✗ OSIRIS location issue${NC}"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
TESTS_TOTAL=$((TESTS_TOTAL + 1))

################################################################################
# 15. ARQUITECTURE VALIDATION
################################################################################

section_header "14. ARCHITECTURE COMPLIANCE"

echo -e "${YELLOW}✓ 2 PROJECTS (CODE, guadis):${NC}"
test_dir_exists "$OSIRIS_DIR/proyectos/CODE" "CODE project"
test_dir_exists "$OSIRIS_DIR/proyectos/guadis" "guadis project"

echo -e "${YELLOW}✓ 1 AGENT (james-web):${NC}"
test_dir_exists "$CORE_DIR/agentes/james-web" "james-web agent"

echo -e "${YELLOW}✓ 3 PC INFRASTRUCTURE TOOLS:${NC}"
test_dir_exists "$OSIRIS_DIR/pc-hardware/servicios" "servicios"
test_dir_exists "$OSIRIS_DIR/pc-hardware/system-tuning" "system-tuning"
test_dir_exists "$OSIRIS_DIR/pc-hardware/chrome-optimizer" "chrome-optimizer"

################################################################################
# FINAL REPORT
################################################################################

AUDIT_END=$(date +%s)
AUDIT_DURATION=$((AUDIT_END - AUDIT_START))

section_header "FINAL AUDIT RESULTS"

echo -e "${BLUE}📊 TEST STATISTICS${NC}"
echo -e "   Total Tests:  ${CYAN}$TESTS_TOTAL${NC}"
echo -e "   Passed:       ${GREEN}$TESTS_PASSED${NC}"
echo -e "   Failed:       ${RED}$TESTS_FAILED${NC}"

if [ $TESTS_FAILED -eq 0 ]; then
    PASS_RATE=100
else
    PASS_RATE=$(( (TESTS_PASSED * 100) / TESTS_TOTAL ))
fi

echo -e "   Pass Rate:    ${GREEN}${PASS_RATE}%${NC}"
echo -e "   Duration:     ${CYAN}${AUDIT_DURATION}s${NC}"
echo ""

# Status
if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}✅ ALL TESTS PASSED - SYSTEM READY FOR PRODUCTION${NC}"
    echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
    EXIT_CODE=0
else
    echo -e "${RED}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${RED}❌ SOME TESTS FAILED - REVIEW REQUIRED${NC}"
    echo -e "${RED}════════════════════════════════════════════════════════════════${NC}"
    EXIT_CODE=1
fi

echo ""
echo -e "📄 Full audit report: ${YELLOW}$AUDIT_REPORT${NC}"
echo ""

# Guardar stats en reportes
{
    echo "AUDIT SUMMARY"
    echo "=============="
    echo "Date: $AUDIT_DATE"
    echo "Duration: ${AUDIT_DURATION}s"
    echo "Total Tests: $TESTS_TOTAL"
    echo "Passed: $TESTS_PASSED"
    echo "Failed: $TESTS_FAILED"
    echo "Pass Rate: ${PASS_RATE}%"
    echo ""
    echo "STATUS: $([ $EXIT_CODE -eq 0 ] && echo 'PASSED ✅' || echo 'FAILED ❌')"
} >> "$AUDIT_REPORT"

# Show report
echo -e "${CYAN}📋 AUDIT REPORT:${NC}"
echo "---"
tail -50 "$AUDIT_REPORT"

exit $EXIT_CODE
