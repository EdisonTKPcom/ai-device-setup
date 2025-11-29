#!/bin/bash
# WSL2: Docker Setup
# Configures Docker Desktop WSL2 integration or native Docker

set -e

echo "=== Docker Setup for WSL2 ==="
echo ""

# Check if running in WSL
if ! grep -iq microsoft /proc/version 2>/dev/null; then
    echo "⚠️  This script is designed for WSL2."
fi

# Check if Docker Desktop is available (via WSL integration)
if command -v docker &>/dev/null; then
    if docker info &>/dev/null 2>&1; then
        echo "✅ Docker is already working"
        docker --version
        echo ""
        
        # Check if GPU passthrough is working
        if command -v nvidia-smi &>/dev/null; then
            echo "Testing GPU access in Docker..."
            if docker run --rm --gpus all nvidia/cuda:12.0-base nvidia-smi &>/dev/null; then
                echo "✅ GPU passthrough to Docker is working!"
            else
                echo "⚠️  GPU passthrough not working yet"
                echo "   Ensure Docker Desktop has 'Use the WSL 2 based engine' enabled"
            fi
        fi
        
        echo ""
        echo "Docker Desktop with WSL2 integration is the recommended setup."
        echo "Skip to the usage section below."
        exit 0
    fi
fi

echo "Docker not found or not running."
echo ""
echo "=== Recommended: Docker Desktop for Windows ==="
echo ""
echo "1. Download Docker Desktop from:"
echo "   https://docs.docker.com/desktop/install/windows-install/"
echo ""
echo "2. During installation, ensure 'Use WSL 2 instead of Hyper-V' is checked"
echo ""
echo "3. After installation, enable WSL2 integration:"
echo "   Settings -> Resources -> WSL Integration"
echo "   Enable for your WSL distribution"
echo ""
echo "4. Restart WSL: Run 'wsl --shutdown' in PowerShell, then reopen terminal"
echo ""

read -p "Install native Docker in WSL2 instead? (not recommended) [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "Installing native Docker in WSL2..."
    
    # Update package index
    sudo apt-get update
    
    # Install prerequisites
    sudo apt-get install -y \
        ca-certificates \
        curl \
        gnupg \
        lsb-release
    
    # Add Docker's official GPG key
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg
    
    # Set up repository
    echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
        $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Install Docker
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    
    # Add user to docker group
    sudo usermod -aG docker "$USER"
    
    # Start Docker daemon
    sudo service docker start
    
    echo ""
    echo "✅ Docker installed in WSL2"
    echo ""
    echo "Notes for native Docker in WSL2:"
    echo "  - Docker daemon must be started manually: sudo service docker start"
    echo "  - Add to ~/.bashrc for auto-start (not recommended for battery life)"
    echo "  - GPU support requires additional NVIDIA Container Toolkit setup"
    echo "  - Docker Desktop is simpler and recommended for most users"
fi

# Install NVIDIA Container Toolkit if GPU available
if command -v nvidia-smi &>/dev/null && command -v docker &>/dev/null; then
    echo ""
    echo "=== NVIDIA Container Toolkit ==="
    
    if ! command -v nvidia-container-cli &>/dev/null; then
        read -p "Install NVIDIA Container Toolkit for GPU support? [y/N] " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            # Add NVIDIA Container Toolkit repository
            distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
            curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
            curl -s -L "https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list" | \
                sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
                sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
            
            sudo apt-get update
            sudo apt-get install -y nvidia-container-toolkit
            
            sudo nvidia-ctk runtime configure --runtime=docker
            sudo service docker restart
            
            echo "✅ NVIDIA Container Toolkit installed"
        fi
    else
        echo "✅ NVIDIA Container Toolkit already installed"
    fi
fi

echo ""
echo "=== Docker Usage in WSL2 ==="
echo ""
echo "Common commands:"
echo "  docker ps                              # List running containers"
echo "  docker images                          # List images"
echo "  docker run --gpus all nvidia/cuda...   # Run with GPU access"
echo ""
echo "GPU container example:"
echo "  docker run --rm --gpus all pytorch/pytorch python -c 'import torch; print(torch.cuda.is_available())'"
echo ""
echo "Accessing containers from Windows:"
echo "  Services in containers are accessible at localhost from Windows"
echo "  e.g., Jupyter at http://localhost:8888"
