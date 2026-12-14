#!/usr/bin/env bash

# Reference:
#      https://macos-defaults.com/screenshots/location.html#set-to-desktop-default-value

#######################################
# Configure macOS settings
#######################################

## DOCK settings
defaults write com.apple.dock "orientation" -string "bottom" \
    && defaults write com.apple.dock "tilesize" -int "36" \
    && defaults write com.apple.dock "autohide" -bool "true" \
    && defaults write com.apple.dock "show-recents" -bool "false" \
    && killall Dock

## SCREENSHOTS settings
# Define the desired screenshots directory
screenshots_dir="${HOME}/Documents/screenshots"

# Create the directory if it doesn't exist (must come after the variable is set)
mkdir -p "${screenshots_dir}"

# Set the screencapture location preference
defaults write com.apple.screencapture "location" -string "${screenshots_dir}" \
    && killall SystemUIServer

## FINDER settings
defaults write com.apple.finder "AppleShowAllFiles" -bool "true" \
    && defaults write com.apple.finder "ShowPathbar" -bool "true" \
    && defaults write com.apple.finder "ShowStatusBar" -bool "true" \
    && defaults write com.apple.finder "FXPreferredViewStyle" -string "Nlsv" \
    && killall Finder

## APPEARANCE + INPUT settings (fully apply after logging out and back in)
defaults write NSGlobalDomain "AppleInterfaceStyle" -string "Dark" \
    && defaults write NSGlobalDomain "com.apple.mouse.scaling" -float "2.5"

## WINDOW MANAGER settings
# HideDesktop: hide desktop icons
# EnableTiledWindowMargins: false = no gaps between tiled windows
defaults write com.apple.WindowManager "HideDesktop" -bool "true" \
    && defaults write com.apple.WindowManager "EnableTiledWindowMargins" -bool "false" \
    && killall WindowManager

## MENU BAR CLOCK: "Mon 14 Dec 14:05:09" (date only when there's room)
# macOS 13+ ignores the old DateFormat string, so set each piece separately.
# ShowDate: 0 = when space allows, 1 = always, 2 = never
defaults write com.apple.menuextra.clock "ShowDayOfWeek" -bool "true" \
    && defaults write com.apple.menuextra.clock "ShowDate" -int "0" \
    && defaults write com.apple.menuextra.clock "ShowSeconds" -bool "true" \
    && defaults write com.apple.menuextra.clock "Show24Hour" -bool "true" \
    && defaults write NSGlobalDomain "AppleICUForce24HourTime" -bool "true" \
    && killall ControlCenter

# Print completion message
echo "macOS customization completed."
