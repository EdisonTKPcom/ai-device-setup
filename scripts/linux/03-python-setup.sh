#!/bin/bash
# Linux: Python/Conda Environment Setup for AI Development
# Optimized for NVIDIA GPU with CUDA support

set -e

echo "=== Python/Conda Setup for Linux ==="
echo ""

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
    echo "Installing Miniforge (conda-forge based)..."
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

# Detect CUDA version
CUDA_VERSION=""
if command -v nvcc &>/dev/null; then
    CUDA_VERSION=$(nvcc --version | grep "release" | sed 's/.*release \([0-9]*\.[0-9]*\).*/\1/')
    echo "Detected CUDA version: $CUDA_VERSION"
elif [ -f /usr/local/cuda/version.txt ]; then
    CUDA_VERSION=$(cat /usr/local/cuda/version.txt | grep -oP 'CUDA Version \K[0-9]+\.[0-9]+')
    echo "Detected CUDA version: $CUDA_VERSION"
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
    echo "Installing PyTorch with CUDA support..."
    
    if [[ -n "$CUDA_VERSION" ]]; then
        # Map CUDA version to PyTorch CUDA version
        case "$CUDA_VERSION" in
            12.*) PYTORCH_CUDA="cu121" ;;
            11.8*) PYTORCH_CUDA="cu118" ;;
            11.*) PYTORCH_CUDA="cu118" ;;
            *) PYTORCH_CUDA="cu121" ;;
        esac
        
        pip install torch torchvision torchaudio --index-url "https://download.pytorch.org/whl/$PYTORCH_CUDA"
    else
        echo "No CUDA detected, installing CPU-only PyTorch..."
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
" || echo "PyTorch CUDA check failed"

echo ""
echo "Checking TensorFlow GPU support:"
python -c "
import tensorflow as tf
print(f'TensorFlow version: {tf.__version__}')
gpus = tf.config.list_physical_devices('GPU')
print(f'GPU devices: {len(gpus)} found')
for gpu in gpus:
    print(f'  {gpu}')
" || echo "TensorFlow check failed"

echo ""
echo "=== Setup Complete ==="
echo ""
echo "To activate the environment: conda activate $ENV_NAME"
echo "To start Jupyter: jupyter lab"
