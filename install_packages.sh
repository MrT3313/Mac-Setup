#!/usr/bin/env bash
set -e # exit script immediately if any command fails (except where handled below)

# Absolute path to this repo, so the Brewfile is found no matter where this is called from
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Prepping Package Install..."

# INSTALL HOMEBREW ###########################################################
###############################################################################
if ! command -v brew &>/dev/null; then
    echo "Installing Homebrew..."

    if /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
        echo "Homebrew installation completed."
    else
        echo "Error: Homebrew installation failed!" >&2
        exit 1
    fi
else
    echo "Homebrew is already installed."
fi

## Put brew on PATH for the rest of this script (a fresh install isn't on PATH yet),
## and add it to ~/.zprofile so every future login shell finds it too.
## HOMEBREW_PREFIX defaults to /opt/homebrew (Apple Silicon); tests/check.sh overrides it.
BREW_BIN="$(command -v brew || echo "${HOMEBREW_PREFIX:-/opt/homebrew}/bin/brew")"
eval "$("$BREW_BIN" shellenv)"
if ! grep -qs 'brew shellenv' "$HOME/.zprofile"; then
    echo "eval \"\$($BREW_BIN shellenv)\"" >> "$HOME/.zprofile"
fi

# INSTALL APPS + TOOLS FROM THE BREWFILE #####################################
###############################################################################
## brew bundle keeps going past a failed entry and lists failures at the end.
## Remember the failure, finish the remaining steps, then report it.
echo "Installing packages from the Brewfile..."
bundle_failed=0
brew bundle --file="$REPO_DIR/Brewfile" || bundle_failed=1

# NON-HOMEBREW INSTALLS ######################################################
###############################################################################
## NVM (Node Version Manager) - There can be issues installing NVM with homebrew.
##                              It's recommended to install it with the Github Script.
### Find the latest version tag from the NVM GitHub repository
NVM_VERSION=$(curl --silent "https://api.github.com/repos/nvm-sh/nvm/releases/latest" | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')

### Check if the version tag was found
if [ -z "$NVM_VERSION" ]; then
    echo "Error: Could not find the latest NVM version tag. Please check your internet connection." >&2
    exit 1
fi

echo "Latest NVM version is $NVM_VERSION. Starting installation."

### Run the installation script using the latest version
if ! curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | bash; then
    echo "Error: NVM installation failed!" >&2
    exit 1
fi

# POST-INSTALL CONFIGURATION #################################################
###############################################################################
## Conda: make `conda` available in zsh, but don't auto-activate the base env in every new shell
CONDA_BIN="$(brew --prefix)/Caskroom/miniconda/base/bin/conda"
if [ -x "$CONDA_BIN" ]; then
    "$CONDA_BIN" init zsh
    "$CONDA_BIN" config --set auto_activate false
else
    echo "Warning: miniconda isn't installed, skipping conda setup." >&2
fi

# REPORT #####################################################################
###############################################################################
if [ "$bundle_failed" -ne 0 ]; then
    echo "Error: some Brewfile entries failed to install (see the brew bundle output above)." >&2
    echo "       Check what's missing with: brew bundle check --verbose --file=\"$REPO_DIR/Brewfile\"" >&2
    exit 1
fi

echo "Package install completed."
