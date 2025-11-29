#!/bin/bash
# Linux: NVIDIA GPU Driver and CUDA Setup
# Supports Ubuntu/Debian and Fedora/RHEL

set -e

echo "=== NVIDIA GPU Driver and CUDA Setup ==="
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

# Check for NVIDIA GPU
if ! lspci | grep -iq nvidia; then
    echo "⚠️  No NVIDIA GPU detected. This script is for NVIDIA GPU setup."
    exit 1
fi

echo "NVIDIA GPU detected:"
lspci | grep -i nvidia
echo ""

# Check if drivers already installed
if command -v nvidia-smi &>/dev/null; then
    echo "✅ NVIDIA drivers already installed:"
    nvidia-smi --query-gpu=name,driver_version --format=csv,noheader
    echo ""
    read -p "Reinstall/update drivers? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping driver installation."
        SKIP_DRIVER=true
    fi
fi

if [[ "$SKIP_DRIVER" != "true" ]]; then
    case $DISTRO in
        ubuntu|debian|pop)
            echo "Installing NVIDIA drivers for Ubuntu/Debian..."
            
            # Update package list
            sudo apt update
            
            # Install prerequisites
            sudo apt install -y software-properties-common
            
            # Add graphics drivers PPA (Ubuntu)
            if [[ "$DISTRO" == "ubuntu" ]]; then
                sudo add-apt-repository -y ppa:graphics-drivers/ppa
                sudo apt update
            fi
            
            # Install recommended driver
            echo ""
            echo "Available NVIDIA drivers:"
            ubuntu-drivers devices 2>/dev/null || apt search nvidia-driver-5 2>/dev/null | grep -E "^nvidia-driver" | head -10
            echo ""
            
            # Install recommended or latest driver
            if command -v ubuntu-drivers &>/dev/null; then
                sudo ubuntu-drivers autoinstall
            else
                # Fallback: install a known good version
                sudo apt install -y nvidia-driver-535
            fi
            ;;
            
        fedora|rhel|centos|rocky|almalinux)
            echo "Installing NVIDIA drivers for Fedora/RHEL..."
            
            # Enable RPM Fusion (skip if already installed)
            if ! rpm -q rpmfusion-free-release &>/dev/null; then
                echo "Adding RPM Fusion repositories..."
                sudo dnf install -y \
                    "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
                    "https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"
            else
                echo "RPM Fusion repositories already configured"
            fi
            
            # Install NVIDIA drivers
            sudo dnf install -y akmod-nvidia xorg-x11-drv-nvidia-cuda
            ;;
            
        arch|manjaro)
            echo "Installing NVIDIA drivers for Arch..."
            sudo pacman -S --noconfirm nvidia nvidia-utils nvidia-settings
            ;;
            
        *)
            echo "Unsupported distribution: $DISTRO"
            echo "Please install NVIDIA drivers manually from: https://www.nvidia.com/Download/index.aspx"
            exit 1
            ;;
    esac
    
    echo ""
    echo "✅ NVIDIA drivers installed."
    echo "⚠️  A reboot may be required for drivers to take effect."
fi

# Install CUDA Toolkit
echo ""
echo "=== CUDA Toolkit Installation ==="

if command -v nvcc &>/dev/null; then
    echo "✅ CUDA already installed:"
    nvcc --version | grep release
    echo ""
    read -p "Reinstall CUDA? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping CUDA installation."
        SKIP_CUDA=true
    fi
fi

if [[ "$SKIP_CUDA" != "true" ]]; then
    echo ""
    echo "Choose CUDA installation method:"
    echo "  1. Package manager (recommended for most users)"
    echo "  2. NVIDIA runfile (for specific CUDA version)"
    echo ""
    read -p "Enter choice [1]: " CUDA_CHOICE
    CUDA_CHOICE=${CUDA_CHOICE:-1}
    
    case $CUDA_CHOICE in
        1)
            case $DISTRO in
                ubuntu|debian)
                    # Install CUDA from Ubuntu repositories
                    sudo apt install -y nvidia-cuda-toolkit
                    ;;
                fedora)
                    sudo dnf install -y cuda
                    ;;
                arch|manjaro)
                    sudo pacman -S --noconfirm cuda cudnn
                    ;;
            esac
            ;;
        2)
            echo ""
            echo "For manual CUDA installation:"
            echo "1. Visit: https://developer.nvidia.com/cuda-downloads"
            echo "2. Select your OS and architecture"
            echo "3. Choose 'runfile (local)' installer"
            echo "4. Follow the instructions"
            ;;
    esac
fi

# Install cuDNN (Deep Neural Network library)
echo ""
echo "=== cuDNN Installation ==="
echo "cuDNN is required for deep learning frameworks."
echo ""
echo "For cuDNN installation:"
echo "1. Register at: https://developer.nvidia.com/cudnn"
echo "2. Download cuDNN for your CUDA version"
echo "3. Extract and copy files to CUDA directory:"
echo "   sudo cp cudnn-*/include/* /usr/local/cuda/include/"
echo "   sudo cp cudnn-*/lib/* /usr/local/cuda/lib64/"
echo ""

# Environment setup
echo "=== Environment Setup ==="
CUDA_ENV_SETUP='
# CUDA environment variables
export PATH=/usr/local/cuda/bin:$PATH
export LD_LIBRARY_PATH=/usr/local/cuda/lib64:$LD_LIBRARY_PATH
'

if ! grep -q "CUDA environment" ~/.bashrc 2>/dev/null; then
    echo "$CUDA_ENV_SETUP" >> ~/.bashrc
    echo "Added CUDA to ~/.bashrc"
fi

echo ""
echo "=== GPU Setup Complete ==="
echo ""
echo "Next steps:"
echo "  1. Reboot if this is a fresh driver installation"
echo "  2. Run 'nvidia-smi' to verify GPU access"
echo "  3. Run '01-system-check.sh' to verify setup"
