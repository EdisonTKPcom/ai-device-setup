#!/bin/bash
# Windows WSL2: System Check Script
# Verifies WSL2 configuration and hardware access

set -e

echo "=== WSL2 System Check ==="
echo ""

# Check if running in WSL
if ! grep -iq microsoft /proc/version 2>/dev/null; then
    echo "❌ Error: This script should be run inside WSL2."
    exit 1
fi

# WSL version detection
echo "WSL Environment:"
if [ -f /proc/sys/fs/binfmt_misc/WSLInterop ]; then
    echo "  ✅ WSL Interop enabled"
fi

# Check WSL version (WSL2 vs WSL1)
if [ -d /run/WSL ]; then
    echo "  ✅ Running WSL2"
else
    echo "  ⚠️  May be running WSL1 (WSL2 recommended for AI workloads)"
fi

# Distribution info
echo ""
echo "Distribution Info:"
if [ -f /etc/os-release ]; then
    source /etc/os-release
    echo "  Name: $PRETTY_NAME"
    echo "  ID: $ID"
fi
echo ""

# Kernel version
echo "Kernel: $(uname -r)"
echo ""

# Check memory (allocated to WSL)
echo "Memory (allocated to WSL):"
free -h | grep -E "Mem:|Swap:"
echo ""
echo "Note: WSL memory can be configured in ~/.wslconfig on Windows"

# CPU info
echo ""
echo "CPU Info:"
lscpu | grep -E "Model name|CPU\(s\):" | head -2
echo ""

# Check for NVIDIA GPU
echo "GPU Information:"
if command -v nvidia-smi &>/dev/null; then
    if nvidia-smi &>/dev/null; then
        echo "✅ NVIDIA GPU accessible in WSL2:"
        nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader
    else
        echo "⚠️  nvidia-smi installed but GPU not accessible"
        echo "   Ensure Windows NVIDIA driver supports WSL2"
    fi
else
    echo "❌ nvidia-smi not found"
    echo "   For GPU support in WSL2:"
    echo "   1. Install NVIDIA driver on Windows (525+ recommended)"
    echo "   2. CUDA Toolkit will work automatically in WSL2"
fi
echo ""

# Check CUDA
echo "CUDA:"
if command -v nvcc &>/dev/null; then
    echo "✅ CUDA compiler: $(nvcc --version | grep release)"
else
    echo "⚠️  nvcc not in PATH (install CUDA toolkit in WSL2 if needed)"
fi
echo ""

# Check Windows interop
echo "Windows Integration:"
if command -v explorer.exe &>/dev/null; then
    echo "  ✅ Windows commands accessible"
else
    echo "  ⚠️  Windows commands not accessible"
fi

if [ -d /mnt/c ]; then
    echo "  ✅ C: drive mounted at /mnt/c"
else
    echo "  ⚠️  C: drive not mounted"
fi
echo ""

# Check essential tools
echo "Essential Tools:"
for cmd in git curl wget gcc g++ make cmake; do
    if command -v "$cmd" &>/dev/null; then
        echo "  ✅ $cmd: available"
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
echo ""

# Check for conda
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
        if docker info 2>/dev/null | grep -q "nvidia"; then
            echo "  ✅ NVIDIA Docker runtime available"
        fi
    else
        echo "  ⚠️  Docker is installed but not accessible"
        echo "      Ensure Docker Desktop WSL2 integration is enabled"
    fi
else
    echo "  ❌ Docker not installed"
    echo "      Install Docker Desktop for Windows with WSL2 backend"
fi
echo ""

# Disk space
echo "Disk Space:"
df -h / | tail -1 | awk '{print "  WSL Root: Available " $4 " of " $2}'
df -h /mnt/c 2>/dev/null | tail -1 | awk '{print "  Windows C: Available " $4 " of " $2}' || true
echo ""

# Network
echo "Network:"
ip addr show eth0 2>/dev/null | grep "inet " | awk '{print "  IP: " $2}'
echo ""

echo "=== System Check Complete ==="
echo ""
echo "Recommendations:"
echo "  - Store AI models and data on Linux filesystem (not /mnt/c) for better performance"
echo "  - Configure ~/.wslconfig to allocate more memory if needed"
echo "  - Use Docker Desktop with WSL2 backend for containers"
