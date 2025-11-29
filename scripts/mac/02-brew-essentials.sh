#!/bin/bash
# Mac: Install essential development tools via Homebrew
# Run after 01-system-check.sh confirms prerequisites

set -e

echo "=== Installing Essential Tools via Homebrew ==="
echo ""

# Check for Homebrew
if ! command -v brew &>/dev/null; then
    echo "Homebrew not found. Installing..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add to PATH for Apple Silicon
    if [[ "$(uname -m)" == "arm64" ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
fi

echo "Updating Homebrew..."
brew update

# Essential CLI tools
echo ""
echo "Installing CLI essentials..."
brew install \
    git \
    curl \
    wget \
    jq \
    htop \
    tree \
    ripgrep \
    fd \
    fzf \
    bat \
    eza \
    zoxide \
    starship

# Development tools
echo ""
echo "Installing development tools..."
brew install \
    cmake \
    ninja \
    pkg-config \
    openssl \
    readline \
    sqlite3 \
    xz \
    zlib

# Terminal enhancements
echo ""
echo "Installing terminal enhancements..."
brew install \
    tmux \
    neovim

# Optional: Install GUI applications
read -p "Install GUI applications (VS Code, iTerm2, Docker Desktop)? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Installing GUI applications..."
    brew install --cask \
        visual-studio-code \
        iterm2 \
        docker
fi

echo ""
echo "✅ Essential tools installed!"
echo ""
echo "Recommended next steps:"
echo "  1. Run: source ~/.zprofile (or restart terminal)"
echo "  2. Configure starship prompt: starship init zsh >> ~/.zshrc"
echo "  3. Run 03-python-setup.sh to set up Python environment"
