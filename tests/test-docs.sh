#!/bin/bash
# Test that documentation files exist and have content

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILED=0
PASSED=0

echo "=== Documentation Tests ==="
echo ""

# Required documentation files
REQUIRED_DOCS=(
    "README.md"
    "docs/mac-setup.md"
    "docs/linux-setup.md"
    "docs/windows-wsl2-setup.md"
    "docs/version-pin-tips.md"
)

for doc in "${REQUIRED_DOCS[@]}"; do
    path="$SCRIPT_DIR/$doc"
    
    if [ ! -f "$path" ]; then
        echo "  ❌ $doc: file not found"
        FAILED=$((FAILED + 1))
        continue
    fi
    
    # Check file has content (at least 100 bytes)
    size=$(wc -c < "$path")
    if [ "$size" -lt 100 ]; then
        echo "  ❌ $doc: file too small ($size bytes)"
        FAILED=$((FAILED + 1))
        continue
    fi
    
    # Check for common markdown elements
    if ! grep -q "^#" "$path"; then
        echo "  ⚠️  $doc: no markdown headers found"
    fi
    
    echo "  ✅ $doc ($size bytes)"
    PASSED=$((PASSED + 1))
done

echo ""

# Check for broken internal links in README
echo "Checking README links..."
while IFS= read -r link; do
    # Extract path from markdown link
    path=$(echo "$link" | sed 's/.*(\(.*\))/\1/' | sed 's/#.*//')
    
    if [[ "$path" == http* ]]; then
        continue  # Skip external links
    fi
    
    full_path="$SCRIPT_DIR/$path"
    if [ ! -e "$full_path" ]; then
        echo "  ❌ Broken link in README: $path"
        FAILED=$((FAILED + 1))
    fi
done < <(grep -oE '\[.*\]\([^)]+\)' "$SCRIPT_DIR/README.md" 2>/dev/null || true)

echo ""
echo "=== Results ==="
echo "Passed: $PASSED"
echo "Failed: $FAILED"

if [ $FAILED -gt 0 ]; then
    exit 1
fi

echo ""
echo "All documentation tests passed!"
