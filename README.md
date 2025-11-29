# AI Device Setup

Practical scripts and notes to get local AI/dev machines production-ready fast — Mac (Apple Silicon), Linux, and Windows (WSL2). Covers GPU/accelerator setup, Python/conda environments, Docker, CLI tools, and common AI runtimes (e.g., local LLM serving) with repeatable install steps. Includes checks, small benchmarks/sanity tests, and tips to avoid version pin hell.

**Perfect for spinning up a fresh laptop or lab box so you can get back to building instead of chasing drivers and dependencies.**

## Quick Start

Choose your platform and run the scripts in order:

### Mac (Apple Silicon)

```bash
./scripts/mac/01-system-check.sh      # Verify your system
./scripts/mac/02-brew-essentials.sh   # Install Homebrew and CLI tools
./scripts/mac/03-python-setup.sh      # Set up Python/conda with Metal support
./scripts/mac/04-docker-setup.sh      # Configure Docker Desktop
./scripts/mac/05-llm-runtimes.sh      # Install Ollama and LLM tools
```

### Linux (with NVIDIA GPU)

```bash
./scripts/linux/01-system-check.sh       # Verify your system
./scripts/linux/02-nvidia-gpu-setup.sh   # Install NVIDIA drivers and CUDA
./scripts/linux/03-python-setup.sh       # Set up Python/conda with CUDA
./scripts/linux/04-docker-setup.sh       # Docker with GPU support
./scripts/linux/05-llm-runtimes.sh       # Install Ollama, vLLM, etc.
```

### Windows (WSL2)

```powershell
# First, in PowerShell as Administrator:
.\scripts\windows-wsl2\00-install-wsl2.ps1
```

```bash
# Then, inside WSL2 (Ubuntu):
./scripts/windows-wsl2/01-system-check.sh   # Verify WSL2 setup
./scripts/windows-wsl2/02-python-setup.sh   # Python/conda with GPU passthrough
./scripts/windows-wsl2/03-docker-setup.sh   # Docker Desktop integration
./scripts/windows-wsl2/04-llm-runtimes.sh   # Local LLM tools
```

## Sanity Tests

After setup, verify everything works:

```bash
# Verify complete environment
./scripts/common/verify-environment.sh

# Test GPU acceleration (PyTorch)
./scripts/common/gpu-sanity-test.sh

# Test Docker (with GPU if available)
./scripts/common/docker-sanity-test.sh

# Test local LLM inference
./scripts/common/llm-inference-test.sh
```

## What's Included

| Category | Components |
|----------|------------|
| **GPU/Accelerator** | NVIDIA drivers, CUDA, Metal/MPS, GPU passthrough |
| **Python Environment** | Miniforge/conda, PyTorch, TensorFlow, common ML libs |
| **Docker** | Docker Engine/Desktop, NVIDIA Container Toolkit, compose |
| **LLM Runtimes** | Ollama, llama.cpp, vLLM, text-generation-inference |
| **CLI Tools** | git, curl, ripgrep, fzf, htop, and more |
| **Dev Tools** | VS Code, Jupyter, formatters, linters |

## Documentation

- [Mac (Apple Silicon) Setup Guide](docs/mac-setup.md)
- [Linux Setup Guide](docs/linux-setup.md)
- [Windows WSL2 Setup Guide](docs/windows-wsl2-setup.md)
- [Version Pin Hell: Tips and Best Practices](docs/version-pin-tips.md)

## Recommended Hardware

| Use Case | RAM | GPU VRAM | Storage |
|----------|-----|----------|---------|
| Learning/Small models | 16GB | 4-8GB | 256GB SSD |
| Development/7B models | 32GB | 8-12GB | 512GB SSD |
| Production/13B+ models | 64GB+ | 24GB+ | 1TB+ NVMe |

## Tested On

- **Mac**: MacBook Pro M1/M2/M3, Mac Mini M2, Mac Studio
- **Linux**: Ubuntu 22.04/24.04, Fedora 39, Arch Linux
- **Windows**: Windows 11 with WSL2, Windows 10 21H2+

## Contributing

Contributions welcome! Please:
1. Test scripts on your platform before submitting
2. Follow existing script style and structure
3. Update documentation for any new features

## License

MIT License - see [LICENSE](LICENSE) for details.
