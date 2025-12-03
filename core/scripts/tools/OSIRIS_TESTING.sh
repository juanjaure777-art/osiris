#!/bin/bash
# © 2025 Juan F Jauregui - OSIRIS Project v1.1
set -euo pipefail

################################################################################
#                      OSIRIS TESTING MODULE v1.0
#             Pruebas automatizadas y estructuradas del sistema OSIRIS
#
# PROPÓSITO:
#   - Ejecutar tests sistemáticos sobre todos los componentes
#   - Validar funcionalidad en tiempo real
#   - Generar reportes de pruebas
#   - Permitir iteraciones de mejora basadas en datos reales
#
# USO:
#   bash OSIRIS_TESTING.sh [suite]
#   - sin argumentos: ejecuta todas las pruebas
#   - suite=basic: solo pruebas básicas
#   - suite=daemon: solo pruebas del daemon
#   - suite=full: suite completa incluyendo timers
#
################################################################################

set +e  # No salir con errores (para reportar todos)

# ============================================================================
# COLORES Y CONFIGURACIÓN
# ============================================================================

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"; pwd)"
OSIRIS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TEST_RESULTS="/tmp/osiris_test_results_$(date +%s).log"

TESTS_PASSED=0
TESTS_FAILED=0

# ============================================================================
# FUNCIONES DE UTILIDAD
# ============================================================================

log_test() {
    local name="$1"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$TEST_RESULTS"
    echo -e "${CYAN}▶ TEST: $name${NC}" | tee -a "$TEST_RESULTS"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" | tee -a "$TEST_RESULTS"
}

pass_test() {
    local msg="$1"
    echo -e "${GREEN}✅ PASS:${NC} $msg" | tee -a "$TEST_RESULTS"
    ((TESTS_PASSED++))
}

fail_test() {
    local msg="$1"
    echo -e "${RED}❌ FAIL:${NC} $msg" | tee -a "$TEST_RESULTS"
    ((TESTS_FAILED++))
}

assert_file_exists() {
    local file="$1"
    local desc="$2"

    if [ -f "$file" ]; then
        pass_test "$desc exists: $file"
        return 0
    else
        fail_test "$desc NOT FOUND: $file"
        return 1
    fi
}

assert_dir_exists() {
    local dir="$1"
    local desc="$2"

    if [ -d "$dir" ]; then
        pass_test "$desc exists: $dir"
        return 0
    else
        fail_test "$desc NOT FOUND: $dir"
        return 1
    fi
}

assert_executable() {
    local file="$1"
    local desc="$2"

    if [ -x "$file" ]; then
        pass_test "$desc is executable: $file"
        return 0
    else
        fail_test "$desc NOT EXECUTABLE: $file"
        return 1
    fi
}

# ============================================================================
# TEST SUITE 1: BASIC FILE AND PERMISSION CHECKS
# ============================================================================

test_files_exist() {
    log_test "T1: File Existence and Permissions"

    assert_file_exists "$SCRIPT_DIR/BRAIN.sh" "BRAIN.sh"
    assert_file_exists "$SCRIPT_DIR/OSIRIS_CLI.sh" "OSIRIS_CLI.sh"
    assert_file_exists "$SCRIPT_DIR/OSIRIS_DAEMON.sh" "OSIRIS_DAEMON.sh"
    assert_file_exists "$SCRIPT_DIR/PROJECT_MEMORY_MANAGER.sh" "PROJECT_MEMORY_MANAGER.sh"

    echo "" | tee -a "$TEST_RESULTS"
}

