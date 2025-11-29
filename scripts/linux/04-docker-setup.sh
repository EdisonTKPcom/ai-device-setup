#!/bin/bash
# Linux: Docker Setup with NVIDIA GPU Support

set -e

echo "=== Docker Setup for Linux ==="
echo ""

# Detect distribution
if [ -f /etc/os-release ]; then
    source /etc/os-release
    DISTRO=$ID
    VERSION=$VERSION_ID
else
    echo "Could not detect distribution"
    exit 1
fi

echo "Detected: $DISTRO $VERSION"
echo ""

# Check if Docker is installed
if command -v docker &>/dev/null; then
    echo "✅ Docker is already installed"
    docker --version
    
    # Check if user is in docker group
    if groups | grep -q docker; then
        echo "✅ User is in docker group"
    else
        echo "⚠️  User not in docker group. Adding..."
        sudo usermod -aG docker "$USER"
        echo "   Please log out and back in for group changes to take effect"
    fi
else
    echo "Installing Docker..."
    
    case $DISTRO in
        ubuntu|debian)
            # Remove old versions
            sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
            
            # Install prerequisites
            sudo apt-get update
            sudo apt-get install -y \
                ca-certificates \
                curl \
                gnupg \
                lsb-release
            
            # Add Docker's official GPG key
            sudo install -m 0755 -d /etc/apt/keyrings
            curl -fsSL "https://download.docker.com/linux/$DISTRO/gpg" | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
            sudo chmod a+r /etc/apt/keyrings/docker.gpg
            
            # Set up repository
            echo \
                "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$DISTRO \
                $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
            
            # Install Docker
            sudo apt-get update
            sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
            ;;
            
        fedora)
            sudo dnf -y install dnf-plugins-core
            sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
            sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
            ;;
            
        centos|rhel|rocky|almalinux)
            sudo yum install -y yum-utils
            sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
            sudo yum install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
            ;;
            
        arch|manjaro)
            sudo pacman -S --noconfirm docker docker-compose
            ;;
            
        *)
            echo "Unsupported distribution: $DISTRO"
            echo "Please install Docker manually from: https://docs.docker.com/engine/install/"
            exit 1
            ;;
    esac
    
    # Add user to docker group
    sudo usermod -aG docker "$USER"
    
    # Start and enable Docker
    sudo systemctl start docker
    sudo systemctl enable docker
    
    echo "✅ Docker installed"
    echo "⚠️  Please log out and back in for group changes to take effect"
fi

# Check Docker is running
echo ""
if docker info &>/dev/null 2>&1; then
    echo "✅ Docker is running"
else
    echo "Starting Docker..."
    sudo systemctl start docker
    echo "✅ Docker started"
fi

# Install NVIDIA Container Toolkit
echo ""
echo "=== NVIDIA Container Toolkit ==="

if command -v nvidia-smi &>/dev/null; then
    echo "NVIDIA GPU detected. Installing Container Toolkit for GPU support in Docker..."
    
    if ! command -v nvidia-container-cli &>/dev/null; then
        case $DISTRO in
            ubuntu|debian)
                # Add NVIDIA Container Toolkit repository
                distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
                curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
                curl -s -L "https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list" | \
                    sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
                    sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
                
                sudo apt-get update
                sudo apt-get install -y nvidia-container-toolkit
                ;;
                
            fedora|centos|rhel)
                distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
                curl -s -L "https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.repo" | \
                    sudo tee /etc/yum.repos.d/nvidia-container-toolkit.repo
                
                sudo dnf install -y nvidia-container-toolkit
                ;;
                
            arch|manjaro)
                # Install from AUR or official repos
                if command -v yay &>/dev/null; then
                    yay -S --noconfirm nvidia-container-toolkit
                else
                    echo "Please install nvidia-container-toolkit from AUR"
                fi
                ;;
        esac
        
        # Configure Docker to use NVIDIA runtime
        sudo nvidia-ctk runtime configure --runtime=docker
        sudo systemctl restart docker
        
        echo "✅ NVIDIA Container Toolkit installed"
    else
        echo "✅ NVIDIA Container Toolkit already installed"
    fi
    
    # Test GPU access in Docker
    echo ""
    echo "Testing GPU access in Docker..."
    if docker run --rm --gpus all nvidia/cuda:12.0-base nvidia-smi 2>/dev/null; then
        echo "✅ GPU access in Docker working!"
    else
        echo "⚠️  GPU access test failed. May need to log out/in or reboot."
    fi
else
    echo "No NVIDIA GPU detected. Skipping NVIDIA Container Toolkit."
fi

# Install additional tools
echo ""
echo "Installing Docker-related tools..."

case $DISTRO in
    ubuntu|debian)
        sudo apt-get install -y docker-compose 2>/dev/null || true
        ;;
    fedora)
        sudo dnf install -y docker-compose 2>/dev/null || true
        ;;
    arch|manjaro)
        sudo pacman -S --noconfirm docker-compose 2>/dev/null || true
        ;;
esac

# Install lazydocker via binary download
if ! command -v lazydocker &>/dev/null; then
    echo "Installing lazydocker..."
    # Download and verify script before execution
    LAZYDOCKER_SCRIPT="/tmp/install_lazydocker.sh"
    if curl -fsSL -o "$LAZYDOCKER_SCRIPT" https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh; then
        # Basic safety check - ensure script exists and is not empty
        if [ -s "$LAZYDOCKER_SCRIPT" ]; then
            bash "$LAZYDOCKER_SCRIPT" 2>/dev/null || echo "lazydocker installation skipped"
        else
            echo "lazydocker installation script is empty, skipping"
        fi
        rm -f "$LAZYDOCKER_SCRIPT"
    else
        echo "Failed to download lazydocker installer, skipping"
    fi
fi

echo ""
echo "=== Docker Setup Complete ==="
echo ""
echo "Useful commands:"
echo "  docker ps                              # List running containers"
echo "  docker run --gpus all nvidia/cuda...   # Run container with GPU"
echo "  docker compose up                      # Start compose services"
echo "  lazydocker                             # TUI for Docker management"
echo ""
echo "GPU container example:"
echo "  docker run --rm --gpus all pytorch/pytorch:latest python -c 'import torch; print(torch.cuda.is_available())'"
