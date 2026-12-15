# Brewfile: every app and tool install_packages.sh installs (Homebrew + Mac App Store)
#
#   install everything:          brew bundle --file=Brewfile
#   what's missing on this Mac:  brew bundle check --verbose --file=Brewfile
#   installed but NOT listed:    brew bundle cleanup --file=Brewfile   (only lists; --force uninstalls)
#
# `brew bundle` keeps going when one entry fails and lists the failures at the end,
# so one broken cask or an App Store sign-in problem doesn't stop the whole setup.

# DEVELOPMENT TOOLS ##########################################################
## Mac App Store CLI (needed for the `mas` lines below; you must be signed in to the App Store)
brew "mas"

## Github CLI
brew "gh"

## Python (see the PYTHON section in .zshrc for how these fit together)
brew "python3"     # latest Python 3: the alias always points at the newest release
brew "uv"          # fast package/project manager; can also install Python versions
brew "pyenv"       # Python version manager, the Python equivalent of nvm
### pyenv builds Python from source, so it needs these libraries
brew "openssl"
brew "readline"
brew "sqlite"
brew "xz"
brew "tcl-tk"
brew "libb2"
brew "zstd"

## Data Science Environments
cask "miniconda"

## Languages
brew "r"

## Cloud
brew "awscli"

## IDEs
cask "visual-studio-code"
cask "grok-build-app" # Cursor (rebranded "Grok Build"; cask renamed from "cursor")

### JETBRAINS
cask "pycharm"
cask "datagrip"
cask "webstorm"

## Terminals
brew "tmux"
cask "ghostty" # (replaced iTerm2)
cask "supacode"
brew "tree"

## API
cask "postman" # (replaced Paw - purchased by RapidAPI)

## Containers
cask "docker-desktop" # (cask renamed from "docker")

## Database
brew "redis"
brew "postgresql@17"
cask "postico"

## AI
brew "ollama"
cask "lm-studio"
cask "claude"
cask "claude-code"
cask "herdr-app" # Herdr desktop app for coding agents (herdr.dev); the "herdr" formula is the terminal version

# GENERAL MACOS APPLICATIONS ##################################################
## Cloud File Storage
cask "onedrive"
cask "google-drive"

## MacOS Monitor
cask "stats"
brew "btop" # terminal resource monitor

## Networking / VPN
cask "tailscale-app" # (GUI app; the "tailscale" formula is CLI only)

## Screen Blue Light Management
cask "flux-app"

## Password Management
cask "1password"

# Browsers
cask "google-chrome"

## Communication
cask "slack"
cask "zoom"
cask "discord"
cask "whatsapp"
cask "microsoft-teams"

## Email
### V1 - Postbox - purchased by eM Client and shut down sales/operations/development/support
###                as of December 22, 2024
# cask "postbox"

### V2 - Thunderbird - is favored for its **open source** nature, extensive customization
###                    through add-ons, strong privacy features, and multi-platform support
cask "thunderbird"

### V3 - eM Client - eM Client is praised for its modern interface, intuitive design, and user-friendly setup
# cask "emclient"

### V4 (School - IU Bloomington - Luddy School of Informatics, Computing, and Engineering)
cask "microsoft-outlook"

## Microsoft Office Products
cask "microsoft-word"
cask "microsoft-excel"
cask "microsoft-powerpoint"

## Note Taking
cask "obsidian"

## Whiteboard / Diagramming
cask "tldraw" # tldraw office

## Flash Cards
cask "anki"

## Dictation
cask "anomaly-hex" # Hex (replaced superwhisper; cask renamed from "kitlangton-hex")

## Calculator
cask "numi"

## Wallpapers
mas "Unsplash Wallpapers", id: 1284863847

## Video Conversion
mas "Smart Converter", id: 447513724 # (replaced 1-Click Video Converter)

## Finance
cask "ledger-wallet" # (cask renamed from "ledger-live")

## Music
cask "spotify"
mas "Elpy", id: 1440013765

## Video Games
cask "steam"
