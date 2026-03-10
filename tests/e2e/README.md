# E2E Smoke Tests for Forgebot Error Handling

This directory contains end-to-end smoke tests to verify forgebot's error handling capabilities when working with shell configuration files.

## Overview

The smoke test suite validates that forgebot appropriately handles various error scenarios including:

- **File Operation Errors**: Missing files, permission issues, empty files
- **Syntax Errors**: Malformed shell syntax, unclosed quotes/braces
- **Command Execution Errors**: Undefined commands, missing dependencies
- **Configuration Parsing**: Invalid variable names, malformed exports
- **Error Propagation**: Ensuring errors propagate correctly through the system
- **Graceful Degradation**: Optional features failing gracefully

## Running the Tests

### Prerequisites

- Bash shell (version 4.0+)
- Zsh shell (for syntax validation)

### Run All Tests

```bash
cd tests/e2e
./smoke_test.sh
```

### Run Individual Test Suites

You can source the test file and run specific suites:

```bash
source ./smoke_test.sh
test_file_operation_errors
test_syntax_errors
```

## Test Structure

```
tests/e2e/
├── smoke_test.sh      # Main test runner
├── mocks/             # Mock files for testing
└── README.md          # This file
```

## Test Scenarios

### File Operation Errors

1. Missing file handling
2. Permission denied (no read access)
3. Empty file handling
4. Binary file handling

### Syntax Errors

5. Unclosed quotes
6. Unclosed braces
7. Invalid commands in functions

### Command Execution Errors

8. Undefined commands
9. Commands with missing dependencies
10. Invalid alias expansions

### Configuration Parsing

11. Malformed export statements
12. Invalid variable names

### Error Propagation

13. Errors in sourced files
14. Errors in function execution

### Graceful Degradation

15. Optional features with missing dependencies
16. Conditional execution with errors

## Exit Codes

- `0`: All tests passed
- `1`: One or more tests failed

## Output Format

Tests output colored results:
- **Green**: PASS
- **Red**: FAIL

Example output:
```
Testing: Missing file should cause error... PASS
Testing: Unclosed quote should cause syntax error... PASS
```

## Continuous Integration

To integrate with CI/CD:

```yaml
# Example GitHub Actions workflow
name: E2E Smoke Tests
on: [push, pull_request]
jobs:
  smoke-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run E2E smoke tests
        run: ./tests/e2e/smoke_test.sh
```

## Adding New Tests

1. Add test function to `smoke_test.sh`
2. Use provided assertion functions:
   - `assert_success`: Command should succeed
   - `assert_failure`: Command should fail
   - `assert_file_exists`: File should exist
   - `assert_error_message`: Check error message content
3. Call your test function from `main()`

## Troubleshooting

### Tests failing on macOS

Some tests use features specific to GNU tools. Install GNU coreutils:
```bash
brew install coreutils
```

### Permission denied errors

Ensure the test script is executable:
```bash
chmod +x tests/e2e/smoke_test.sh
```

## Contributing

When adding new error handling scenarios:
1. Document the scenario in this README
2. Add corresponding test case
3. Update the test count in the summary
