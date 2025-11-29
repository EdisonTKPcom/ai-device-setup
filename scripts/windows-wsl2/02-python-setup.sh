#!/bin/bash
# WSL2: Python/Conda Environment Setup for AI Development
# Optimized for NVIDIA GPU passthrough in WSL2

set -e

echo "=== Python/Conda Setup for WSL2 ==="
echo ""

# Check if running in WSL
if ! grep -iq microsoft /proc/version 2>/dev/null; then
    echo "⚠️  This script is designed for WSL2 but should work on native Linux too."
fi

ARCH=$(uname -m)

# Determine installer
case $ARCH in
    x86_64)
        CONDA_INSTALLER="Miniforge3-Linux-x86_64.sh"
        ;;
    aarch64|arm64)
        CONDA_INSTALLER="Miniforge3-Linux-aarch64.sh"
        ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

CONDA_URL="https://github.com/conda-forge/miniforge/releases/latest/download/$CONDA_INSTALLER"

# Check if conda is already installed
if command -v conda &>/dev/null; then
    echo "✅ Conda already installed: $(conda --version)"
    echo "Updating conda..."
    conda update -n base -c conda-forge conda -y
else
    echo "Installing Miniforge..."
    curl -L -o "/tmp/$CONDA_INSTALLER" "$CONDA_URL"
    bash "/tmp/$CONDA_INSTALLER" -b -p "$HOME/miniforge3"
    rm "/tmp/$CONDA_INSTALLER"
    
    # Initialize conda
    source "$HOME/miniforge3/bin/activate"
    conda init bash zsh 2>/dev/null || true
    
    echo "✅ Miniforge installed"
fi

# Source conda
if [ -f "$HOME/miniforge3/bin/activate" ]; then
    source "$HOME/miniforge3/bin/activate"
elif [ -f "$HOME/miniforge3/etc/profile.d/conda.sh" ]; then
    source "$HOME/miniforge3/etc/profile.d/conda.sh"
fi

# Check for GPU access
HAS_GPU=false
if command -v nvidia-smi &>/dev/null && nvidia-smi &>/dev/null; then
    HAS_GPU=true
    echo ""
    echo "✅ NVIDIA GPU accessible in WSL2"
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
fi

# Create AI development environment
ENV_NAME="ai-dev"
PYTHON_VERSION="3.11"

echo ""
read -p "Create '$ENV_NAME' environment with Python $PYTHON_VERSION? [Y/n] " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    if conda env list | grep -q "^$ENV_NAME "; then
        echo "Environment '$ENV_NAME' already exists. Updating..."
        conda activate "$ENV_NAME"
    else
        echo "Creating '$ENV_NAME' environment..."
        conda create -n "$ENV_NAME" python="$PYTHON_VERSION" -y
        conda activate "$ENV_NAME"
    fi
    
    echo ""
    echo "Installing core scientific packages..."
    
    # Core scientific packages
    conda install -y \
        numpy \
        scipy \
        pandas \
        matplotlib \
        jupyter \
        jupyterlab \
        ipykernel
    
    # Install PyTorch with CUDA support
    echo ""
    echo "Installing PyTorch..."
    
    if [[ "$HAS_GPU" == "true" ]]; then
        echo "Installing with CUDA support..."
        pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
    else
        echo "No GPU detected, installing CPU-only version..."
        pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    fi
    
    # Install TensorFlow
    echo ""
    echo "Installing TensorFlow..."
    pip install tensorflow
    
    # Common ML/AI tools
    echo ""
    echo "Installing common ML/AI tools..."
    pip install \
        scikit-learn \
        xgboost \
        lightgbm \
        transformers \
        datasets \
        accelerate \
        huggingface_hub \
        sentencepiece \
        tokenizers
    
    # Development tools
    echo ""
    echo "Installing development tools..."
    pip install \
        black \
        ruff \
        mypy \
        pytest \
        pytest-cov \
        ipdb
    
    # Register Jupyter kernel
    python -m ipykernel install --user --name="$ENV_NAME" --display-name="Python ($ENV_NAME)"
    
    echo ""
    echo "✅ Environment '$ENV_NAME' setup complete!"
fi

# Verification
echo ""
echo "=== Verification ==="
conda activate "$ENV_NAME" 2>/dev/null || true

echo ""
echo "Python version:"
python --version

echo ""
echo "Checking PyTorch CUDA support:"
python -c "
import torch
print(f'PyTorch version: {torch.__version__}')
print(f'CUDA available: {torch.cuda.is_available()}')
if torch.cuda.is_available():
    print(f'CUDA version: {torch.version.cuda}')
    print(f'GPU count: {torch.cuda.device_count()}')
    for i in range(torch.cuda.device_count()):
        print(f'  GPU {i}: {torch.cuda.get_device_name(i)}')
    # Quick GPU test
    x = torch.rand(1000, 1000, device='cuda')
    y = torch.matmul(x, x)
    print('GPU tensor test: PASSED')
else:
    print('Note: For GPU support in WSL2, ensure Windows NVIDIA driver is updated')
" || echo "PyTorch check completed"

echo ""
echo "=== Setup Complete ==="
echo ""
echo "To activate the environment: conda activate $ENV_NAME"
echo "To start Jupyter: jupyter lab"
echo ""
echo "WSL2 Tips:"
echo "  - Access Jupyter from Windows browser at the displayed URL"
echo "  - Store models on Linux filesystem (not /mnt/c) for better I/O"
