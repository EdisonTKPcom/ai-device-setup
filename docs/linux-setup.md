# Linux Setup Guide

This guide covers setting up an AI development environment on Linux with NVIDIA GPU support.

## Supported Distributions

- Ubuntu 20.04, 22.04, 24.04
- Debian 11, 12
- Fedora 38+
- RHEL/CentOS/Rocky/Alma 8+
- Arch Linux / Manjaro

## Prerequisites

- NVIDIA GPU (GTX 10 series or newer recommended)
- 16GB+ RAM (32GB+ for larger models)
- 100GB+ free disk space (SSDs strongly recommended)

## Quick Start

Run the scripts in order:

```bash
# 1. Check your system
./scripts/linux/01-system-check.sh

# 2. Install NVIDIA drivers and CUDA (if you have an NVIDIA GPU)
./scripts/linux/02-nvidia-gpu-setup.sh

# 3. Set up Python/conda environment
./scripts/linux/03-python-setup.sh

# 4. Configure Docker with GPU support
./scripts/linux/04-docker-setup.sh

# 5. Install local LLM runtimes
./scripts/linux/05-llm-runtimes.sh
```

## NVIDIA Driver Installation

### Ubuntu/Debian

```bash
# Auto-install recommended driver
sudo ubuntu-drivers autoinstall

# Or install specific version
sudo apt install nvidia-driver-535
```

### Fedora

```bash
# Enable RPM Fusion
sudo dnf install \
  https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
  https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

# Install drivers
sudo dnf install akmod-nvidia
```

### Verify Installation

```bash
nvidia-smi
```

## CUDA Setup

### Quick Install

```bash
# Ubuntu/Debian
sudo apt install nvidia-cuda-toolkit

# Verify
nvcc --version
```

### Environment Variables

Add to `~/.bashrc`:
```bash
export PATH=/usr/local/cuda/bin:$PATH
export LD_LIBRARY_PATH=/usr/local/cuda/lib64:$LD_LIBRARY_PATH
```

## Docker with GPU Support

### Install NVIDIA Container Toolkit

```bash
# Ubuntu/Debian
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
    sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
    sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
```

### Test GPU in Docker

```bash
docker run --rm --gpus all nvidia/cuda:12.0-base nvidia-smi
```

## Recommended Models by VRAM

| VRAM | Recommended Models |
|------|-------------------|
| 4GB | llama3.2:1b, phi3:mini |
| 8GB | llama3.2:3b, mistral:7b |
| 16GB | llama3.1:8b, codellama:13b |
| 24GB+ | llama3.1:70b-q4, mixtral:8x7b |

## Troubleshooting

### NVIDIA driver issues

```bash
# Check if module is loaded
lsmod | grep nvidia

# Check driver version
cat /proc/driver/nvidia/version

# Reinstall if needed
sudo apt remove --purge nvidia-*
sudo apt autoremove
sudo ubuntu-drivers autoinstall
sudo reboot
```

### CUDA version mismatch

PyTorch and TensorFlow require specific CUDA versions:
- PyTorch 2.x: CUDA 11.8 or 12.1+
- TensorFlow 2.x: CUDA 11.2+

Check compatibility at:
- [PyTorch CUDA versions](https://pytorch.org/get-started/locally/)
- [TensorFlow GPU requirements](https://www.tensorflow.org/install/gpu)

### Docker permission denied

```bash
# Add user to docker group
sudo usermod -aG docker $USER

# Log out and back in, then verify
groups
```

### GPU not visible in containers

```bash
# Reconfigure Docker runtime
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```

## Performance Tips

1. **Use SSD storage**: AI models and datasets benefit greatly from fast I/O
2. **Enable persistence mode**: `sudo nvidia-smi -pm 1`
3. **Monitor GPU**: Use `nvidia-smi -l 1` or `nvtop` for real-time monitoring
4. **Set power mode**: `sudo nvidia-smi -pl <watts>` to adjust power limit
