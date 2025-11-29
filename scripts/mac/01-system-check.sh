#!/bin/bash
# Mac (Apple Silicon) System Check Script
# Verifies hardware and software prerequisites for AI development

set -e

echo "=== Mac (Apple Silicon) System Check ==="
echo ""

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo "❌ Error: This script is intended for macOS only."
    exit 1
fi

# Check architecture
ARCH=$(uname -m)
echo "Architecture: $ARCH"
if [[ "$ARCH" == "arm64" ]]; then
    echo "✅ Running on Apple Silicon"
else
    echo "⚠️  Running on Intel (some features may differ)"
fi

# Check macOS version
echo ""
echo "macOS Version:"
sw_vers
echo ""

# Check for Rosetta 2 (useful for x86 compatibility)
if [[ "$ARCH" == "arm64" ]]; then
    if /usr/bin/pgrep -q oahd; then
        echo "✅ Rosetta 2 is installed and running"
    else
        echo "⚠️  Rosetta 2 may not be installed. Install with: softwareupdate --install-rosetta"
    fi
fi

# Check available memory
echo ""
echo "Memory:"
sysctl hw.memsize | awk '{printf "Total RAM: %.1f GB\n", $2/1024/1024/1024}'

# Check GPU/Neural Engine info
echo ""
echo "GPU Information:"
system_profiler SPDisplaysDataType 2>/dev/null | grep -A 5 "Chipset Model" || echo "Could not retrieve GPU info"

# Check if Metal is available
echo ""
echo "Metal Support:"
if system_profiler SPDisplaysDataType 2>/dev/null | grep -q "Metal"; then
    echo "✅ Metal is supported"
else
    echo "❌ Metal not detected"
fi

# Check Xcode Command Line Tools
echo ""
echo "Xcode Command Line Tools:"
if xcode-select -p &>/dev/null; then
    echo "✅ Installed at: $(xcode-select -p)"
else
    echo "❌ Not installed. Install with: xcode-select --install"
fi

# Check for Homebrew
echo ""
echo "Homebrew:"
if command -v brew &>/dev/null; then
    echo "✅ Installed: $(brew --version | head -1)"
else
    echo "❌ Not installed. Install from https://brew.sh"
fi

# Check for Python
echo ""
echo "Python:"
if command -v python3 &>/dev/null; then
    echo "✅ python3: $(python3 --version)"
else
    echo "❌ python3 not found"
fi

# Check for conda/mamba
echo ""
echo "Conda/Mamba:"
if command -v conda &>/dev/null; then
    echo "✅ conda: $(conda --version)"
elif command -v mamba &>/dev/null; then
    echo "✅ mamba: $(mamba --version | head -1)"
else
    echo "⚠️  Neither conda nor mamba found"
fi

# Check for Docker
echo ""
echo "Docker:"
if command -v docker &>/dev/null; then
    if docker info &>/dev/null; then
        echo "✅ Docker is running: $(docker --version)"
    else
        echo "⚠️  Docker is installed but not running"
    fi
else
    echo "❌ Docker not installed"
fi

# Check disk space
echo ""
echo "Disk Space:"
df -h / | tail -1 | awk '{print "Available: " $4 " of " $2}'

echo ""
echo "=== System Check Complete ==="
