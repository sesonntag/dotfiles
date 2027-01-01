#!/bin/zsh
#
#*******************************************************************************
# Title: zshrc
# Description: zsh configuration file
# Author: Sebastian Sonntag
# Date: 2027-01-01
# License: MIT
#*******************************************************************************

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load.
#ZSH_THEME="robbyrussell"
ZSH_THEME="af-magic"

# Uncomment the following line to enable command auto-correction.
ENABLE_CORRECTION="false"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

# Load following plugins. Add wisely, as too many plugins slow down shell startup.
plugins=(
    colored-man-pages
    colorize
    command-not-found
    copyfile
    cp
    dirhistory
    extract
    git
    history
    sudo
    web-search
)

# Extend PATH safely without overwriting system defaults
export PATH="/usr/local/bin:$PATH"

# Extend PATH for bin folder in dotfiles safely without overwriting system defaults
export PATH="$HOME/Code/own/dotfiles/bin:/usr/local/bin:$PATH"

# Add deno completions to FPATH BEFORE oh-my-zsh runs compinit
if [[ "$OSTYPE" == "darwin"* ]] && [[ -d "$HOME/.zsh/completions" ]]; then
    if [[ ":$FPATH:" != *":$HOME/.zsh/completions:"* ]]; then
        export FPATH="$HOME/.zsh/completions:$FPATH"
    fi
fi

# Source oh-my-zsh
source "$ZSH/oh-my-zsh.sh"


##############################
# General aliases & settings #
##############################

# Go to dotfiles repo
alias dot='cd "$DOTFILES_DIR"'

# Weather forecasts
alias weather='curl http://wttr.in/'
alias weather_in_oberagger='curl http://wttr.in/Eckenhagen'
alias weather_in_hebsack='curl http://wttr.in/Hebsack'

# Safer / more verbose file operations
alias ln='ln -v'
alias mkdir='mkdir -p'

# Count files, links, and directories recursively
alias content='for t in files links directories; do printf "%7d %s\n" $(find . -type ${t:0:1} 2>/dev/null | wc -l) $t; done'

# Editors
alias emacs='emacs -nw'
#alias vim='nvim'
alias mic='micro'
export EDITOR='micro'

# yt-dlp alias
alias yt_dlp_best='yt-dlp -S res,codec:h264,codec:aac --merge-output-format mkv --cookies-from-browser edge'

# Custom script aliases (scripts are in PATH via dotfiles/bin)
alias pull_all_gits='pull_all_gits.sh --no-stash'
alias check_cpu_load='check_cpu_load.sh'

# Oh My Zsh updates
alias omz_update='omz update'

# Alias for using user's vim setup when being root/sudo
alias rvim='sudo -E vim'

# Define the command line language
export LANG=en_US.UTF-8


###################################
# Operating system related stuff  #
###################################

# --- macOS specific parts ---
if [[ "$OSTYPE" == "darwin"* ]]; then

    # Initialize Homebrew (Apple Silicon & Intel compatible)
    if [[ -x "/opt/homebrew/bin/brew" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x "/usr/local/bin/brew" ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi

    # macOS specific paths
    export PATH="/usr/local/sbin:/opt/X11/bin:/Library/TeX/texbin:$PATH"

    # Colored ls for BSD/macOS
    alias ls='ls -G'
    alias la='ls -AG'
    alias ll='ls -alhG'
    alias lt='ls -althG'

    # Keep Homebrew clean
    alias brew_update='brew update && brew upgrade && brew cleanup && brew doctor && brew upgrade --cask'

    # Keep Macports clean
    alias port_update='sudo port selfupdate && sudo port upgrade outdated && sudo port reclaim'

    # Use Homebrew ctags if installed
    if command -v brew >/dev/null 2>&1 && [[ -x "$(brew --prefix)/bin/ctags" ]]; then
        alias ctags="$(brew --prefix)/bin/ctags"
    fi

    # >>> conda initialize >>>
    __conda_setup="$("$HOME/.opt/miniconda3/bin/conda" 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    else
        if [ -f "$HOME/.opt/miniconda3/etc/profile.d/conda.sh" ]; then
            . "$HOME/.opt/miniconda3/etc/profile.d/conda.sh"
        else
            export PATH="$HOME/.opt/miniconda3/bin:$PATH"
        fi
    fi
    unset __conda_setup
    # <<< conda initialize <<<

# --- Linux specific parts ---
else

    # Colored ls for GNU/Linux
    alias ls='ls --color=auto'
    alias la='ls -A --color=auto'
    alias ll='ls -alh --color=auto'
    alias lt='ls -alth --color=auto'

    # Check Linux distro
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS=$NAME
        VER=$VERSION_ID
    fi

    # Project environment variable
    export PMDTECPY="$HOME/Code/calvados/chiffre/40_Code"

    if [[ "$OS" == "Ubuntu"* ]]; then
        # Update APT packages + Snaps
        alias sudo_update='sudo apt update && sudo apt full-upgrade && sudo apt autoremove && sudo apt autoclean && sudo apt clean && sudo snap refresh'

        # Install preferring Snap, falling back to APT
        sudo_install_auto() {
            if [[ $# -eq 0 ]]; then
                echo "Usage: sudo_install_auto <package1> [package2 ...]"
                return 1
            fi

            for pkg in "$@"; do
                if snap info "$pkg" >/dev/null 2>&1; then
                    echo "--> Snap für '$pkg' gefunden. Installiere via Snap..."
                    sudo snap install "$pkg"
                else
                    echo "--> Kein Snap für '$pkg' gefunden. Weiche auf APT aus..."
                    sudo apt install "$pkg"
                fi
            done
        }

    elif [[ "$OS" == "Debian"* || "$OS" == "LMDE"* || "$OS" == "Linux Mint"* ]]; then
        alias sudo_update='sudo apt update && sudo apt full-upgrade && sudo apt autoremove && sudo apt autoclean && sudo apt clean'

    elif [[ "$OS" == "Fedora"* || "$OS" == "Rocky Linux"* ]]; then
        alias sudo_update='sudo dnf update --refresh && sudo dnf autoremove && sudo dnf clean all'

    elif [[ "$OS" == "openSUSE Leap"* ]]; then
        alias sudo_update='sudo zypper refresh && sudo zypper update'

    else
        echo "OS not determined ($OS) - some aliases cannot be defined accordingly"
    fi

    # >>> conda initialize >>>
    __conda_setup="$("$HOME/.opt/miniconda3/bin/conda" 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    else
        if [ -f "$HOME/.opt/miniconda3/etc/profile.d/conda.sh" ]; then
            . "$HOME/.opt/miniconda3/etc/profile.d/conda.sh"
        else
            export PATH="$HOME/.opt/miniconda3/bin:$PATH"
        fi
    fi
    unset __conda_setup
    # <<< conda initialize <<<

fi
