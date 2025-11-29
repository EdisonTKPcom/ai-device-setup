#!/bin/bash
# Linux: Local LLM Runtime Setup
# Install and configure tools for running LLMs locally with GPU support

set -e

echo "=== Local LLM Runtime Setup for Linux ==="
echo ""

# Check for NVIDIA GPU
HAS_NVIDIA=false
if command -v nvidia-smi &>/dev/null && nvidia-smi &>/dev/null; then
    HAS_NVIDIA=true
    echo "✅ NVIDIA GPU detected"
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
fi

echo ""

# Install Ollama
echo "=== Ollama ==="
echo "Ollama provides easy local LLM deployment with GPU acceleration."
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
    
    # Check if systemd service exists
    if systemctl list-unit-files | grep -q ollama; then
        sudo systemctl start ollama 2>/dev/null || ollama serve &>/dev/null &
    else
        ollama serve &>/dev/null &
    fi
    sleep 3
    
    echo ""
    echo "Recommended models:"
    echo "  - llama3.2:3b       (3B params, fast, good balance)"
    echo "  - llama3.2:1b       (1B params, fastest)"
    echo "  - codellama:7b      (7B params, code generation)"
    echo "  - mistral:7b        (7B params, general purpose)"
    echo "  - deepseek-coder:6.7b (6.7B params, excellent for code)"
    echo ""
    
    if [[ "$HAS_NVIDIA" == "true" ]]; then
        echo "With NVIDIA GPU, you can run larger models:"
        echo "  - llama3.1:8b       (8B params, high quality)"
        echo "  - codellama:13b     (13B params, better code)"
        echo "  - mixtral:8x7b      (47B params, needs 32GB+ VRAM)"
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
        echo "Building llama.cpp..."
        
        LLAMA_DIR="/tmp/llama.cpp"
        rm -rf "$LLAMA_DIR"
        git clone https://github.com/ggerganov/llama.cpp "$LLAMA_DIR"
        cd "$LLAMA_DIR"
        
        if [[ "$HAS_NVIDIA" == "true" ]]; then
            echo "Building with CUDA support..."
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

# Install vLLM (for production serving)
echo ""
echo "=== vLLM ==="
echo "vLLM provides high-throughput LLM serving with PagedAttention."
echo ""

if [[ "$HAS_NVIDIA" == "true" ]]; then
    read -p "Install vLLM? (requires NVIDIA GPU) [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        pip install vllm
        echo "✅ vLLM installed"
        echo ""
        echo "Usage: python -m vllm.entrypoints.openai.api_server --model meta-llama/Llama-2-7b-hf"
    fi
else
    echo "vLLM requires NVIDIA GPU. Skipping."
fi

# Install text-generation-inference (alternative to vLLM)
echo ""
echo "=== Text Generation Inference (TGI) ==="
echo "TGI is Hugging Face's production-ready LLM serving solution."
echo ""

if command -v docker &>/dev/null && [[ "$HAS_NVIDIA" == "true" ]]; then
    echo "To run TGI with Docker:"
    echo "  docker run --gpus all -p 8080:80 \\"
    echo "    -v \$HOME/.cache/huggingface:/data \\"
    echo "    ghcr.io/huggingface/text-generation-inference:latest \\"
    echo "    --model-id meta-llama/Llama-2-7b-hf"
else
    echo "TGI requires Docker and NVIDIA GPU."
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

# Create test script
TEST_SCRIPT="/tmp/test-llm-setup.py"
cat > "$TEST_SCRIPT" << 'EOF'
#!/usr/bin/env python3
"""Test LLM setup and GPU availability."""

import subprocess
import sys

def check_gpu():
    """Check for GPU availability."""
    print("=== GPU Check ===")
    
    # Check PyTorch CUDA
    try:
        import torch
        print(f"PyTorch: {torch.__version__}")
        print(f"CUDA available: {torch.cuda.is_available()}")
        if torch.cuda.is_available():
            print(f"CUDA version: {torch.version.cuda}")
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
        print(f"Ollama models installed: {len(models.get('models', []))}")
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
    print("=== LLM Setup Check Complete ===")

if __name__ == "__main__":
    main()
EOF

echo ""
echo "Test script created at: $TEST_SCRIPT"
echo "Run it with: python $TEST_SCRIPT"

echo ""
echo "=== LLM Runtime Setup Complete ==="
echo ""
echo "Quick start with Ollama:"
echo "  systemctl start ollama            # Start service (if installed as service)"
echo "  ollama serve                      # Start manually"
echo "  ollama run llama3.2:3b            # Interactive chat"
echo ""
echo "API access:"
echo "  curl http://localhost:11434/api/generate -d '{\"model\": \"llama3.2:3b\", \"prompt\": \"Hello\"}'"