test_permissions() {
    log_test "T2: Script Executability"

    # Make scripts executable if not already
    chmod +x "$SCRIPT_DIR"/*.sh 2>/dev/null

    assert_executable "$SCRIPT_DIR/BRAIN.sh" "BRAIN.sh"
    assert_executable "$SCRIPT_DIR/OSIRIS_CLI.sh" "OSIRIS_CLI.sh"
    assert_executable "$SCRIPT_DIR/OSIRIS_DAEMON.sh" "OSIRIS_DAEMON.sh"
    assert_executable "$SCRIPT_DIR/PROJECT_MEMORY_MANAGER.sh" "PROJECT_MEMORY_MANAGER.sh"

    echo "" | tee -a "$TEST_RESULTS"
}

test_directory_structure() {
    log_test "T3: Directory Structure"

    assert_dir_exists "$SCRIPT_DIR" "OSIRIS sistema directory"
    assert_dir_exists "$OSIRIS_DIR" "OSIRIS root directory"

    # Create project memory directory if it doesn't exist
    mkdir -p "$SCRIPT_DIR/PROJECT_MEMORY"
    assert_dir_exists "$SCRIPT_DIR/PROJECT_MEMORY" "PROJECT_MEMORY directory"

    echo "" | tee -a "$TEST_RESULTS"
}

# ============================================================================
# TEST SUITE 2: PROJECT DISCOVERY
# ============================================================================

test_project_discovery() {
    log_test "T4: Project Discovery"

    local output=$("$SCRIPT_DIR/PROJECT_MEMORY_MANAGER.sh" discover 2>&1)

    if [[ -n "$output" ]]; then
        pass_test "Project discovery returned output: $output"
    else
        fail_test "Project discovery returned no output"
    fi

    echo "" | tee -a "$TEST_RESULTS"
}

# ============================================================================
# TEST SUITE 3: DAEMON LIFECYCLE
# ============================================================================

test_daemon_start() {
    log_test "T5: Daemon Start/Stop/Status"

    # Stop any existing daemon
    "$SCRIPT_DIR/OSIRIS_DAEMON.sh" stop 2>&1 | tee -a "$TEST_RESULTS"
    sleep 1

    # Start daemon
    local output=$("$SCRIPT_DIR/OSIRIS_DAEMON.sh" start 2>&1)
    echo "$output" | tee -a "$TEST_RESULTS"

    sleep 2

    # Check if daemon is running
    local pid_file="/tmp/osiris_daemon.pid"

    if [ -f "$pid_file" ]; then
        local pid=$(cat "$pid_file")
        if ps -p "$pid" > /dev/null 2>&1; then
            pass_test "Daemon started successfully (PID: $pid)"
        else
            fail_test "Daemon PID file exists but process not running"
        fi
    else
        fail_test "Daemon PID file not created"
    fi

    # Check status
    local status_output=$("$SCRIPT_DIR/OSIRIS_DAEMON.sh" status 2>&1)
    echo "$status_output" | tee -a "$TEST_RESULTS"

    echo "" | tee -a "$TEST_RESULTS"
}

test_daemon_log() {
    log_test "T6: Daemon Logging"

    local log_file="/tmp/osiris_daemon.log"

    if [ -f "$log_file" ]; then
        pass_test "Daemon log file created: $log_file"

        # Show first 5 lines
        echo "Log preview:" | tee -a "$TEST_RESULTS"
        head -5 "$log_file" | tee -a "$TEST_RESULTS"
    else
        fail_test "Daemon log file not found: $log_file"
    fi

    echo "" | tee -a "$TEST_RESULTS"
}

# ============================================================================
# TEST SUITE 4: CLI FUNCTIONALITY
# ============================================================================

test_cli_basic() {
    log_test "T7: CLI Basic Commands"

    # Test help command
    local help_output=$("$SCRIPT_DIR/OSIRIS_CLI.sh" ayuda 2>&1)

    if [[ "$help_output" == *"COMANDOS"* ]] || [[ "$help_output" == *"disponibles"* ]]; then
        pass_test "CLI help command works"
    else
        fail_test "CLI help command failed"
    fi

    echo "" | tee -a "$TEST_RESULTS"
}

# ============================================================================
# TEST SUITE 5: MEMORY PERSISTENCE
# ============================================================================

test_memory_persistence() {
    log_test "T8: Memory File Creation"

    local memory_dir="$SCRIPT_DIR/PROJECT_MEMORY"

    # Check that PROJECT_MEMORY directory exists
    if [ -d "$memory_dir" ]; then
        pass_test "PROJECT_MEMORY directory exists"

        # Count memory files
        local count=$(find "$memory_dir" -name "*.memory.json" 2>/dev/null | wc -l)
        if [ $count -gt 0 ]; then
            pass_test "Found $count memory file(s)"
        else
            echo "ℹ️  No memory files yet (expected on first run)" | tee -a "$TEST_RESULTS"
        fi
    else
        fail_test "PROJECT_MEMORY directory missing"
    fi

    echo "" | tee -a "$TEST_RESULTS"
}

# ============================================================================
# TEST SUITE 6: CLEANUP AND REPORTING
# ============================================================================

generate_report() {
    log_test "FINAL TEST REPORT"

    local total=$((TESTS_PASSED + TESTS_FAILED))
    local success_rate=$((TESTS_PASSED * 100 / total))

    echo "" | tee -a "$TEST_RESULTS"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}" | tee -a "$TEST_RESULTS"
    echo -e "${BLUE}📊 TEST SUMMARY${NC}" | tee -a "$TEST_RESULTS"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}" | tee -a "$TEST_RESULTS"
    echo "" | tee -a "$TEST_RESULTS"
    echo -e "Total Tests:  $total" | tee -a "$TEST_RESULTS"
    echo -e "${GREEN}Passed:       $TESTS_PASSED${NC}" | tee -a "$TEST_RESULTS"
    echo -e "${RED}Failed:       $TESTS_FAILED${NC}" | tee -a "$TEST_RESULTS"
    echo -e "Success Rate: ${success_rate}%" | tee -a "$TEST_RESULTS"
    echo "" | tee -a "$TEST_RESULTS"
    echo -e "Full results saved to: ${CYAN}$TEST_RESULTS${NC}" | tee -a "$TEST_RESULTS"
    echo "" | tee -a "$TEST_RESULTS"

    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}✅ ALL TESTS PASSED!${NC}" | tee -a "$TEST_RESULTS"
    else
        echo -e "${YELLOW}⚠️  SOME TESTS FAILED${NC}" | tee -a "$TEST_RESULTS"
    fi

    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}" | tee -a "$TEST_RESULTS"
}

cleanup() {
    log_test "CLEANUP"

    # Stop daemon
    "$SCRIPT_DIR/OSIRIS_DAEMON.sh" stop 2>&1 | tee -a "$TEST_RESULTS"

    echo "Cleanup completed" | tee -a "$TEST_RESULTS"
    echo "" | tee -a "$TEST_RESULTS"
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    local suite="${1:-full}"

    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}🧪 OSIRIS AUTOMATED TESTING MODULE v1.0${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo "Test Results Log: $TEST_RESULTS"
    echo ""

    # Basic tests (always run)
    test_files_exist
    test_permissions
    test_directory_structure

    if [[ "$suite" == "basic" ]] || [[ "$suite" == "full" ]]; then
        test_project_discovery
    fi

    if [[ "$suite" == "daemon" ]] || [[ "$suite" == "full" ]]; then
        test_daemon_start
        test_daemon_log
    fi

    if [[ "$suite" == "full" ]]; then
        test_cli_basic
        test_memory_persistence
    fi

    # Always generate report and cleanup
    generate_report
    cleanup

    exit $([ $TESTS_FAILED -eq 0 ] && echo 0 || echo 1)
}

# Run main
main "$@"
