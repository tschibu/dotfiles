#!/usr/bin/env bash

set -e

# this runs the no-op command 'true' as super user in order to prompt for the password in the beginning
sudo true


function brew-install {
    local FORMULA=$1
    local INSTALL_GUARD_PATH=$2
    local NAME=$3

    if [ "$2" == "" ]
    then
        INSTALL_GUARD_PATH=/opt/homebrew/bin/${FORMULA}
    fi

    if [ "$3" == "" ]
    then
        NAME=${FORMULA}
    fi

    echo "📦 Installing ${NAME} (brew) ..."

    if [ -f "${INSTALL_GUARD_PATH}" ]
    then
        echo "  🆗 ${NAME} already installed"
        return
    fi

    # main installation
    brew install --quiet "${FORMULA}"

    echo "  ✅ ${NAME} installed"
}

function brew-cask-install {
    local FORMULA=$1
    local NAME=$1

    echo "📦 Installing ${NAME} (brew via cask) ..."

    if brew list ${NAME} &>/dev/null; then
        echo " 🆗 ${NAME} is already installed"
        return
    fi

    # main installation
    brew install --cask --quiet "${FORMULA}"

    echo "  ✅ ${NAME} installed"
}

echo "📦 Installing Homebrew ..."
if [ ! -f "/opt/homebrew/bin/brew" ]
then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo "  ✅ Homebrew installed"
else
    echo "  🆗 Homebrew already installed"
fi

# disable a few Homebrew features as they don't make sense during onboarding
export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_INSTALL_CLEANUP=1

#
# brew-install <formula> <install_guard_path> <name>
#

# tools (cli tools)
brew-install ansible
brew-install argocd
brew-install dos2unix
brew-install ffmpeg
brew-install git
brew-install glab
brew-install helm
brew-install htop
brew-install jq
brew-install kubectl
brew-install kubeseal
brew-install kustomize
brew-install lua
brew-install nmap
brew-install node
brew-install openshift-cli
brew-install pinentry-mac
brew-install pre-commit
brew-install skopeo
brew-install telnet
brew-install tmux
brew-install tree
brew-install watch
brew-install wget
brew-install yamllint
brew-install yq
brew-install zsh
brew-install zsh-syntax-highlighting

# programming languages and frameworks
brew-install go


# brew-cask-install <formula>
brew-cask-install appcleaner
brew-cask-install boop
brew-cask-install brave-browser
brew-cask-install github-copilot-app
brew-cask-install google-earth-pro
brew-cask-install iterm2
brew-cask-install itsycal
brew-cask-install jabra-direct
brew-cask-install karabiner-elements
brew-cask-install keepassxc
brew-cask-install keystore-explorer
brew-cask-install kiro
brew-cask-install miro
brew-cask-install pdf-expert
brew-cask-install podman-desktop
brew-cask-install raycast
brew-cask-install signal
brew-cask-install sonos
brew-cask-install spotify
brew-cask-install teamviewer
brew-cask-install telegram
brew-cask-install the-unarchiver
brew-cask-install tuxera-ntfs
brew-cask-install visual-studio-code
brew-cask-install vlc
brew-cask-install webex
brew-cask-install whatsapp
brew-cask-install wifiman
brew-cask-install windows-app

# kpt
brew tap kptdev/kpt https://github.com/kptdev/kpt.git
brew-install kpt

# 🦙 Alpaca Proxy
brew tap samuong/alpaca
brew install samuong/alpaca/alpaca
