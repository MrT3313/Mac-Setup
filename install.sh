#!/usr/bin/env bash

# Absolute path to this repo, so the script works no matter where it's called from
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO_DIR" || exit 1

# Function to link the repo's .zshrc into the home directory
# ~/.zshrc becomes a symlink to this repo's .zshrc, so the repo stays the source of truth.
# Any existing ~/.zshrc is moved to ~/.zshrc.backup.<timestamp> first (never deleted).
# Note: installers that append to ~/.zshrc (nvm, conda init, etc.) will now edit the
#       repo's .zshrc, so their changes show up in `git diff` for you to keep or drop.
link_zshrc() {
    local target="$HOME/.zshrc"
    local source_file="$REPO_DIR/.zshrc"

    if [ -L "$target" ] && [ "$(readlink "$target")" = "$source_file" ]; then
        echo "$target is already linked to the repo."
        return
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
        local backup
        backup="$target.backup.$(date +%Y%m%d-%H%M%S)"
        echo "Backing up existing $target to $backup"
        mv "$target" "$backup"
    fi

    ln -s "$source_file" "$target"
    echo "Linked $target -> $source_file"
}

# Source the file list
# This includes the array of file paths defined in files_list.sh
source "$REPO_DIR/files_list.sh"

# Main function to orchestrate the installation process
main() {
    # Link .zshrc before installing anything, so installers that check ~/.zshrc
    # (nvm, conda init) see the repo's config and don't add duplicate blocks
    link_zshrc

    # First, ensure all necessary scripts are executable
    chmod +x check_executable.sh
    ./check_executable.sh

    # Run each setup script. If one fails, keep going with the rest,
    # then report which ones failed instead of claiming success.
    local failed=()
    for file in "${FILES[@]}"; do
        if ! "$file"; then
            failed+=("$file")
        fi
    done

    if [ "${#failed[@]}" -gt 0 ]; then
        echo "Setup finished with errors in: ${failed[*]}" >&2
        echo "Scroll up for details, fix the problem, then re-run ./install.sh (it's safe to re-run)." >&2
        exit 1
    fi

    echo "Setup completed!"
}

# Run the main function to start the installation process
main
