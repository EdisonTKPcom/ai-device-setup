#!/bin/bash
# Mac: Python/Conda Environment Setup for AI Development
# Optimized for Apple Silicon with Metal support

set -e

echo "=== Python/Conda Setup for Mac ==="
echo ""

ARCH=$(uname -m)

# Determine installer based on architecture
if [[ "$ARCH" == "arm64" ]]; then
    CONDA_INSTALLER="Miniforge3-MacOSX-arm64.sh"
    CONDA_URL="https://github.com/conda-forge/miniforge/releases/latest/download/$CONDA_INSTALLER"
else
    CONDA_INSTALLER="Miniforge3-MacOSX-x86_64.sh"
    CONDA_URL="https://github.com/conda-forge/miniforge/releases/latest/download/$CONDA_INSTALLER"
fi

# Check if conda is already installed
if command -v conda &>/dev/null; then
    echo "✅ Conda already installed: $(conda --version)"
    echo "Updating conda..."
    conda update -n base -c conda-forge conda -y
else
    echo "Installing Miniforge (conda-forge based, recommended for Apple Silicon)..."
    curl -L -o "/tmp/$CONDA_INSTALLER" "$CONDA_URL"
    bash "/tmp/$CONDA_INSTALLER" -b -p "$HOME/miniforge3"
    rm "/tmp/$CONDA_INSTALLER"
    
    # Initialize conda
    source "$HOME/miniforge3/bin/activate"
    conda init zsh bash
    
    echo "✅ Miniforge installed"
fi

# Source conda
source "$HOME/miniforge3/bin/activate" 2>/dev/null || source "$HOME/miniforge3/etc/profile.d/conda.sh"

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
    echo "Installing core AI/ML packages optimized for Apple Silicon..."
    
    # Core scientific packages (conda-forge optimized for Apple Silicon)
    conda install -y \
        numpy \
        scipy \
        pandas \
        matplotlib \
        jupyter \
        jupyterlab \
        ipykernel
    
    # Install PyTorch with MPS (Metal Performance Shaders) support
    echo ""
    echo "Installing PyTorch with Metal (MPS) support..."
    pip install torch torchvision torchaudio
    
    # Install TensorFlow with Metal support
    echo ""
    echo "Installing TensorFlow with Metal support..."
    pip install tensorflow tensorflow-metal
    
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
echo "Checking PyTorch MPS (Metal) support:"
python -c "
import torch
print(f'PyTorch version: {torch.__version__}')
print(f'MPS available: {torch.backends.mps.is_available()}')
print(f'MPS built: {torch.backends.mps.is_built()}')
if torch.backends.mps.is_available():
    x = torch.ones(3, 3, device='mps')
    print(f'MPS tensor test: PASSED')
" || echo "PyTorch MPS check failed (may need restart)"

echo ""
echo "Checking TensorFlow Metal support:"
python -c "
import tensorflow as tf
print(f'TensorFlow version: {tf.__version__}')
gpus = tf.config.list_physical_devices('GPU')
print(f'GPU devices: {gpus}')
" || echo "TensorFlow check failed (may need restart)"

echo ""
echo "=== Setup Complete ==="
echo ""
echo "To activate the environment: conda activate $ENV_NAME"
echo "To start Jupyter: jupyter lab"
