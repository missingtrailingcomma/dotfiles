#!/usr/bin/env bash

# Make sure we're using the latest Homebrew.
brew update
brew upgrade

BREW_PREFIX="$(brew --prefix)"

# Shell & completion
brew install zsh zsh-completions

# GNU / CLI utilities (keep GNU sed as `gsed` so macOS BSD `sed` isn't shadowed)
brew install coreutils
ln -sf "${BREW_PREFIX}/bin/gsha256sum" "${BREW_PREFIX}/bin/sha256sum"
brew install moreutils
brew install findutils
brew install gnu-sed
brew install wget

# Dev & system tools
brew install go
brew install git
brew install vim
brew install grep
brew install openssh
brew install screen

# Useful binaries
brew install exiv2
brew install ssh-copy-id
brew install tree
brew install fzf
yes | "${BREW_PREFIX}/opt/fzf/install"
brew install ffmpeg

# Languages & package managers
brew install node
brew install python@3.12
brew install pipx

# Download & archive
brew install yt-dlp
brew install aria2
brew install monolith

if [[ "$(uname -s)" == "Darwin" ]]; then
  # Mac App Store CLI & cleanup
  brew install mas
  brew install tw93/tap/mole

  # System & files
  brew install rectangle --cask
  brew install keka --cask

  # Media
  brew install vlc --cask
  pipx install spotdl --python python3.12 --force

  # Dev
  brew install visual-studio-code --cask
  brew install orbstack --cask

  # Notes & networking
  brew install notion --cask
  brew install tailscale-app --cask

  # Mac App Store apps
  mas lucky WeChat
  mas install 1432731683 # Adblock Plus for Safari ABP
fi

brew cleanup
