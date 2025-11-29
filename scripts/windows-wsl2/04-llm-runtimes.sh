#!/bin/bash
# WSL2: Local LLM Runtime Setup
# Install and configure tools for running LLMs locally in WSL2

set -e

echo "=== Local LLM Runtime Setup for WSL2 ==="
echo ""

# Check for GPU access
HAS_GPU=false
if command -v nvidia-smi &>/dev/null && nvidia-smi &>/dev/null; then
    HAS_GPU=true
    echo "✅ NVIDIA GPU accessible in WSL2"
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
fi
echo ""

# Install Ollama
echo "=== Ollama ==="
echo "Ollama provides easy local LLM deployment with GPU support."
echo ""

if command -v ollama &>/dev/null; then
    echo "✅ Ollama is already installed"
    ollama --version 2>/dev/null || true
else
    read -p "Install Ollama? [Y/n] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        echo "Installing Ollama..."
        curl -fsSL https://ollama.com/install.sh | sh
        echo "✅ Ollama installed"
    fi
fi

# Start Ollama service
if command -v ollama &>/dev/null; then
    echo ""
    echo "Starting Ollama service..."
    
    # In WSL2, run as a background process
    ollama serve &>/dev/null &
    sleep 3
    
    echo ""
    echo "Recommended models for WSL2:"
    if [[ "$HAS_GPU" == "true" ]]; then
        echo "  With GPU:"
        echo "    - llama3.2:3b       (3B params, fast)"
        echo "    - llama3.1:8b       (8B params, quality)"
        echo "    - codellama:7b      (7B params, code)"
        echo "    - deepseek-coder:6.7b (code generation)"
    else
        echo "  CPU only (expect slower speeds):"
        echo "    - llama3.2:1b       (1B params, fastest)"
        echo "    - phi3:mini         (3.8B params)"
        echo "    - qwen2:0.5b        (0.5B params, very fast)"
    fi
    
    echo ""
    read -p "Pull llama3.2:3b now? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        ollama pull llama3.2:3b
    fi
fi

# Install llama.cpp
echo ""
echo "=== llama.cpp ==="
echo "llama.cpp provides efficient CPU/GPU inference for GGUF models."
echo ""

if command -v llama-cli &>/dev/null; then
    echo "✅ llama.cpp is already installed"
else
    read -p "Build and install llama.cpp? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Install build dependencies
        sudo apt-get update
        sudo apt-get install -y build-essential cmake
        
        echo "Building llama.cpp..."
        
        LLAMA_DIR="/tmp/llama.cpp"
        rm -rf "$LLAMA_DIR"
        git clone https://github.com/ggerganov/llama.cpp "$LLAMA_DIR"
        cd "$LLAMA_DIR"
        
        if [[ "$HAS_GPU" == "true" ]]; then
            echo "Building with CUDA support..."
            # Install CUDA toolkit in WSL2 if needed
            if ! command -v nvcc &>/dev/null; then
                echo "Installing CUDA toolkit..."
                sudo apt-get install -y nvidia-cuda-toolkit
            fi
            cmake -B build -DGGML_CUDA=ON
        else
            echo "Building for CPU only..."
            cmake -B build
        fi
        
        cmake --build build --config Release -j$(nproc)
        
        # Install to local bin - llama.cpp output location varies by version
        mkdir -p "$HOME/.local/bin"
        if [ -d "build/bin" ]; then
            cp build/bin/llama-* "$HOME/.local/bin/" 2>/dev/null || true
        elif [ -d "build" ]; then
            cp build/llama-* "$HOME/.local/bin/" 2>/dev/null || true
        fi
        
        # Verify installation
        if ls "$HOME/.local/bin/llama-"* &>/dev/null; then
            echo "✅ llama.cpp installed to ~/.local/bin"
        else
            echo "⚠️  llama.cpp build succeeded but binaries not found in expected locations"
        fi
        echo "Add to PATH: export PATH=\"\$HOME/.local/bin:\$PATH\""
        
        cd - >/dev/null
    fi
fi

# Install Python LLM libraries
echo ""
echo "=== Python LLM Libraries ==="
read -p "Install Python LLM libraries (langchain, llama-index, etc.)? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    pip install \
        langchain \
        langchain-community \
        llama-index \
        openai \
        anthropic \
        chromadb \
        sentence-transformers \
        ollama
    
    echo "✅ Python LLM libraries installed"
fi

# LM Studio info
echo ""
echo "=== LM Studio (Windows GUI) ==="
echo "For a GUI experience, install LM Studio on Windows:"
echo "  https://lmstudio.ai"
echo ""
echo "LM Studio runs on Windows and models are accessible from WSL2 via API."
echo ""

# Create test script
TEST_SCRIPT="/tmp/test-llm-wsl2.py"
cat > "$TEST_SCRIPT" << 'EOF'
#!/usr/bin/env python3
"""Test LLM setup in WSL2."""

import subprocess
import sys

def check_gpu():
    """Check for GPU availability."""
    print("=== GPU Check ===")
    
    try:
        import torch
        print(f"PyTorch: {torch.__version__}")
        print(f"CUDA available: {torch.cuda.is_available()}")
        if torch.cuda.is_available():
            print(f"GPU: {torch.cuda.get_device_name(0)}")
    except ImportError:
        print("PyTorch not installed")
    
    print()

def check_ollama():
    """Check Ollama installation."""
    print("=== Ollama Check ===")
    
    try:
        import ollama
        models = ollama.list()
        print(f"Ollama models: {len(models.get('models', []))}")
        for model in models.get('models', [])[:5]:
            print(f"  - {model['name']}")
    except ImportError:
        print("ollama package not installed")
    except Exception as e:
        print(f"Ollama not running: {e}")
    
    print()

def main():
    check_gpu()
    check_ollama()
    print("=== Check Complete ===")

if __name__ == "__main__":
    main()
EOF

echo "Test script created at: $TEST_SCRIPT"
echo "Run it with: python $TEST_SCRIPT"

echo ""
echo "=== LLM Runtime Setup Complete ==="
echo ""
echo "Quick start with Ollama:"
echo "  ollama serve                      # Start (runs in background)"
echo "  ollama run llama3.2:3b            # Interactive chat"
echo ""
echo "API access (from Windows or WSL2):"
echo "  curl http://localhost:11434/api/generate -d '{\"model\": \"llama3.2:3b\", \"prompt\": \"Hello\"}'"
echo ""
echo "WSL2 Tips:"
echo "  - Ollama API is accessible from Windows at localhost:11434"
echo "  - Store models on Linux filesystem for better performance"
echo "  - GPU memory is shared with Windows apps"
