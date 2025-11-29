#!/bin/bash
# Common: Docker Sanity Test
# Verify Docker installation and GPU passthrough

set -e

echo "=== Docker Sanity Test ==="
echo ""

# Check Docker installation
if ! command -v docker &>/dev/null; then
    echo "❌ Docker is not installed"
    exit 1
fi

echo "Docker version:"
docker --version
echo ""

# Check if Docker daemon is running
if ! docker info &>/dev/null 2>&1; then
    echo "❌ Docker daemon is not running"
    echo "   Start with: sudo systemctl start docker (Linux)"
    echo "   Or start Docker Desktop (Mac/Windows)"
    exit 1
fi

echo "✅ Docker daemon is running"
echo ""

# Basic container test
echo "=== Container Test ==="
echo "Running hello-world container..."
if docker run --rm hello-world 2>/dev/null | grep -q "Hello from Docker"; then
    echo "✅ Basic container test passed"
else
    echo "❌ Basic container test failed"
    exit 1
fi
echo ""

# Check for NVIDIA GPU support
echo "=== GPU Support Test ==="
if command -v nvidia-smi &>/dev/null; then
    echo "NVIDIA GPU detected on host"
    
    if docker info 2>/dev/null | grep -qi nvidia; then
        echo "NVIDIA runtime configured in Docker"
        
        echo ""
        echo "Testing GPU access in container..."
        if docker run --rm --gpus all nvidia/cuda:12.0-base nvidia-smi 2>/dev/null; then
            echo ""
            echo "✅ GPU passthrough is working!"
        else
            echo "❌ GPU passthrough failed"
            echo "   Install NVIDIA Container Toolkit"
        fi
    else
        echo "⚠️  NVIDIA runtime not configured"
        echo "   Install NVIDIA Container Toolkit for GPU support"
    fi
else
    echo "No NVIDIA GPU detected (or drivers not installed)"
    
    # Check for Apple Silicon (MPS is not available in Docker)
    if [[ "$(uname)" == "Darwin" ]] && [[ "$(uname -m)" == "arm64" ]]; then
        echo "Note: Apple Silicon GPU (MPS) is not available in Docker containers"
    fi
fi
echo ""

# Network test
echo "=== Network Test ==="
echo "Testing container networking..."
if docker run --rm alpine ping -c 1 8.8.8.8 &>/dev/null; then
    echo "✅ Container can access internet"
else
    echo "⚠️  Container network connectivity issues"
fi
echo ""

# Volume test
echo "=== Volume Test ==="
echo "Testing volume mounts..."
TEST_DIR=$(mktemp -d)
echo "test" > "$TEST_DIR/test.txt"
if docker run --rm -v "$TEST_DIR:/data" alpine cat /data/test.txt 2>/dev/null | grep -q "test"; then
    echo "✅ Volume mounts working"
else
    echo "⚠️  Volume mount issues"
fi
rm -rf "$TEST_DIR"
echo ""

# Performance test
echo "=== Quick Performance Test ==="
echo "Running simple benchmark..."

START=$(python3 -c "import time; print(time.time())")
docker run --rm python:3.11-slim python -c "
import time
start = time.time()
sum(i*i for i in range(1000000))
print(f'Computation time: {(time.time()-start)*1000:.1f}ms')
" 2>/dev/null
END=$(python3 -c "import time; print(time.time())")
TOTAL=$(python3 -c "print(f'{($END - $START):.2f}')")
echo "Total container execution time: ${TOTAL}s"
echo ""

echo "=== Docker Sanity Test Complete ==="
