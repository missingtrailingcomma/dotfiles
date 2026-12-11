#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Make sure we're using the latest Homebrew and install/upgrade from Brewfile.
brew update
brew upgrade
brew bundle --file="${SCRIPT_DIR}/Brewfile"

BREW_PREFIX="$(brew --prefix)"
ln -sf "${BREW_PREFIX}/bin/gsha256sum" "${BREW_PREFIX}/bin/sha256sum"
"${BREW_PREFIX}/opt/fzf/install" --key-bindings --completion --no-update-rc

if [[ "$(uname -s)" == "Darwin" ]]; then
  uv tool install --upgrade spotdl
  uv tool install --upgrade pricehist

  # Mac App Store apps (kept outside Brewfile since mas requires App Store GUI login)
  mas install 836500024 # WeChat
  mas install 1432731683 # Adblock Plus for Safari ABP
fi

brew cleanup
