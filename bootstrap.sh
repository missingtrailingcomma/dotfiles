#!/usr/bin/env bash

function gitCloneIfNotExist() {
  if [[ ! -d $2 ]]; then
    mkdir -p $2
    git clone $1 $2
  fi
}

function doIt() {
  local OH_MY_ZSH_DIR=~/.oh-my-zsh;
  local HOME_BIN_DIR=~/bin;
  local GIT_AUTHOR_NAME="Yizheng Shen"
  local GIT_AUTHOR_EMAIL="trailingcomma@gmail.com"

  echo "- creating ~/bin"
  mkdir -p $HOME_BIN_DIR

  echo "- rsyncing dot files"
  rsync --exclude ".git/" \
    --exclude ".DS_Store" \
    --exclude ".vscode" \
    --exclude "oh-my-zsh" \
    --exclude "init" \
    --exclude "macos.sh" \
    --exclude "bootstrap.sh" \
    --exclude "brew.sh" \
    --exclude ".zshrc" \
    --exclude "README.md" \
    --exclude "LICENSE-MIT.txt" \
    -avh --no-perms . ~ &>/dev/null;

  read -p "Should rsync .zshrc? (y/n) " -n 1
  echo ""
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    rsync -avh --no-perms ".zshrc" ~ &>/dev/null;
    source ~/.zshrc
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
      xcode-select --install 2>&1 > /dev/null
      sudo xcode-select -s /Applications/Xcode.app/Contents/Developer 2>&1 > /dev/null
      sudo xcodebuild -license accept 2>&1 > /dev/null
    elif [[ "$(uname -s)" == "Linux" ]]; then
      # ref: https://docs.brew.sh/Homebrew-on-Linux
      git clone https://github.com/Homebrew/brew ~/.linuxbrew/Homebrew
      mkdir -p ~/.linuxbrew/bin
      ln -sf ../Homebrew/bin/brew ~/.linuxbrew/bin/brew
      eval "$(~/.linuxbrew/bin/brew shellenv)"
    fi
  fi

  if type brew &>/dev/null; then
    echo "installing homebrew formulas"
    ./brew.sh;
  fi

  if [[ ! -d $OH_MY_ZSH_DIR ]]; then
    echo "installing oh-my-zsh";
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi

  if [[ -d $OH_MY_ZSH_DIR ]]; then
    echo "- rsyncing oh-my-zsh config"
    rsync --exclude ".DS_Store" \
      --exclude ".vscode" \
      -avh --no-perms ./oh-my-zsh/* ~/.oh-my-zsh &>/dev/null;

    local ZSH_PLUGIN_PATH=${ZSH_CUSTOM:-$OH_MY_ZSH_DIR/custom}/plugins
    gitCloneIfNotExist https://github.com/djui/alias-tips.git $ZSH_PLUGIN_PATH/alias-tips
    gitCloneIfNotExist https://github.com/zsh-users/zsh-completions $ZSH_PLUGIN_PATH/zsh-completions
    gitCloneIfNotExist https://github.com/zsh-users/zsh-syntax-highlighting.git $ZSH_PLUGIN_PATH/zsh-syntax-highlighting
    gitCloneIfNotExist https://github.com/zsh-users/zsh-autosuggestions $ZSH_PLUGIN_PATH/zsh-autosuggestions
  fi

  echo "- setting up git"
  git config --global user.name "$GIT_AUTHOR_NAME"
  git config --global user.email "$GIT_AUTHOR_EMAIL"
  git config --global core.excludesfile ~/.gitignore

  # TODO: set up github as well

  echo "- create other necessary dirs"
  mkdir -p ~/Downloads
  mkdir -p ~/Desktop
  mkdir -p ~/Documents
  mkdir -p ~/Projectx

  # pushd ~/Projectx
  # git clone git@github.com:missingtrailingcomma/dotfiles.git
  # popd

  if [[ "$(uname -s)" == "Darwin" ]]; then
    echo "[AI] Run ./macos.sh to tune macos default"
  fi

  echo "- check bootstrap.sh to set up github, https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent"
  # ssh-keygen -t ed25519 -C "trailingcomma@gmail.com"

  echo -e "\nDone done."

  # Switch to using brew-installed zsh as default shell
  if type brew &>/dev/null; then
    local BREW_ZSH="$(brew --prefix)/bin/zsh"
    if [[ -x "$BREW_ZSH" ]] && [[ "$SHELL" != "$BREW_ZSH" ]]; then
      echo "- switching to zsh"
      grep -qxF "$BREW_ZSH" /etc/shells || echo "$BREW_ZSH" | sudo tee -a /etc/shells;
      chsh -s "$BREW_ZSH";
    fi
  fi;
}

read -p "This may overwrite existing files in your home directory. Are you sure? (y/n) " -n 1
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
  doIt
fi
unset doIt
