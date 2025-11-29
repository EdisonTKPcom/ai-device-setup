#!/bin/bash
# Mac: Docker Setup and Configuration
# Optimized for Apple Silicon

set -e

echo "=== Docker Setup for Mac ==="
echo ""

ARCH=$(uname -m)

# Check if Docker is installed
if command -v docker &>/dev/null; then
    echo "✅ Docker is already installed"
    docker --version
else
    echo "Docker not found. Please install Docker Desktop from:"
    echo "  https://docs.docker.com/desktop/install/mac-install/"
    echo ""
    echo "Or install via Homebrew:"
    echo "  brew install --cask docker"
    echo ""
    read -p "Install Docker Desktop via Homebrew now? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        brew install --cask docker
        echo ""
        echo "Docker Desktop installed. Please open Docker.app to complete setup."
        echo "Run this script again after Docker is running."
        exit 0
    else
        exit 1
    fi
fi

# Check if Docker is running
if ! docker info &>/dev/null; then
    echo ""
    echo "⚠️  Docker is installed but not running."
    echo "Please start Docker Desktop and run this script again."
    exit 1
fi

echo ""
echo "Docker info:"
docker info | grep -E "Server Version|Storage Driver|Operating System|Architecture"

# Configure Docker for AI workloads
echo ""
echo "=== Docker Configuration Tips for AI Workloads ==="
echo ""
echo "Recommended Docker Desktop settings for AI development:"
echo ""
echo "1. Resources -> Advanced:"
echo "   - CPUs: At least half of available cores"
echo "   - Memory: At least 8GB (16GB+ recommended for LLMs)"
echo "   - Swap: 2-4GB"
echo "   - Disk image size: 100GB+ for AI containers"
echo ""
echo "2. Features in Development:"
echo "   - Enable 'Use Virtualization framework'"
echo "   - Enable 'VirtioFS' for faster file sharing"
echo ""

# Install useful Docker tools
echo "Installing Docker-related tools..."
if command -v brew &>/dev/null; then
    brew install docker-compose lazydocker dive
    echo "✅ Installed: docker-compose, lazydocker, dive"
fi

# Pull common AI base images
echo ""
read -p "Pull common AI development base images? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "Pulling Python base image..."
    docker pull python:3.11-slim
    
    echo ""
    echo "Pulling Jupyter base image..."
    docker pull jupyter/scipy-notebook:latest
    
    if [[ "$ARCH" == "arm64" ]]; then
        echo ""
        echo "Note: For Apple Silicon, prefer images with arm64/aarch64 variants"
        echo "Many AI images now support multi-arch builds"
    fi
fi

# Create a sample docker-compose for local development
COMPOSE_FILE="/tmp/ai-dev-docker-compose.yml"
cat > "$COMPOSE_FILE" << 'EOF'
# Sample docker-compose for AI development on Mac
version: '3.8'

services:
  jupyter:
    image: jupyter/scipy-notebook:latest
    ports:
      - "8888:8888"
    volumes:
      - ./notebooks:/home/jovyan/work
    environment:
      - JUPYTER_ENABLE_LAB=yes
  
  ollama:
    image: ollama/ollama:latest
    ports:
      - "11434:11434"
    volumes:
      - ollama_data:/root/.ollama
  
  redis:
    image: redis:alpine
    ports:
      - "6379:6379"

volumes:
  ollama_data:
EOF

echo ""
echo "Sample docker-compose.yml created at: $COMPOSE_FILE"
echo "Copy to your project and modify as needed."

echo ""
echo "=== Docker Setup Complete ==="
echo ""
echo "Useful commands:"
echo "  docker ps                    - List running containers"
echo "  docker images                - List images"
echo "  lazydocker                   - TUI for Docker management"
echo "  dive <image>                 - Analyze image layers"
