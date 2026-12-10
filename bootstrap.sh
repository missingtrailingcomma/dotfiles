#!/usr/bin/env bash

function gitCloneIfNotExist() {
  if [[ ! -d $2 ]]; then
    mkdir -p "$2"
    git clone "$1" "$2"
  fi
}

function doIt() {
  local DOTFILES_DIR
  DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
  local OH_MY_ZSH_DIR=~/.oh-my-zsh
  local HOME_BIN_DIR=~/bin

  echo "- creating ~/bin"
  mkdir -p "$HOME_BIN_DIR"

  echo "- symlinking dotfiles"
  local dotfiles=(
    .curlrc
    .editorconfig
    .gitignore
    .hushlogin
    .inputrc
    .vimrc
    .wgetrc
  )
  for file in "${dotfiles[@]}"; do
    ln -sfn "${DOTFILES_DIR}/${file}" "${HOME}/${file}"
  done

  # Merge existing local ~/.vim into repo .vim and symlink
  if [[ -d "${HOME}/.vim" && ! -L "${HOME}/.vim" ]]; then
    echo "- merging existing ~/.vim into ${DOTFILES_DIR}/.vim"
    if command -v rsync &>/dev/null; then
      rsync -a --ignore-existing "${HOME}/.vim/" "${DOTFILES_DIR}/.vim/"
    fi
    rm -rf "${HOME}/.vim"
  fi
  ln -sfn "${DOTFILES_DIR}/.vim" "${HOME}/.vim"

  # Back up any non-symlink ~/.gitconfig before linking repo .gitconfig (with ~/.gitconfig.local include)
  if [[ -f "${HOME}/.gitconfig" && ! -L "${HOME}/.gitconfig" ]]; then
    echo "- backing up existing ~/.gitconfig to ~/.gitconfig.backup (move local overrides to ~/.gitconfig.local)"
    mv "${HOME}/.gitconfig" "${HOME}/.gitconfig.backup"
  fi
  ln -sfn "${DOTFILES_DIR}/.gitconfig" "${HOME}/.gitconfig"

  read -r -p "Should symlink .zshrc? (y/n) " -n 1
  echo ""
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    ln -sfn "${DOTFILES_DIR}/.zshrc" "${HOME}/.zshrc"
  fi

  if ! type brew &>/dev/null; then
    echo "- installing homebrew"
    if [[ "$(uname -s)" == "Darwin" ]]; then
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
      fi

      # ref: https://github.com/atomantic/dotfiles/blob/master/install.sh
      xcode-select --install &> /dev/null
      sudo xcode-select -s /Applications/Xcode.app/Contents/Developer &> /dev/null
      sudo xcodebuild -license accept &> /dev/null
    elif [[ "$(uname -s)" == "Linux" ]]; then
      # ref: https://docs.brew.sh/Homebrew-on-Linux
      git clone https://github.com/Homebrew/brew ~/.linuxbrew/Homebrew
      mkdir -p ~/.linuxbrew/bin
      ln -sf ../Homebrew/bin/brew ~/.linuxbrew/bin/brew
      eval "$(~/.linuxbrew/bin/brew shellenv)"
    fi
  fi

  if type brew &>/dev/null; then
    echo "installing packages"
    "${DOTFILES_DIR}/packages.sh"
  fi

  if [[ ! -d $OH_MY_ZSH_DIR ]]; then
    echo "installing oh-my-zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi

  if [[ -d $OH_MY_ZSH_DIR ]]; then
    echo "- symlinking oh-my-zsh custom config"
    local ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$OH_MY_ZSH_DIR/custom}"
    mkdir -p "${ZSH_CUSTOM_DIR}/themes"
    for file in "${DOTFILES_DIR}"/oh-my-zsh/custom/*.zsh; do
      ln -sfn "$file" "${ZSH_CUSTOM_DIR}/$(basename "$file")"
    done
    for file in "${DOTFILES_DIR}"/oh-my-zsh/custom/themes/*.zsh-theme; do
      ln -sfn "$file" "${ZSH_CUSTOM_DIR}/themes/$(basename "$file")"
    done

    local ZSH_PLUGIN_PATH="${ZSH_CUSTOM_DIR}/plugins"
    gitCloneIfNotExist https://github.com/djui/alias-tips.git "$ZSH_PLUGIN_PATH/alias-tips"
    gitCloneIfNotExist https://github.com/zsh-users/zsh-completions "$ZSH_PLUGIN_PATH/zsh-completions"
    gitCloneIfNotExist https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_PLUGIN_PATH/zsh-syntax-highlighting"
    gitCloneIfNotExist https://github.com/zsh-users/zsh-autosuggestions "$ZSH_PLUGIN_PATH/zsh-autosuggestions"
  fi

  # TODO: set up github as well

  echo "- create other necessary dirs"
  mkdir -p ~/Downloads
  mkdir -p ~/Desktop
  mkdir -p ~/Documents
  mkdir -p ~/Projectx

  echo "- setting up pcontext"
  local PCONTEXT_DIR="${HOME}/Projectx/pcontext"
  if [[ ! -d "$PCONTEXT_DIR" ]]; then
    if ! gh auth status &>/dev/null; then
      gh auth login || return 1
    fi
    gh repo clone missingtrailingcomma/pcontext "$PCONTEXT_DIR" || return 1
  fi
  bash "${PCONTEXT_DIR}/setup.sh" || return 1

  if [[ "$(uname -s)" == "Darwin" ]]; then
    echo "[AI] Run ./macos.sh to tune macos default"
  fi

  echo "- check bootstrap.sh to set up github, https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent"
  # ssh-keygen -t ed25519 -C "trailingcomma@gmail.com"

  echo -e "\nDone done."

  # Switch to using brew-installed zsh as default shell
  if type brew &>/dev/null; then
    local BREW_ZSH
    BREW_ZSH="$(brew --prefix)/bin/zsh"
    if [[ -x "$BREW_ZSH" ]] && [[ "$SHELL" != "$BREW_ZSH" ]]; then
      echo "- switching to zsh"
      grep -qxF "$BREW_ZSH" /etc/shells || echo "$BREW_ZSH" | sudo tee -a /etc/shells
      chsh -s "$BREW_ZSH"
    fi
  fi
}

read -r -p "This may overwrite/symlink existing files in your home directory. Are you sure? (y/n) " -n 1
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
  doIt
fi
unset doIt
