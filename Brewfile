# Shell & completion
brew "zsh"
brew "zsh-completions"

# GNU / CLI utilities (keep GNU sed as `gsed` so macOS BSD `sed` isn't shadowed)
brew "coreutils"
brew "moreutils"
brew "findutils"
brew "gnu-sed"
brew "wget"

# Dev & system tools
brew "go"
brew "git"
brew "gh"
brew "shellcheck"
brew "vim"
brew "grep"
brew "openssh"
brew "screen"

# Useful binaries
tap "missingtrailingcomma/gummybear"
brew "exiv2"
brew "missingtrailingcomma/gummybear/gummybear"
brew "ssh-copy-id"
brew "tree"
brew "fzf"
brew "ffmpeg"

# Languages & package managers
brew "node"
brew "deno"
brew "uv"

# Download & archive
brew "yt-dlp"
brew "aria2"
brew "monolith"

if OS.mac?
  tap "steipete/tap"
  tap "tw93/tap"

  # Mac App Store CLI & cleanup
  brew "mas"
  brew "tw93/tap/mole"

  # macOS messaging & reminders
  brew "steipete/tap/imsg"
  brew "steipete/tap/remindctl"

  # System & files
  cask "rectangle"
  cask "keka"
  cask "wetype"

  # Media
  cask "embyserver"
  cask "vlc"

  # Dev & browser
  cask "antigravity"
  cask "google-chrome"
  cask "visual-studio-code"
  cask "orbstack"

  # Notes, storage & networking
  cask "google-drive"
  cask "notion"
  cask "tailscale-app"
end
