#!/bin/bash
# Common: Environment Verification
# Comprehensive check of AI development environment

set -e

echo "========================================"
echo "   AI Development Environment Check"
echo "========================================"
echo ""

# Platform detection
echo "=== Platform ==="
OS=$(uname -s)
ARCH=$(uname -m)
echo "OS: $OS"
echo "Architecture: $ARCH"

if [[ "$OS" == "Darwin" ]]; then
    echo "Platform: macOS"
    if [[ "$ARCH" == "arm64" ]]; then
        echo "Chip: Apple Silicon"
    else
        echo "Chip: Intel"
    fi
elif grep -iq microsoft /proc/version 2>/dev/null; then
    echo "Platform: WSL2"
elif [[ "$OS" == "Linux" ]]; then
    echo "Platform: Linux"
fi
echo ""

# Memory check
echo "=== Memory ==="
if [[ "$OS" == "Darwin" ]]; then
    sysctl hw.memsize | awk '{printf "RAM: %.1f GB\n", $2/1024/1024/1024}'
else
    free -h | grep Mem | awk '{print "RAM: " $2}'
fi
echo ""

# GPU check
echo "=== GPU ==="
if command -v nvidia-smi &>/dev/null && nvidia-smi &>/dev/null 2>&1; then
    echo "✅ NVIDIA GPU:"
    nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader
elif [[ "$OS" == "Darwin" ]] && [[ "$ARCH" == "arm64" ]]; then
    echo "✅ Apple Silicon GPU (Metal/MPS)"
else
    echo "No dedicated GPU detected"
fi
echo ""

# Python check
echo "=== Python ==="
if command -v python3 &>/dev/null; then
    echo "✅ Python: $(python3 --version)"
    
    # Check key packages
    python3 << 'EOF'
packages = ['numpy', 'torch', 'tensorflow', 'transformers', 'jupyter']
for pkg in packages:
    try:
        m = __import__(pkg)
        v = getattr(m, '__version__', '?')
        print(f"  ✅ {pkg}: {v}")
    except:
        print(f"  ❌ {pkg}: not installed")
EOF
else
    echo "❌ Python3 not found"
fi
echo ""

# Conda check
echo "=== Conda ==="
if command -v conda &>/dev/null; then
    echo "✅ $(conda --version)"
    echo "Active environment: ${CONDA_DEFAULT_ENV:-base}"
else
    echo "❌ Conda not found"
fi
echo ""

# Docker check
echo "=== Docker ==="
if command -v docker &>/dev/null; then
    if docker info &>/dev/null 2>&1; then
        echo "✅ $(docker --version)"
        if docker info 2>/dev/null | grep -qi nvidia; then
            echo "   GPU support: enabled"
        fi
    else
        echo "⚠️  Docker installed but not running"
    fi
else
    echo "❌ Docker not found"
fi
echo ""

# LLM tools check
echo "=== LLM Tools ==="
if command -v ollama &>/dev/null; then
    echo "✅ Ollama installed"
    if curl -s http://localhost:11434/api/tags &>/dev/null; then
        # Get model count from Ollama API
        TAGS_RESPONSE=$(curl -s http://localhost:11434/api/tags)
        MODEL_COUNT=$(echo "$TAGS_RESPONSE" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(len(data.get('models', [])))
except:
    print(0)
" 2>/dev/null)
        echo "   Server running, $MODEL_COUNT models"
    else
        echo "   Server not running"
    fi
else
    echo "❌ Ollama not installed"
fi
echo ""

# Summary
echo "========================================"
echo "          Environment Summary"
echo "========================================"

READY=true

# Check essentials
if ! command -v python3 &>/dev/null; then
    echo "❌ Python3 required"
    READY=false
fi

if ! python3 -c "import torch" 2>/dev/null; then
    echo "⚠️  PyTorch not installed (recommended)"
fi

if ! command -v conda &>/dev/null; then
    echo "⚠️  Conda not installed (recommended)"
fi

if ! command -v docker &>/dev/null; then
    echo "⚠️  Docker not installed (recommended)"
fi

if ! command -v ollama &>/dev/null; then
    echo "⚠️  Ollama not installed (recommended for local LLMs)"
fi

echo ""
if [[ "$READY" == "true" ]]; then
    echo "✅ Environment is ready for AI development!"
else
    echo "❌ Some essential components are missing"
fi
echo ""
