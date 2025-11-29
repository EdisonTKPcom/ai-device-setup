#!/bin/bash
# Test that all scripts have correct shebang and are syntactically valid

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILED=0
PASSED=0

echo "=== Script Validation Tests ==="
echo ""

# Test bash scripts
echo "Checking bash scripts..."
for script in $(find "$SCRIPT_DIR/scripts" -name "*.sh" -type f | sort); do
    name=$(basename "$script")
    
    # Check shebang
    if ! head -1 "$script" | grep -q "^#!/bin/bash"; then
        echo "  ❌ $name: missing or incorrect shebang"
        FAILED=$((FAILED + 1))
        continue
    fi
    
    # Syntax check
    if ! bash -n "$script" 2>/dev/null; then
        echo "  ❌ $name: syntax error"
        FAILED=$((FAILED + 1))
        continue
    fi
    
    # Check executable would work (but don't actually run)
    echo "  ✅ $name"
    PASSED=$((PASSED + 1))
done

echo ""

# Test PowerShell script (syntax only)
echo "Checking PowerShell scripts..."
for script in $(find "$SCRIPT_DIR/scripts" -name "*.ps1" -type f | sort); do
    name=$(basename "$script")
    
    # Basic syntax check - just verify it's not empty and has content
    if [ ! -s "$script" ]; then
        echo "  ❌ $name: empty file"
        FAILED=$((FAILED + 1))
        continue
    fi
    
    echo "  ✅ $name (content check only)"
    PASSED=$((PASSED + 1))
done

echo ""
echo "=== Results ==="
echo "Passed: $PASSED"
echo "Failed: $FAILED"

if [ $FAILED -gt 0 ]; then
    exit 1
fi

echo ""
echo "All script validation tests passed!"
