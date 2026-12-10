#!/usr/bin/env bash
# ref: https://mths.be/macos

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Close any open System Settings panes to prevent them from overriding settings
osascript -e 'tell application "System Settings" to quit'

# Ask for the administrator password upfront
sudo -v

# Keep-alive: update existing `sudo` time stamp until `macos.sh` has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

###############################################################################
# General UI/UX                                                               #
###############################################################################

# Enable automatic Light/Dark appearance and auto-hide menu bar
defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"
defaults write NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically -bool true
defaults write NSGlobalDomain _HIHideMenuBar -bool true

# Show scrollbars only when scrolling
defaults write NSGlobalDomain AppleShowScrollBars -string "WhenScrolling"

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Automatically quit printer app once the print jobs complete
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Disable the "Are you sure you want to open this application?" dialog
defaults write com.apple.LaunchServices LSQuarantine -bool false

# Remove duplicates in the "Open With" menu
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -kill -r -domain local -domain system -domain user

# Display ASCII control characters using caret notation in standard text views
defaults write NSGlobalDomain NSTextShowsControlCharacters -bool true

# Disable Resume system-wide
defaults write com.apple.systempreferences NSQuitAlwaysKeepsWindows -bool false

# Reveal IP address, hostname, OS version, etc. when clicking the clock in the login window
sudo defaults write /Library/Preferences/com.apple.loginwindow AdminHostInfo HostName

###############################################################################
# Trackpad, keyboard, and locale                                              #
###############################################################################

