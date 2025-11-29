# Version Pin Hell: Tips and Best Practices

Managing dependencies in AI/ML projects can be challenging due to complex version requirements between frameworks, CUDA, cuDNN, and various libraries. This guide helps you avoid common pitfalls.

## The Problem

AI projects often require specific version combinations:
- PyTorch 2.0 needs CUDA 11.8 or 12.1
- TensorFlow 2.12 needs CUDA 11.8 and cuDNN 8.6
- transformers needs specific tokenizers versions
- And many more interdependencies...

Getting these wrong leads to cryptic errors, GPU not being detected, or silent performance degradation.

## Best Practices

### 1. Use Conda for Environment Isolation

```bash
# Create isolated environment per project
conda create -n project-name python=3.11

# Never install AI packages in base environment
conda activate project-name
```

### 2. Let PyTorch/TensorFlow Manage CUDA

Don't install system CUDA if you're only using PyTorch or TensorFlow:

```bash
# PyTorch includes its own CUDA runtime
pip install torch --index-url https://download.pytorch.org/whl/cu121

# System CUDA only needed for:
# - Compiling custom CUDA extensions
# - Using nvcc directly
# - Other CUDA-based tools
```

### 3. Pin Versions in requirements.txt

```
# requirements.txt - Be specific!
torch==2.1.0
transformers==4.35.0
numpy>=1.24.0,<2.0.0
```

### 4. Use Version Ranges Wisely

```
# Too loose (will break):
transformers

# Too strict (hard to update):
transformers==4.35.2

# Just right:
transformers>=4.35.0,<4.40.0
```

## Common Version Conflicts and Solutions

### PyTorch + TensorFlow

These frameworks often have conflicting CUDA requirements. Solutions:

1. **Separate environments** (recommended):
```bash
conda create -n pytorch-env python=3.11
conda create -n tensorflow-env python=3.11
```

2. **Use CPU for one**:
```bash
pip install torch  # GPU
pip install tensorflow-cpu  # CPU only
```

### CUDA Version Mismatch

Error: `CUDA driver version is insufficient for CUDA runtime version`

Solution: Match your driver to the CUDA version:

| CUDA Version | Minimum Driver |
|--------------|----------------|
| CUDA 12.x | 525.xx+ |
| CUDA 11.8 | 520.xx+ |
| CUDA 11.7 | 515.xx+ |

### numpy 2.0 Compatibility

Many packages break with numpy 2.0. Pin it:
```bash
pip install "numpy>=1.24.0,<2.0.0"
```

### transformers + tokenizers

Keep these in sync:
```bash
pip install transformers[tokenizers]
```

## Version Checking Scripts

### Check Installed Versions

```python
#!/usr/bin/env python3
"""Check AI framework versions and compatibility."""

import sys

def check_versions():
    print("Python:", sys.version)
    
    try:
        import torch
        print(f"PyTorch: {torch.__version__}")
        print(f"  CUDA available: {torch.cuda.is_available()}")
        if torch.cuda.is_available():
            print(f"  CUDA version: {torch.version.cuda}")
    except ImportError:
        print("PyTorch: not installed")
    
    try:
        import tensorflow as tf
        print(f"TensorFlow: {tf.__version__}")
        print(f"  GPU devices: {len(tf.config.list_physical_devices('GPU'))}")
    except ImportError:
        print("TensorFlow: not installed")
    
    try:
        import transformers
        print(f"transformers: {transformers.__version__}")
    except ImportError:
        print("transformers: not installed")
    
    try:
        import numpy as np
        print(f"numpy: {np.__version__}")
    except ImportError:
        print("numpy: not installed")

if __name__ == "__main__":
    check_versions()
```

### Check CUDA Compatibility

```bash
#!/bin/bash
# Check CUDA driver/runtime compatibility

echo "=== Driver Version ==="
nvidia-smi --query-gpu=driver_version --format=csv,noheader

echo ""
echo "=== CUDA Runtime ==="
nvcc --version 2>/dev/null || echo "nvcc not found"

echo ""
echo "=== PyTorch CUDA ==="
python -c "import torch; print(f'Built with: {torch.version.cuda}')" 2>/dev/null
```

## Environment Export/Import

### Export Working Environment

```bash
# Conda
conda env export > environment.yml

# Pip (exact versions)
pip freeze > requirements.txt

# Pip (with flexibility)
pip list --format=freeze | sed 's/==/>=/g' > requirements-flexible.txt
```

### Reproduce Environment

```bash
# Conda
conda env create -f environment.yml

# Pip
pip install -r requirements.txt
```

## Known Working Combinations (2024)

### PyTorch ML Stack

```
python==3.11
torch==2.1.0
torchvision==0.16.0
torchaudio==2.1.0
transformers==4.35.0
accelerate==0.24.0
datasets==2.15.0
numpy==1.26.0
```

### TensorFlow ML Stack

```
python==3.11
tensorflow==2.15.0
keras==3.0.0
numpy==1.26.0
```

### LLM Development Stack

```
python==3.11
torch==2.1.0
transformers==4.35.0
accelerate==0.24.0
bitsandbytes==0.41.0
peft==0.6.0
langchain==0.1.0
chromadb==0.4.0
sentence-transformers==2.2.0
```

## Tools for Managing Dependencies

1. **pip-tools**: Compile and sync requirements
   ```bash
   pip install pip-tools
   pip-compile requirements.in
   pip-sync requirements.txt
   ```

2. **poetry**: Modern dependency management
   ```bash
   pip install poetry
   poetry init
   poetry add torch
   ```

3. **pipdeptree**: Visualize dependencies
   ```bash
   pip install pipdeptree
   pipdeptree
   ```

## When All Else Fails

1. **Start fresh**:
   ```bash
   conda deactivate
   conda remove -n broken-env --all
   conda create -n fresh-env python=3.11
   ```

2. **Use Docker**:
   ```bash
   docker run --gpus all -it pytorch/pytorch:2.1.0-cuda12.1-cudnn8-runtime
   ```

3. **Check GitHub Issues**: Most version conflicts are documented in framework issue trackers.
