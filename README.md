# Shen's dotfiles

## Get Started

```sh
git clone https://github.com/missingtrailingcomma/dotfiles.git && cd dotfiles && source bootstrap.sh
```

To update, `cd` into your local `dotfiles` repository and then:

```sh
source bootstrap.sh
```

## Overview

`bootstrap.sh` sets up a few things:

- rsync various dotfiles
- install `homebrew` and CLI/GUI tools via `brew.sh` (including `uv`, `deno`, and `spotdl` on macOS)
- install `oh-my-zsh` along with custom plugins and config
- make Homebrew `zsh` the default shell
- configure `git`
- create `~/Projectx` and standard home directories
- remind you to run `./macos.sh` to apply macOS defaults

## Credit

https://github.com/mathiasbynens/dotfiles
