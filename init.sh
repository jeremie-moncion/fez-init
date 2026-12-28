#!/usr/bin/bash

set -euo pipefail

# Constants

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SSH_KEY="$HOME/.ssh/github_ed25519"

# Functions

info() {
  printf '\n\033[1;34m[INFO]\033[0m %s\n' "$1"
}

error() {
  printf '\n\033[1;31m[ERROR]\033[0m %s\n' "$1" >&2
}

confirm() {
  local answer

  printf '\n%s [y/N] ' "$1"
  read -r answer

  [[ "$answer" =~ ^[Yy]$ ]]
}

# SSH configuration

info "Configuring SSH"

if confirm "Start SSH agent?"; then
  info "Starting SSH agent..."
  echo
  eval "$(ssh-agent -s)"
fi

if [ -f "$SSH_KEY" ]; then
  info "Found SSH key at $SSH_KEY"
elif confirm "No SSH key found at $SSH_KEY, generate key pair?"; then
  info "Generating keypair..."
  echo
  ssh-keygen -t ed25519 -f $SSH_KEY
  echo
  ssh-keygen -c -f $SSH_KEY
else
  info "Skipping SSH key generation."
fi

if [ -f "$SSH_KEY" ]; then
  if confirm "Add SSH key to keychain?"; then
    info "Adding SSH key..."
    echo
    ssh-add $SSH_KEY

    if confirm "Display public key?"; then
      echo
      echo "$SSH_KEY.pub :"
      cat $SSH_KEY.pub
      read -n 1 -s -r -p "Add public key to github SSH keys, then press any key."
    fi

  fi
else
  info "No SSH key to add"
fi

# Git setup

echo
info "Git setup"

if confirm "Install git?"; then
  sudo dnf install git
fi

if confirm "Configure git?"; then
  echo
  read -rp "Git name: " git_name
  read -rp "Git email: " git_email

  git config --global user.name "$git_name"
  git config --global user.email "$git_email"
else
  info "Skipping git setup..."
fi

# Cloning Fez repository

info "Fez repository"

if confirm "Clone Fez repository?"; then
  info "Git clone..."
  
  mkdir -p $HOME/git/fez
  git clone git@github.com:jeremie-moncion/fez.git $HOME/git/fez

else
  info "Skipping git clone..."
fi

# Fez install script

info "Fez install script"

if confirm "Run Fez install script?"; then
  info "Running Fez install script..."
  
  $HOME/git/fez/install.sh

else
  info "Skipping install..."
fi

info "Done!"
echo
