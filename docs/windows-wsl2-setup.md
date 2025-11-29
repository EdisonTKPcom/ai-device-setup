# Windows WSL2 Setup Guide

This guide covers setting up an AI development environment on Windows using WSL2 (Windows Subsystem for Linux).

## Prerequisites

- Windows 10 version 2004 (Build 19041) or Windows 11
- 16GB+ RAM (WSL2 can use up to 50% by default)
- 100GB+ free disk space
- NVIDIA GPU with driver 525.xx or later (for GPU support)

## Quick Start

### Step 1: Install WSL2 (PowerShell as Administrator)

```powershell
# Run the PowerShell script
.\scripts\windows-wsl2\00-install-wsl2.ps1

# Or manually:
wsl --install -d Ubuntu-22.04
```

### Step 2: Configure WSL2 (Inside Ubuntu)

```bash
# 1. Check your system
./scripts/windows-wsl2/01-system-check.sh

# 2. Set up Python/conda environment
./scripts/windows-wsl2/02-python-setup.sh

# 3. Configure Docker
./scripts/windows-wsl2/03-docker-setup.sh

# 4. Install local LLM runtimes
./scripts/windows-wsl2/04-llm-runtimes.sh
```

## WSL2 Configuration

Create/edit `~/.wslconfig` in your Windows home directory:

```ini
[wsl2]
# Allocate more memory for AI workloads
memory=16GB
processors=8
swap=8GB

# Enable GPU passthrough
gpuSupport=true

[experimental]
# Automatic memory reclaim
autoMemoryReclaim=gradual
```

Apply changes:
```powershell
wsl --shutdown
# Then restart your WSL distribution
```

## GPU Setup for WSL2

### Install NVIDIA Driver on Windows

1. Download driver from [NVIDIA](https://www.nvidia.com/Download/index.aspx)
2. Choose "Windows" (not "Linux")
3. Driver version 525.xx or later supports WSL2 GPU passthrough
4. **Do NOT install drivers inside WSL2** - Windows driver handles this

### Verify GPU Access in WSL2

```bash
# This should work automatically with the Windows driver
nvidia-smi
```

### Install CUDA in WSL2

```bash
# CUDA toolkit for development
sudo apt install nvidia-cuda-toolkit

# Verify
nvcc --version
```

## Docker in WSL2

### Option 1: Docker Desktop (Recommended)

1. Install [Docker Desktop for Windows](https://docs.docker.com/desktop/install/windows-install/)
2. Enable "Use WSL 2 based engine" in settings
3. Enable WSL integration for your distribution:
   - Settings → Resources → WSL Integration

### Option 2: Native Docker in WSL2

Run the Docker setup script or install manually:

```bash
# Install Docker
curl -fsSL https://get.docker.com | sh

# Start Docker daemon
sudo service docker start

# Add user to docker group
sudo usermod -aG docker $USER
```

### GPU Access in Docker

```bash
# Test GPU access
docker run --rm --gpus all nvidia/cuda:12.0-base nvidia-smi
```

## File System Performance

**Important**: Store your AI projects and models on the Linux filesystem, not on Windows mounts.

| Location | Performance | Use For |
|----------|-------------|---------|
| `/home/user/` | Fast | AI projects, models, datasets |
| `/mnt/c/` | Slow | Windows file access only |

```bash
# Good: Store models here
~/models/

# Bad: Slow I/O
/mnt/c/Users/you/models/
```

## Accessing WSL2 from Windows

### Network Access

Services running in WSL2 are accessible at `localhost` from Windows:
- Jupyter: `http://localhost:8888`
- Ollama: `http://localhost:11434`

### File Access

Access WSL2 files from Windows Explorer:
```
\\wsl$\Ubuntu-22.04\home\username\
```

Or from command line:
```powershell
explorer.exe \\wsl$\Ubuntu-22.04\home\username\
```

## Troubleshooting

### GPU not visible in WSL2

1. Update Windows NVIDIA driver to 525.xx+
2. Ensure WSL2 (not WSL1): `wsl --list --verbose`
3. Restart WSL: `wsl --shutdown` then reopen

### Memory issues

Edit `~/.wslconfig` to allocate more memory:
```ini
[wsl2]
memory=24GB
```

### Docker not working

1. Ensure Docker Desktop is running
2. Check WSL integration in Docker Desktop settings
3. Try: `wsl --shutdown` and restart Docker Desktop

### Slow performance

1. Move files to Linux filesystem (not /mnt/c/)
2. Increase memory allocation in .wslconfig
3. Use SSD for Windows drive hosting WSL2

### "WSL 2 requires kernel update"

Download and install from:
https://aka.ms/wsl2kernel

## Tips

1. **Use Windows Terminal**: Better than default console for WSL2
2. **VS Code Remote**: Use "Remote - WSL" extension for seamless editing
3. **Backup WSL2**: Export with `wsl --export Ubuntu-22.04 backup.tar`
4. **Multiple distros**: You can have Ubuntu, Debian, etc. side by side
