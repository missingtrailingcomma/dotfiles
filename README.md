# Shen's dotfiles

## Get Started

On a fresh machine:

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/missingtrailingcomma/dotfiles/master/install.sh)"
```

To update, `cd` into your local `dotfiles` repository and then:

```sh
source bootstrap.sh
```

## Overview

`install.sh` installs Homebrew and `gh`, authenticates GitHub, clones this repo into `~/Projectx/dotfiles`, and runs `bootstrap.sh`.

`bootstrap.sh` sets up a few things:

- symlink dotfiles (`.vimrc`, `.zshrc`, `.gitconfig`, `.vim/`, and `oh-my-zsh/custom/*`) into `~`
- install `homebrew` and CLI/GUI tools via `Brewfile` and `packages.sh` (including `uv`, `deno`, `spotdl`, and `mas` on macOS)
- install `oh-my-zsh` along with custom plugins and config
- make Homebrew `zsh` the default shell
- create `~/Projectx` and standard home directories
- clone `pcontext` into `~/Projectx/pcontext` using `gh` and run its `setup.sh`
- remind you to run `./macos.sh` to apply macOS defaults

## Credit

https://github.com/mathiasbynens/dotfiles
