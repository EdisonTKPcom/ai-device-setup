# Windows PowerShell: WSL2 Installation and Configuration
# Run this in PowerShell as Administrator

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "Please run this script as Administrator" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as administrator'"
    exit 1
}

Write-Host "=== WSL2 Installation and Configuration ===" -ForegroundColor Cyan
Write-Host ""

# Check Windows version
$winVer = [System.Environment]::OSVersion.Version
Write-Host "Windows Version: $($winVer.Major).$($winVer.Minor).$($winVer.Build)"

if ($winVer.Build -lt 19041) {
    Write-Host "WSL2 requires Windows 10 version 2004 (Build 19041) or higher" -ForegroundColor Red
    exit 1
}

# Check if WSL is already installed
$wslInstalled = $false
try {
    $wslVersion = wsl --version 2>$null
    if ($wslVersion) {
        $wslInstalled = $true
        Write-Host "WSL is already installed:" -ForegroundColor Green
        Write-Host $wslVersion
    }
} catch {}

if (-not $wslInstalled) {
    Write-Host "Installing WSL..." -ForegroundColor Yellow
    
    # Enable WSL feature
    dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
    
    # Enable Virtual Machine Platform
    dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
    
    # Download and install WSL2 kernel update
    Write-Host "Downloading WSL2 kernel update..."
    $kernelUrl = "https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi"
    $kernelPath = "$env:TEMP\wsl_update_x64.msi"
    Invoke-WebRequest -Uri $kernelUrl -OutFile $kernelPath
    Start-Process msiexec.exe -Wait -ArgumentList "/i $kernelPath /quiet"
    
    # Set WSL2 as default
    wsl --set-default-version 2
    
    Write-Host "WSL2 installed! A restart may be required." -ForegroundColor Green
}

# Set WSL2 as default version
Write-Host ""
Write-Host "Setting WSL2 as default version..."
wsl --set-default-version 2

# List available distributions
Write-Host ""
Write-Host "Available Linux distributions:" -ForegroundColor Cyan
wsl --list --online

# Check installed distributions
Write-Host ""
Write-Host "Installed distributions:" -ForegroundColor Cyan
wsl --list --verbose

# Install Ubuntu if not present
$hasUbuntu = wsl --list 2>$null | Select-String -Pattern "Ubuntu"
if (-not $hasUbuntu) {
    Write-Host ""
    $installUbuntu = Read-Host "Install Ubuntu 22.04? (recommended) [Y/n]"
    if ($installUbuntu -ne 'n') {
        Write-Host "Installing Ubuntu 22.04..."
        wsl --install -d Ubuntu-22.04
        Write-Host "Ubuntu 22.04 installed!" -ForegroundColor Green
        Write-Host "Please complete the Ubuntu setup (create user/password) when prompted."
    }
}

# Create/update .wslconfig for AI workloads
Write-Host ""
Write-Host "=== WSL2 Configuration for AI Workloads ===" -ForegroundColor Cyan

$wslConfigPath = "$env:USERPROFILE\.wslconfig"
$wslConfig = @"
[wsl2]
# Memory allocated to WSL2 (adjust based on your system)
memory=16GB

# Number of processors
processors=8

# Swap size
swap=8GB

# Localhost forwarding for accessing Linux services from Windows
localhostForwarding=true

# Enable GPU passthrough
gpuSupport=true

# Nested virtualization (for Docker in WSL)
nestedVirtualization=true

[experimental]
# Use Windows DNS server
autoProxy=true

# Automatic memory reclaim
autoMemoryReclaim=gradual
"@

Write-Host "Recommended .wslconfig content:"
Write-Host $wslConfig -ForegroundColor Gray
Write-Host ""

$updateConfig = Read-Host "Write this configuration to ~/.wslconfig? [y/N]"
if ($updateConfig -eq 'y') {
    $wslConfig | Out-File -FilePath $wslConfigPath -Encoding utf8
    Write-Host "Configuration saved to $wslConfigPath" -ForegroundColor Green
    Write-Host "Run 'wsl --shutdown' and restart WSL for changes to take effect."
}

# GPU passthrough info
Write-Host ""
Write-Host "=== NVIDIA GPU Setup for WSL2 ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "For GPU support in WSL2:"
Write-Host "1. Install NVIDIA Game Ready Driver 525.xx or later on Windows"
Write-Host "   Download from: https://www.nvidia.com/Download/index.aspx"
Write-Host "2. CUDA will automatically work in WSL2 (no separate driver needed in Linux)"
Write-Host "3. Inside WSL2, install CUDA Toolkit:"
Write-Host "   sudo apt install nvidia-cuda-toolkit"
Write-Host ""

# Docker Desktop recommendation
Write-Host "=== Docker Desktop ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "For Docker in WSL2, install Docker Desktop for Windows:"
Write-Host "  https://docs.docker.com/desktop/install/windows-install/"
Write-Host ""
Write-Host "Enable WSL2 integration in Docker Desktop settings:"
Write-Host "  Settings -> Resources -> WSL Integration -> Enable for your distro"
Write-Host ""

Write-Host "=== Setup Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:"
Write-Host "1. Restart your computer if this was a fresh WSL installation"
Write-Host "2. Open Ubuntu from Start menu to complete Linux setup"
Write-Host "3. Run the setup scripts inside WSL2"
