#!/bin/bash
# OSIRIS Integrity Check System
# Verifica integridad de archivos críticos usando SHA256 checksums
# Uso: bash ../integrity_check.sh {create|verify|report}
set -euo pipefail

set -e

CHECKSUMS_FILE="../.integrity_checksums.txt"
CRITICAL_FILES=(
  "RULES"
  "RULES"
  "AUDIT_CHECKLIST.md"
  "BACKUP_STRATEGY.md"
  "../BRAIN.sh"
  "../BITACORA.md"
  ".gitignore"
)

COLOR_RED='\033[0;31m'
COLOR_GREEN='\033[0;32m'
COLOR_YELLOW='\033[1;33m'
COLOR_NC='\033[0m' # No Color

# Crear checksums de archivos críticos
create_checksums() {
  echo -e "${COLOR_GREEN}Creating integrity checksums...${COLOR_NC}"
  {
    echo "# OSIRIS INTEGRITY CHECKSUMS"
    echo "# Generated: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "# These checksums protect critical system files"
    echo ""
    for file in "${CRITICAL_FILES[@]}"; do
      if [ -f "$file" ]; then
        sha256sum "$file"
      else
        echo "WARNING: File not found: $file" >&2
      fi
    done
  } > "$CHECKSUMS_FILE"
  echo -e "${COLOR_GREEN}✓ Checksums created at: $CHECKSUMS_FILE${COLOR_NC}"
  echo -e "${COLOR_YELLOW}Files checksummed: ${#CRITICAL_FILES[@]}${COLOR_NC}"
}

# Verificar checksums
verify_checksums() {
  if [ ! -f "$CHECKSUMS_FILE" ]; then
    echo -e "${COLOR_RED}ERROR: Checksum file not found: $CHECKSUMS_FILE${COLOR_NC}"
    echo "Run 'bash ../integrity_check.sh create' first"
    return 1
  fi

  echo -e "${COLOR_GREEN}Verifying file integrity...${COLOR_NC}"

  local violations=0
  local verified=0

  while IFS='  ' read -r checksum file; do
    # Skip comments and empty lines
    [[ "$checksum" =~ ^# ]] && continue
    [ -z "$checksum" ] && continue

    if [ -f "$file" ]; then
      local current_checksum=$(sha256sum "$file" | awk '{print $1}')
      if [ "$checksum" = "$current_checksum" ]; then
        echo -e "${COLOR_GREEN}✓ $file${COLOR_NC}"
        ((verified++))
      else
        echo -e "${COLOR_RED}✗ INTEGRITY VIOLATION: $file${COLOR_NC}"
        echo "  Expected: $checksum"
        echo "  Got:      $current_checksum"
        ((violations++))
      fi
    else
      echo -e "${COLOR_YELLOW}⚠ File not found: $file${COLOR_NC}"
    fi
  done < "$CHECKSUMS_FILE"

  echo ""
  echo "Verified: $verified | Violations: $violations"

  if [ $violations -gt 0 ]; then
    echo -e "${COLOR_RED}❌ INTEGRITY CHECK FAILED${COLOR_NC}"
    return 1
  else
    echo -e "${COLOR_GREEN}✅ All files verified successfully${COLOR_NC}"
    return 0
  fi
}

# Generar reporte de integridad
report_integrity() {
  echo "════════════════════════════════════════════════════════════════"
  echo "OSIRIS INTEGRITY REPORT"
  echo "════════════════════════════════════════════════════════════════"
  echo ""
  echo "Generated: $(date '+%Y-%m-%d %H:%M:%S')"
  echo "Git Status: $(git status --short | wc -l) changes"
  echo "Last Commit: $(git log -1 --pretty=format:'%h - %s' 2>/dev/null || echo 'N/A')"
  echo ""

  if [ -f "$CHECKSUMS_FILE" ]; then
    echo "Checksum Status:"
    if verify_checksums > /dev/null 2>&1; then
      echo "  ✓ All critical files intact"
    else
      echo "  ✗ Some files have been modified"
    fi
  else
    echo "Checksum Status: Not initialized"
  fi

  echo ""
  echo "File Permissions:"
  ls -la RULES ../BRAIN.sh ../BITACORA.md 2>/dev/null | awk '{print $1, $NF}'

  echo ""
  echo "Git History (last 5):"
  git log --oneline -5 2>/dev/null || echo "No git history"

  echo ""
  echo "════════════════════════════════════════════════════════════════"
}

# Main
case "$1" in
  create)
    create_checksums
    ;;
  verify)
    verify_checksums
    ;;
  report)
    report_integrity
    ;;
  *)
    echo "OSIRIS Integrity Check System"
    echo ""
    echo "Usage: bash ../integrity_check.sh {create|verify|report}"
    echo ""
    echo "Commands:"
    echo "  create    Create checksums of critical files"
    echo "  verify    Verify current checksums (detects tampering)"
    echo "  report    Generate full integrity report"
    echo ""
    exit 1
    ;;
esac
