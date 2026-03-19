#!/bin/bash
set -euo pipefail

# Debian and derivatives (apt)
if grep -qi debian /etc/os-release; then
    supported=true

    echo "Installing packages for Debian or derivative (apt)"

    echo "Updating package lists..."
    sudo apt-get update

    # Minimal Ubuntu/WSL images often ship without universe; python3-venv lives there.
    if grep -qiE '^ID=ubuntu' /etc/os-release; then
        echo "Ensuring Ubuntu universe repository is enabled..."
        sudo apt-get install -y software-properties-common
        sudo add-apt-repository -y universe
        sudo apt-get update
    fi

    echo "Installing Python venv support..."
    if ! sudo apt-get install -y python3-venv; then
        py_ver=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
        echo "python3-venv unavailable; installing python${py_ver}-venv..."
        sudo apt-get install -y "python${py_ver}-venv"
    fi

    sudo apt-get install -y python3-pip
    sudo apt-get install -y gcc-mips-linux-gnu
    sudo apt-get install -y rsync
    
    # Check if requirements.txt exists
    if [ ! -f "requirements.txt" ]; then
        echo "requirements.txt not found!"
        exit 1
    fi

    # Create a virtual environment in the 'venv' directory
    echo "Creating virtual environment..."
    repo_root=$(pwd -P)
    # WSL + /mnt/<drive>/: DrvFS cannot host a venv (ensurepip, copies, symlinks to python fail).
    # Put the real venv on the Linux filesystem and symlink ./venv -> there.
    if grep -qi microsoft /proc/version 2>/dev/null && [[ "$repo_root" == /mnt/* ]]; then
        venv_id=$(printf '%s' "$repo_root" | sha256sum | cut -c1-16)
        venv_real="${HOME}/.venvs/marioparty2-${venv_id}"
        echo "WSL + Windows drive: creating venv on Linux FS at ${venv_real}"
        echo "(./venv will be a symlink — DrvFS cannot create a working venv in the repo tree.)"
        mkdir -p "${HOME}/.venvs"
        rm -rf "$venv_real"
        python3 -m venv "$venv_real"
        rm -rf venv
        ln -sfn "$venv_real" venv
    else
        rm -rf venv
        python3 -m venv venv
    fi

    # Activate the virtual environment
    echo "Activating virtual environment..."
    source venv/bin/activate

    # Install the required dependencies
    echo "Installing dependencies..."
    pip install -r requirements.txt

    echo "Setup complete! Virtual environment is ready and dependencies are installed."

    # Keep the virtual environment activated (optional)
    exec "${SHELL:-/bin/bash}"
else
    echo "Unsupported OS please use a Debian or derivative (WSL2 is supported)"
    exit 1
fi