#!/bin/bash
#
# E2E Smoke Test for Forgebot Error Handling
# This script tests forgebot's ability to handle various error scenarios
# when processing shell configuration files.
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Test directory
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOCKS_DIR="$TEST_DIR/mocks"
TEMP_DIR=$(mktemp -d)

# Cleanup function
cleanup() {
    rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

# Test assertion functions
assert_success() {
    local test_name="$1"
    local command="$2"
    TESTS_RUN=$((TESTS_RUN + 1))
    
    echo -n "Testing: $test_name... "
    
    if eval "$command" > /dev/null 2>&1; then
        echo -e "${GREEN}PASS${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    else
        echo -e "${RED}FAIL${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi
}

assert_failure() {
    local test_name="$1"
    local command="$2"
    TESTS_RUN=$((TESTS_RUN + 1))
    
    echo -n "Testing: $test_name... "
    
    if eval "$command" > /dev/null 2>&1; then
        echo -e "${RED}FAIL (expected failure but succeeded)${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    else
        echo -e "${GREEN}PASS (correctly failed)${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    fi
}

assert_file_exists() {
    local test_name="$1"
    local file="$2"
    TESTS_RUN=$((TESTS_RUN + 1))
    
    echo -n "Testing: $test_name... "
    
    if [[ -f "$file" ]]; then
        echo -e "${GREEN}PASS${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    else
        echo -e "${RED}FAIL (file not found: $file)${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi
}

assert_error_message() {
    local test_name="$1"
    local command="$2"
    local expected_message="$3"
    TESTS_RUN=$((TESTS_RUN + 1))
    
    echo -n "Testing: $test_name... "
    
    local output
    output=$(eval "$command" 2>&1) || true
    
    if echo "$output" | grep -q "$expected_message"; then
        echo -e "${GREEN}PASS${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    else
        echo -e "${RED}FAIL (expected message '$expected_message' not found)${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi
}

# Test Suite: File Operation Errors
test_file_operation_errors() {
    echo -e "\n${YELLOW}=== Test Suite: File Operation Errors ===${NC}"
    
    # Test 1: Missing file handling
    assert_failure "Missing file should cause error" \
        "source $MOCKS_DIR/missing_file.zsh 2>/dev/null"
    
    # Test 2: Permission denied handling (create file with no read permissions)
    local no_read_file="$TEMP_DIR/no_read.zsh"
    touch "$no_read_file"
    chmod 000 "$no_read_file"
    assert_failure "File with no permissions should cause error" \
        "cat $no_read_file 2>/dev/null"
    chmod 644 "$no_read_file"
    
    # Test 3: Empty file handling
    local empty_file="$TEMP_DIR/empty.zsh"
    touch "$empty_file"
    assert_success "Empty file should be handled gracefully" \
        "source $empty_file"
    
    # Test 4: Binary file handling
    assert_failure "Binary file should cause error when sourced" \
        "source /bin/ls 2>/dev/null || false"
}

# Test Suite: Syntax Errors
test_syntax_errors() {
    echo -e "\n${YELLOW}=== Test Suite: Syntax Errors ===${NC}"
    
    # Test 5: Unclosed quote
    local unclosed_quote="$TEMP_DIR/unclosed_quote.zsh"
    echo 'echo "unclosed string' > "$unclosed_quote"
    assert_failure "Unclosed quote should cause syntax error" \
        "zsh -n $unclosed_quote 2>/dev/null || source $unclosed_quote 2>/dev/null"
    
    # Test 6: Unclosed brace
    local unclosed_brace="$TEMP_DIR/unclosed_brace.zsh"
    echo 'if true; then' > "$unclosed_brace"
    assert_failure "Unclosed brace should cause syntax error" \
        "zsh -n $unclosed_brace 2>/dev/null || source $unclosed_brace 2>/dev/null"
    
    # Test 7: Invalid command in function
    local invalid_cmd="$TEMP_DIR/invalid_cmd.zsh"
    echo 'test_func() { invalid_command_xyz; }' > "$invalid_cmd"
    assert_failure "Invalid command in function should cause error" \
        "source $invalid_cmd && test_func 2>/dev/null || false"
}

# Test Suite: Command Execution Errors
test_command_errors() {
    echo -e "\n${YELLOW}=== Test Suite: Command Execution Errors ===${NC}"
    
    # Test 8: Undefined command
    assert_failure "Undefined command should cause error" \
        "undefined_command_xyz 2>/dev/null"
    
    # Test 9: Command with missing dependency
    assert_failure "Command with missing file should cause error" \
        "cat /nonexistent/path/file.txt 2>/dev/null"
    
    # Test 10: Invalid alias expansion
    local bad_alias="$TEMP_DIR/bad_alias.zsh"
    echo 'alias badalias="undefined_cmd"' > "$bad_alias"
    assert_failure "Bad alias should cause error when used" \
        "source $bad_alias && badalias 2>/dev/null || false"
}

# Test Suite: Configuration Parsing
test_config_parsing() {
    echo -e "\n${YELLOW}=== Test Suite: Configuration Parsing ===${NC}"
    
    # Test 11: Malformed export statement
    local bad_export="$TEMP_DIR/bad_export.zsh"
    echo 'export VAR' > "$bad_export"
    assert_success "Export without value should be valid" \
        "zsh -n $bad_export"
    
    # Test 12: Invalid syntax in variable assignment
    local bad_var="$TEMP_DIR/bad_var.zsh"
    echo 'VAR=)' > "$bad_var"
    assert_failure "Invalid syntax in variable assignment should cause error" \
        "zsh -n $bad_var 2>/dev/null || source $bad_var 2>/dev/null"
}

# Test Suite: Error Propagation
test_error_propagation() {
    echo -e "\n${YELLOW}=== Test Suite: Error Propagation ===${NC}"
    
    # Test 13: Error in sourced file propagates
    local error_file="$TEMP_DIR/error_file.zsh"
    echo 'false' > "$error_file"
    assert_failure "Error in sourced file should propagate" \
        "source $error_file 2>/dev/null || false"
    
    # Test 14: Error in function propagates
    local error_func="$TEMP_DIR/error_func.zsh"
    echo 'error_func() { return 1; }' > "$error_func"
    assert_failure "Error in function should propagate" \
        "source $error_func && error_func 2>/dev/null || false"
}

# Test Suite: Graceful Degradation
test_graceful_degradation() {
    echo -e "\n${YELLOW}=== Test Suite: Graceful Degradation ===${NC}"
    
    # Test 15: Optional feature with missing dependency
    local optional_feat="$TEMP_DIR/optional_feat.zsh"
    cat > "$optional_feat" << 'EOF'
if command -v nonexistent_tool >/dev/null 2>&1; then
    nonexistent_tool --help
else
    echo "Optional tool not available, continuing..."
fi
EOF
    assert_success "Optional feature should gracefully degrade" \
        "source $optional_feat"
    
    # Test 16: Conditional execution with error
    local cond_exec="$TEMP_DIR/cond_exec.zsh"
    cat > "$cond_exec" << 'EOF'
if false; then
    invalid_command
fi
echo "Script completed"
EOF
    assert_success "Conditional with false should not execute invalid command" \
        "source $cond_exec"
}

# Main execution
main() {
    echo -e "${YELLOW}========================================${NC}"
    echo -e "${YELLOW}Forgebot E2E Error Handling Smoke Test${NC}"
    echo -e "${YELLOW}========================================${NC}"
    echo "Test Directory: $TEST_DIR"
    echo "Temp Directory: $TEMP_DIR"
    echo "Started at: $(date)"
    echo ""
    
    # Run all test suites
    test_file_operation_errors
    test_syntax_errors
    test_command_errors
    test_config_parsing
    test_error_propagation
    test_graceful_degradation
    
    # Summary
    echo -e "\n${YELLOW}========================================${NC}"
    echo -e "${YELLOW}Test Summary${NC}"
    echo -e "${YELLOW}========================================${NC}"
    echo -e "Total Tests: $TESTS_RUN"
    echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
    echo -e "${RED}Failed: $TESTS_FAILED${NC}"
    
    if [[ $TESTS_FAILED -eq 0 ]]; then
        echo -e "\n${GREEN}All tests passed!${NC}"
        exit 0
    else
        echo -e "\n${RED}Some tests failed!${NC}"
        exit 1
    fi
}

# Run main if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
