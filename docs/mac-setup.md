# Mac (Apple Silicon) Setup Guide

This guide covers setting up an AI development environment on Mac with Apple Silicon (M1/M2/M3/M4 chips).

## Prerequisites

- macOS Ventura (13.0) or later recommended
- At least 16GB RAM (32GB+ recommended for larger models)
- 50GB+ free disk space

## Quick Start

Run the scripts in order:

```bash
# 1. Check your system
./scripts/mac/01-system-check.sh

# 2. Install essential tools via Homebrew
./scripts/mac/02-brew-essentials.sh

# 3. Set up Python/conda environment
./scripts/mac/03-python-setup.sh

# 4. Configure Docker (optional but recommended)
./scripts/mac/04-docker-setup.sh

# 5. Install local LLM runtimes
./scripts/mac/05-llm-runtimes.sh
```

## GPU Acceleration (Metal/MPS)

Apple Silicon Macs use Metal Performance Shaders (MPS) for GPU acceleration. Both PyTorch and TensorFlow support MPS:

### PyTorch MPS

```python
import torch

# Check MPS availability
print(torch.backends.mps.is_available())  # Should be True

# Use MPS device
device = torch.device("mps")
tensor = torch.rand(3, 3, device=device)
```

### TensorFlow Metal

```python
import tensorflow as tf

# Check for GPU
gpus = tf.config.list_physical_devices('GPU')
print(f"GPUs available: {gpus}")
```

## Recommended Models for Apple Silicon

| Model | VRAM Needed | Notes |
|-------|-------------|-------|
| llama3.2:1b | 2GB | Very fast, basic tasks |
| llama3.2:3b | 4GB | Good balance |
| llama3.1:8b | 8GB | High quality |
| codellama:7b | 8GB | Code generation |
| mistral:7b | 8GB | General purpose |

## Troubleshooting

### MPS not available in PyTorch

1. Ensure macOS 12.3+ is installed
2. Update PyTorch: `pip install --upgrade torch`
3. Check with: `python -c "import torch; print(torch.backends.mps.is_available())"`

### TensorFlow Metal errors

1. Ensure tensorflow-metal is installed: `pip install tensorflow-metal`
2. Check compatible versions at [Apple's TensorFlow page](https://developer.apple.com/metal/tensorflow-plugin/)

### Rosetta 2 for x86 packages

Some packages may require Rosetta 2:
```bash
softwareupdate --install-rosetta
```

### Memory issues with large models

Edit your shell profile to set environment variable:
```bash
export PYTORCH_MPS_HIGH_WATERMARK_RATIO=0.0
```

## Tips

1. **Use unified memory efficiently**: Apple Silicon's unified memory is shared between CPU and GPU. For large models, this is an advantage over discrete GPUs.

2. **Homebrew paths**: Apple Silicon uses `/opt/homebrew`, Intel uses `/usr/local`. Scripts handle this automatically.

3. **Terminal choice**: iTerm2 is recommended over Terminal.app for better performance and features.

4. **Development containers**: Docker on Mac has some overhead. Consider native development for best performance.
