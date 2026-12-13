
#!/bin/bash

# ==========================================
# DevOps Tools Installation Script
# ==========================================

set -e

echo "======================================"
echo " Starting DevOps tools installation"
echo "======================================"

# Check root privileges
if [ "$EUID" -ne 0 ]; then
    echo "Please run this script with sudo."
    exit 1
fi

# Update package list
echo "[1/3] Updating package lists..."
apt-get update

# Install required tools
echo "[2/3] Installing DevOps tools..."

TOOLS="git curl wget htop tree jq"

for tool in $TOOLS; do
    echo "Installing $tool..."
    apt-get install -y "$tool"
done

# Verify installation
echo "[3/3] Verifying installed tools..."

for tool in $TOOLS; do
    if command -v "$tool" >/dev/null 2>&1; then
        echo "[OK] $tool is installed"
    else
        echo "[ERROR] $tool is not installed"
        exit 1
    fi
done

echo "======================================"
echo " Installation completed successfully!"
echo "======================================"
