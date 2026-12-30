#!/bin/zsh
#*******************************************************************************
# Title: zshrc
# Description: zsh configuration file
# Author: Sebastian Sonntag
# Date: 2026-12-30
# License: MIT
#*******************************************************************************

# ------------------------------------------------------------
# 1. Oh My Zsh Configuration
# ------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"

plugins=(
  git
  sudo
  history
  dirhistory
  extract
  cp
  copyfile
  command-not-found
  colorize
  colored-man-pages
  web-search
)

source "$ZSH/oh-my-zsh.sh"

# ------------------------------------------------------------
# 2. General Aliases & Settings
# ------------------------------------------------------------
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'

# Custom scripts from own shell_scripts repo
if [[ -d "$HOME/Code/own/shell_scripts" ]]; then
    alias pull_all_gits="$HOME/Code/own/shell_scripts/pull_all_gits.sh --no-stash"
    alias check_cpu_load="$HOME/Code/own/shell_scripts/check_cpu_load.sh"
else
    echo "shell_scripts repo not cloned to this machine"
fi

# ------------------------------------------------------------
# 3. Platform-Specific Configuration
# ------------------------------------------------------------
if [[ "$OSTYPE" == "darwin"* ]]; then
    # --- macOS ---
    alias ls='ls -G'

    # Keep Homebrew clean
    alias brewup='brew update && brew upgrade && brew cleanup && brew doctor && brew upgrade --cask'

    # Keep MacPorts clean
    alias portup='sudo port selfupdate && sudo port upgrade outdated && sudo port reclaim'

    # Deno
    [[ -d "$HOME/.deno/bin" ]] && export PATH="$HOME/.deno/bin:$PATH"

    # Conda (macOS)
    __conda_setup="$('$HOME/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
    if [[ $? -eq 0 ]]; then
        eval "$__conda_setup"
    elif [[ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]]; then
        . "$HOME/miniconda3/etc/profile.d/conda.sh"
    elif [[ -d "$HOME/miniconda3/bin" ]]; then
        export PATH="$HOME/miniconda3/bin:$PATH"
    fi
    unset __conda_setup

elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # --- Linux (General) ---
    alias ls='ls --color=auto'

    # Distro detection via os-release
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        if [[ "$ID" == "ubuntu" ]]; then
            # --- Ubuntu-Specific ---
            alias sudo_update='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y && sudo apt autoclean && sudo snap refresh'

            sudo_install_auto() {
                local pkg="$1"
                if [[ -z "$pkg" ]]; then
                    echo "Usage: sudo_install_auto <package_name>"
                    return 1
                fi

                if snap info "$pkg" &>/dev/null; then
                    echo "Found '$pkg' as a snap. Installing via snap..."
                    sudo snap install "$pkg"
                else
                    echo "'$pkg' not found as a snap. Installing via apt..."
                    sudo apt update && sudo apt install -y "$pkg"
                fi
            }
        elif [[ "$ID" == "debian" || "$ID_LIKE" == *"debian"* ]]; then
            # --- Other Debian-based Distros ---
            alias sudo_update='sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y && sudo apt autoclean'
        fi
    fi

    # Conda (Linux)
    __conda_setup="$('$HOME/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
    if [[ $? -eq 0 ]]; then
        eval "$__conda_setup"
    elif [[ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]]; then
        . "$HOME/miniconda3/etc/profile.d/conda.sh"
    elif [[ -d "$HOME/miniconda3/bin" ]]; then
        export PATH="$HOME/miniconda3/bin:$PATH"
    fi
    unset __conda_setup
fi
