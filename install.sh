#!/usr/bin/env bash
set -euo pipefail

if ! command -v brew &>/dev/null; then
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  elif [[ -x "${HOME}/.linuxbrew/bin/brew" ]]; then
    eval "$("${HOME}/.linuxbrew/bin/brew" shellenv)"
  fi
fi

if ! command -v brew &>/dev/null; then
  echo "- installing homebrew"
  if [[ "$(uname -s)" == "Darwin" ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  elif [[ "$(uname -s)" == "Linux" ]]; then
    git clone https://github.com/Homebrew/brew "${HOME}/.linuxbrew/Homebrew"
    mkdir -p "${HOME}/.linuxbrew/bin"
    ln -sf ../Homebrew/bin/brew "${HOME}/.linuxbrew/bin/brew"
    eval "$("${HOME}/.linuxbrew/bin/brew" shellenv)"
  fi
fi

if ! command -v gh &>/dev/null; then
  echo "- installing gh"
  brew install gh
fi

if ! gh auth status &>/dev/null; then
  echo "- authenticating gh"
  gh auth login
fi

DOTFILES_DIR="${HOME}/Projectx/dotfiles"
mkdir -p "${HOME}/Projectx"
if [[ ! -d "$DOTFILES_DIR" ]]; then
  echo "- cloning dotfiles to ${DOTFILES_DIR}"
  gh repo clone missingtrailingcomma/dotfiles "$DOTFILES_DIR"
fi

exec bash "${DOTFILES_DIR}/bootstrap.sh"