# Trackpad: enable tap to click for this user and for the login screen
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Enable full keyboard access for all controls (e.g. Tab in modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Set a fast keyboard repeat rate
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Disable automatic capitalization, smart dashes/quotes, double-space period, and spell correction
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool false

# Set language and text formats
defaults write NSGlobalDomain AppleLanguages -array "en" "zh-Hans-CA"
defaults write NSGlobalDomain AppleLocale -string "en_001@currency=cad;rg=cazzzz"
defaults write NSGlobalDomain AppleMeasurementUnits -string "Centimeters"
defaults write NSGlobalDomain AppleMetricUnits -bool true

# Show language menu in the top right corner of the boot screen
sudo defaults write /Library/Preferences/com.apple.loginwindow showInputMenu -bool true

# Disable Spotlight Cmd + Space shortcut and hide Siri menu bar icon
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 '<dict><key>enabled</key><integer>0</integer></dict>'
defaults write com.apple.Siri StatusMenuVisible -bool false

# Remap CapsLock -> Control for connected keyboards
keyboard_ids=()
while read -r vid pid; do
  if (( vid > 0 && pid > 0 )); then
    keyboard_ids+=("$((vid))-$((pid))-0")
  fi
done < <(hidutil list 2>/dev/null | awk '$4 == 1 && $5 == 6 && $1 ~ /^0x[0-9a-fA-F]+$/ && $2 ~ /^0x[0-9a-fA-F]+$/ { print $1, $2 }' | sort -u)

if (( ${#keyboard_ids[@]} == 0 )); then
  vendor_id=$(ioreg -n IOHIDKeyboard -r | awk -F'= ' '/VendorID/ {print $2; exit}')
  product_id=$(ioreg -n IOHIDKeyboard -r | awk -F'= ' '/ProductID/ {print $2; exit}')
  if [[ -n "$vendor_id" && -n "$product_id" ]]; then
    keyboard_ids+=("${vendor_id}-${product_id}-0")
  fi
fi

for keyboard_id in "${keyboard_ids[@]}"; do
  defaults -currentHost write -g "com.apple.keyboard.modifiermapping.${keyboard_id}" -array '
<dict>
  <key>HIDKeyboardModifierMappingDst</key>
  <integer>30064771300</integer>
  <key>HIDKeyboardModifierMappingSrc</key>
  <integer>30064771129</integer>
</dict>'
done

###############################################################################
# Screen                                                                      #
###############################################################################

# Require password immediately after sleep or screen saver begins
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

# Save screenshots to iCloud Drive Downloads
ICLOUD_DOWNLOADS="${HOME}/Library/Mobile Documents/com~apple~CloudDocs/Downloads"
if [[ -d "${HOME}/Library/Mobile Documents/com~apple~CloudDocs" ]]; then
  mkdir -p "${ICLOUD_DOWNLOADS}"
fi
defaults write com.apple.screencapture location -string "${ICLOUD_DOWNLOADS}"

# Enable HiDPI display modes (requires restart)
sudo defaults write /Library/Preferences/com.apple.windowserver DisplayResolutionEnabled -bool true

###############################################################################
# Finder                                                                      #
###############################################################################

# Allow quitting Finder via Cmd + Q
defaults write com.apple.finder QuitMenuItem -bool true

# Set iCloud Drive Downloads as the default location for new Finder windows
defaults write com.apple.finder NewWindowTarget -string "PfLo"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/Library/Mobile%20Documents/com~apple~CloudDocs/Downloads/"

# Hide external hard drives on the Desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false

# Show all filename extensions, status bar, path bar, POSIX path in title, folders first
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Use list view in all Finder windows by default
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Disable the warning before emptying the Trash and auto-remove items after 30 days
defaults write com.apple.finder WarnOnEmptyTrash -bool false
defaults write com.apple.finder FXRemoveOldTrashItems -bool true

###############################################################################
# Dock & Window Manager                                                       #
###############################################################################

# Position Dock on the left, set icon size to 128px, auto-hide, hide recents, translucent hidden apps
defaults write com.apple.dock orientation -string "left"
defaults write com.apple.dock tilesize -int 128
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock showhidden -bool true

# Disable tiled window margins and hide desktop icons and widgets
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
defaults write com.apple.WindowManager HideDesktop -bool true
defaults write com.apple.WindowManager StandardHideDesktopIcons -bool true
defaults write com.apple.WindowManager StandardHideWidgets -bool true

# Reset Launchpad
find "${HOME}/Library/Application Support/Dock" -name "*-*.db" -maxdepth 1 -delete

###############################################################################
# Terminal, Time Machine, TextEdit, Software Update, & Apps                   #
###############################################################################

# Only use UTF-8 in Terminal.app and use custom startup profile
defaults write com.apple.terminal StringEncodings -array 4
defaults write com.apple.terminal "Startup Window Settings" -string $'_\xc2\xa0bvc'
defaults write com.apple.terminal NewWindowSettingsBehavior -int 2

# Prevent Time Machine from prompting to use new hard drives as backup volume
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

# Use plain text mode for new TextEdit documents and UTF-8 by default
defaults write com.apple.TextEdit RichText -int 0
defaults write com.apple.TextEdit PlainTextEncodingForWrite -int 4

# Enable automatic update checks, downloads, critical installs, and App Store auto-update
defaults write com.apple.SoftwareUpdate AutomaticCheckEnabled -bool true
defaults write com.apple.SoftwareUpdate AutomaticDownload -int 1
defaults write com.apple.SoftwareUpdate CriticalUpdateInstall -int 1
defaults write com.apple.commerce AutoUpdate -bool true
defaults write com.apple.commerce AutoUpdateRestartRequired -bool true

# Prevent Photos from opening automatically when devices are plugged in
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

# Disable automatic emoji/smart-quote/spell-check substitutions in Messages
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "automaticEmojiSubstitutionEnablediMessage" -bool false
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "automaticQuoteSubstitutionEnabled" -bool false
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "continuousSpellCheckingEnabled" -bool false

# Rectangle.app config
mkdir -p "${HOME}/Library/Application Support/Rectangle"
cp -f "${SCRIPT_DIR}/init/RectangleConfig.json" "${HOME}/Library/Application Support/Rectangle/RectangleConfig.json" 2> /dev/null

###############################################################################
# Kill affected applications                                                  #
###############################################################################

for app in \
  "Activity Monitor" \
  "Calendar" \
  "cfprefsd" \
  "Contacts" \
  "Dock" \
  "Finder" \
  "Mail" \
  "Messages" \
  "Photos" \
  "Safari" \
  "SystemUIServer" \
  "Terminal"; do
  killall "${app}" &> /dev/null
done
echo "Done. Note that some of these changes require a logout/restart to take effect."
