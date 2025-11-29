#!/bin/bash
# Mac: Local LLM Runtime Setup
# Install and configure tools for running LLMs locally on Apple Silicon

set -e

echo "=== Local LLM Runtime Setup for Mac ==="
echo ""

ARCH=$(uname -m)
if [[ "$ARCH" != "arm64" ]]; then
    echo "⚠️  This script is optimized for Apple Silicon (arm64)."
    echo "    Some features may not work on Intel Macs."
fi

# Install Ollama (primary recommendation for Mac)
echo ""
echo "=== Ollama ==="
echo "Ollama is the recommended way to run LLMs locally on Mac."
echo "It has excellent Metal GPU support and easy model management."
echo ""

if command -v ollama &>/dev/null; then
    echo "✅ Ollama is already installed"
    ollama --version
else
    read -p "Install Ollama? [Y/n] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        if command -v brew &>/dev/null; then
            brew install ollama
        else
            curl -fsSL https://ollama.com/install.sh | sh
        fi
        echo "✅ Ollama installed"
    fi
fi

# Start Ollama service
if command -v ollama &>/dev/null; then
    echo ""
    echo "Starting Ollama service..."
    ollama serve &>/dev/null &
    sleep 2
    
    # Pull some recommended models
    echo ""
    echo "Recommended models for getting started:"
    echo "  - llama3.2:3b       (3B params, fast, good quality)"
    echo "  - llama3.2:1b       (1B params, fastest, basic tasks)"
    echo "  - codellama:7b      (7B params, code generation)"
    echo "  - mistral:7b        (7B params, general purpose)"
    echo "  - phi3:mini         (3.8B params, Microsoft's efficient model)"
    echo ""
    
    read -p "Pull llama3.2:3b now? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        ollama pull llama3.2:3b
    fi
fi

# Install llama.cpp (for advanced users)
echo ""
echo "=== llama.cpp ==="
echo "llama.cpp provides lower-level control and GGUF model support."
echo ""

if command -v brew &>/dev/null; then
    read -p "Install llama.cpp via Homebrew? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        brew install llama.cpp
        echo "✅ llama.cpp installed"
        echo ""
        echo "Usage: llama-cli -m /path/to/model.gguf -p 'Hello, world!'"
    fi
fi

# Install LM Studio (optional GUI)
echo ""
echo "=== LM Studio ==="
echo "LM Studio provides a GUI for downloading and running LLMs."
echo "Download from: https://lmstudio.ai"
echo ""

# Install Python LLM libraries
echo ""
echo "=== Python LLM Libraries ==="
read -p "Install Python LLM libraries (langchain, llama-index, etc.)? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    if command -v conda &>/dev/null; then
        echo "Installing in active conda environment..."
    fi
    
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

# Create a test script
TEST_SCRIPT="/tmp/test-ollama.py"
cat > "$TEST_SCRIPT" << 'EOF'
#!/usr/bin/env python3
"""Test Ollama integration from Python."""

import subprocess
import sys

def check_ollama():
    """Check if Ollama is running and test a simple prompt."""
    try:
        # Check if ollama package is available
        import ollama
        
        # List available models
        models = ollama.list()
        print("Available models:")
        for model in models.get('models', []):
            print(f"  - {model['name']}")
        
        if not models.get('models'):
            print("\nNo models installed. Run: ollama pull llama3.2:3b")
            return
        
        # Test with first available model
        model_name = models['models'][0]['name']
        print(f"\nTesting with {model_name}...")
        
        response = ollama.generate(
            model=model_name,
            prompt="Say 'Hello, AI developer!' and nothing else."
        )
        print(f"Response: {response['response']}")
        print("\n✅ Ollama test passed!")
        
    except ImportError:
        print("ollama package not installed. Run: pip install ollama")
    except Exception as e:
        print(f"Error: {e}")
        print("Make sure Ollama is running: ollama serve")

if __name__ == "__main__":
    check_ollama()
EOF

echo ""
echo "Test script created at: $TEST_SCRIPT"
echo "Run it with: python $TEST_SCRIPT"

echo ""
echo "=== LLM Runtime Setup Complete ==="
echo ""
echo "Quick start with Ollama:"
echo "  ollama serve                    # Start the server"
echo "  ollama run llama3.2:3b          # Interactive chat"
echo "  ollama list                     # List installed models"
echo ""
echo "API access (when ollama serve is running):"
echo "  curl http://localhost:11434/api/generate -d '{\"model\": \"llama3.2:3b\", \"prompt\": \"Hello\"}'"
