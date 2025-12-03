#!/bin/bash
# OSIRIS Change Validation System
# Valida cambios ANTES de commitearlos para evitar romper el sistema
# Uso: bash ../validate_changes.sh
set -euo pipefail

set -e

COLOR_RED='\033[0;31m'
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[1;33m'
COLOR_BLUE='\033[0;34m'
COLOR_NC='\033[0m' # No Color

FAILED=0

echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
echo -e "${COLOR_BLUE}           OSIRIS CHANGE VALIDATION SYSTEM${COLOR_NC}"
echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
echo ""

# Validar RULES file
validate_rules() {
  echo -e "${COLOR_YELLOW}[1/6] Validating RULES file...${COLOR_NC}"

  if [ ! -f "RULES" ]; then
    echo -e "${COLOR_RED}❌ RULES file not found${COLOR_NC}"
    FAILED=$((FAILED + 1))
    return 1
  fi

  if ! grep -q "PURPOSE:" RULES; then
    echo -e "${COLOR_RED}❌ RULES missing PURPOSE section${COLOR_NC}"
    FAILED=$((FAILED + 1))
    return 1
  fi

  if ! grep -q "TECHNICAL STACK" RULES; then
    echo -e "${COLOR_RED}❌ RULES missing TECHNICAL STACK section${COLOR_NC}"
    FAILED=$((FAILED + 1))
    return 1
  fi

  echo -e "${COLOR_GREEN}✓ RULES file valid${COLOR_NC}"
}

# Validar scripts bash
validate_bash_scripts() {
  echo -e "${COLOR_YELLOW}[2/6] Validating bash scripts...${COLOR_NC}"

  local bash_errors=0

  for script in ../*.sh; do
    if [ -f "$script" ]; then
      if ! bash -n "$script" 2>/dev/null; then
        echo -e "${COLOR_RED}❌ Syntax error in $script${COLOR_NC}"
        bash -n "$script" 2>&1 | head -3
        bash_errors=$((bash_errors + 1))
      fi
    fi
  done

  if [ $bash_errors -gt 0 ]; then
    echo -e "${COLOR_RED}❌ Found $bash_errors bash script errors${COLOR_NC}"
    FAILED=$((FAILED + 1))
    return 1
  fi

  echo -e "${COLOR_GREEN}✓ All bash scripts valid${COLOR_NC}"
}

# Validar scripts python
validate_python_scripts() {
  echo -e "${COLOR_YELLOW}[3/6] Validating python scripts...${COLOR_NC}"

  if ! command -v python3 &> /dev/null; then
    echo -e "${COLOR_YELLOW}⚠ Python3 not available, skipping${COLOR_NC}"
    return 0
  fi

  local python_errors=0

  for script in $(find ../agentes -name "*.py" 2>/dev/null); do
    if [ -f "$script" ]; then
      if ! python3 -m py_compile "$script" 2>/dev/null; then
        echo -e "${COLOR_RED}❌ Syntax error in $script${COLOR_NC}"
        python_errors=$((python_errors + 1))
      fi
    fi
  done

  for script in $(find proyectos -path "*/scripts/*.py" 2>/dev/null); do
    if [ -f "$script" ]; then
      if ! python3 -m py_compile "$script" 2>/dev/null; then
        echo -e "${COLOR_RED}❌ Syntax error in $script${COLOR_NC}"
        python_errors=$((python_errors + 1))
      fi
    fi
  done

  if [ $python_errors -gt 0 ]; then
    echo -e "${COLOR_RED}❌ Found $python_errors python script errors${COLOR_NC}"
    FAILED=$((FAILED + 1))
    return 1
  fi

  echo -e "${COLOR_GREEN}✓ All python scripts valid${COLOR_NC}"
}

# Validar JSON files
validate_json() {
  echo -e "${COLOR_YELLOW}[4/6] Validating JSON files...${COLOR_NC}"

  if ! command -v python3 &> /dev/null; then
    echo -e "${COLOR_YELLOW}⚠ Python3 not available, skipping${COLOR_NC}"
    return 0
  fi

  local json_errors=0

  for json_file in $(find . -name "*.json" -not -path "./.git/*" -not -path "./backups/*" 2>/dev/null); do
    if ! python3 -m json.tool "$json_file" > /dev/null 2>&1; then
      echo -e "${COLOR_RED}❌ Invalid JSON in $json_file${COLOR_NC}"
      json_errors=$((json_errors + 1))
    fi
  done

  if [ $json_errors -gt 0 ]; then
    echo -e "${COLOR_RED}❌ Found $json_errors JSON errors${COLOR_NC}"
    FAILED=$((FAILED + 1))
    return 1
  fi

  echo -e "${COLOR_GREEN}✓ All JSON files valid${COLOR_NC}"
}

# Validar integridad de checksums
validate_integrity() {
  echo -e "${COLOR_YELLOW}[5/6] Validating file integrity...${COLOR_NC}"

  if [ -f "../.integrity_checksums.txt" ]; then
    if bash ../integrity_check.sh verify > /dev/null 2>&1; then
      echo -e "${COLOR_GREEN}✓ File integrity checksums valid${COLOR_NC}"
    else
      echo -e "${COLOR_RED}❌ File integrity violation detected${COLOR_NC}"
      FAILED=$((FAILED + 1))
      return 1
    fi
  else
    echo -e "${COLOR_YELLOW}⚠ Checksum file not found (will be created)${COLOR_NC}"
  fi
}

# Validar estado de git
validate_git_state() {
  echo -e "${COLOR_YELLOW}[6/6] Validating git state...${COLOR_NC}"

  if ! command -v git &> /dev/null; then
    echo -e "${COLOR_YELLOW}⚠ Git not available${COLOR_NC}"
    return 0
  fi

  # Verificar que BITACORA.md existe
  if [ ! -f "../BITACORA.md" ]; then
    echo -e "${COLOR_RED}❌ BITACORA.md not found${COLOR_NC}"
    FAILED=$((FAILED + 1))
    return 1
  fi

  echo -e "${COLOR_GREEN}✓ Git state valid${COLOR_NC}"
}

# Ejecutar todas las validaciones
echo -e "${COLOR_BLUE}Running validations...${COLOR_NC}"
echo ""

validate_rules
validate_bash_scripts
validate_python_scripts
validate_json
validate_integrity
validate_git_state

echo ""
echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"

if [ $FAILED -eq 0 ]; then
  echo -e "${COLOR_GREEN}✅ ALL VALIDATIONS PASSED - Safe to commit${COLOR_NC}"
  echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
  exit 0
else
  echo -e "${COLOR_RED}❌ VALIDATION FAILED - $FAILED error(s) found${COLOR_NC}"
  echo -e "${COLOR_RED}Fix errors before committing${COLOR_NC}"
  echo -e "${COLOR_BLUE}════════════════════════════════════════════════════════════════${COLOR_NC}"
  exit 1
fi
