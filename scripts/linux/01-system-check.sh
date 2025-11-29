#!/bin/bash
# Linux System Check Script
# Verifies hardware and software prerequisites for AI development

set -e

echo "=== Linux System Check ==="
echo ""

# Check if running on Linux
if [[ "$(uname)" != "Linux" ]]; then
    echo "❌ Error: This script is intended for Linux only."
    exit 1
fi

# Distribution info
echo "Distribution Info:"
if [ -f /etc/os-release ]; then
    source /etc/os-release
    echo "  Name: $PRETTY_NAME"
    echo "  ID: $ID"
    echo "  Version: $VERSION_ID"
else
    uname -a
fi
echo ""

# Kernel version
echo "Kernel: $(uname -r)"
echo ""

# Check architecture
ARCH=$(uname -m)
echo "Architecture: $ARCH"
echo ""

# Check available memory
echo "Memory:"
free -h | grep -E "Mem:|Swap:"
echo ""

# Check CPU info
echo "CPU Info:"
lscpu | grep -E "Model name|CPU\(s\)|Thread|Core|Socket" | head -6
echo ""

# Check for NVIDIA GPU
echo "GPU Information:"
if command -v nvidia-smi &>/dev/null; then
    echo "✅ NVIDIA GPU detected:"
    nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader 2>/dev/null || \
    nvidia-smi -L 2>/dev/null || \
    echo "  (nvidia-smi available but GPU info unavailable)"
elif command -v lspci &>/dev/null; then
    GPU_INFO=$(lspci | grep -i "vga\|3d\|display" || true)
    if echo "$GPU_INFO" | grep -iq nvidia; then
        echo "⚠️  NVIDIA GPU detected but drivers not installed:"
        echo "$GPU_INFO" | grep -i nvidia
    elif echo "$GPU_INFO" | grep -iq amd; then
        echo "AMD GPU detected:"
        echo "$GPU_INFO" | grep -i amd
    elif echo "$GPU_INFO" | grep -iq intel; then
        echo "Intel GPU detected:"
        echo "$GPU_INFO" | grep -i intel
    else
        echo "$GPU_INFO"
    fi
else
    echo "Could not detect GPU (lspci not available)"
fi
echo ""

# Check CUDA
echo "CUDA:"
if command -v nvcc &>/dev/null; then
    echo "✅ CUDA compiler: $(nvcc --version | grep release)"
elif [ -d /usr/local/cuda ]; then
    echo "⚠️  CUDA directory exists but nvcc not in PATH"
    echo "   Add to PATH: export PATH=/usr/local/cuda/bin:\$PATH"
else
    echo "❌ CUDA not found"
fi
echo ""

# Check for essential tools
echo "Essential Tools:"
for cmd in git curl wget gcc g++ make cmake; do
    if command -v "$cmd" &>/dev/null; then
        echo "  ✅ $cmd: $(${cmd} --version 2>&1 | head -1)"
    else
        echo "  ❌ $cmd: not installed"
    fi
done
echo ""

# Check for Python
echo "Python:"
if command -v python3 &>/dev/null; then
    echo "  ✅ python3: $(python3 --version)"
else
    echo "  ❌ python3 not found"
fi

if command -v pip3 &>/dev/null; then
    echo "  ✅ pip3: $(pip3 --version 2>&1 | head -1)"
else
    echo "  ⚠️  pip3 not found"
fi
echo ""

# Check for conda/mamba
echo "Conda/Mamba:"
if command -v conda &>/dev/null; then
    echo "  ✅ conda: $(conda --version)"
elif command -v mamba &>/dev/null; then
    echo "  ✅ mamba: $(mamba --version | head -1)"
else
    echo "  ⚠️  Neither conda nor mamba found"
fi
echo ""

# Check for Docker
echo "Docker:"
if command -v docker &>/dev/null; then
    if docker info &>/dev/null 2>&1; then
        echo "  ✅ Docker is running: $(docker --version)"
    else
        echo "  ⚠️  Docker is installed but not running or requires sudo"
    fi
else
    echo "  ❌ Docker not installed"
fi

# Check for NVIDIA Container Toolkit
if command -v nvidia-container-cli &>/dev/null; then
    echo "  ✅ NVIDIA Container Toolkit installed"
else
    echo "  ⚠️  NVIDIA Container Toolkit not found (needed for GPU containers)"
fi
echo ""

# Check disk space
echo "Disk Space:"
df -h / | tail -1 | awk '{print "  Root: Available " $4 " of " $2}'
if [ -d /home ]; then
    df -h /home 2>/dev/null | tail -1 | awk '{print "  Home: Available " $4 " of " $2}'
fi
echo ""

echo "=== System Check Complete ==="
