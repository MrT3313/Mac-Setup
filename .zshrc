#####
# NVM
#####
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

########
# PYTHON
########
# How the Python tools fit together:
#   python3 (Homebrew)  latest Python 3, used whenever nothing else is selected
#   pyenv               switch Python versions per project, like nvm for Node:
#                         pyenv install 3.12 && pyenv local 3.12   (writes .python-version)
#   uv                  fast venvs/packages; `uv python install 3.12` downloads prebuilt
#                       Pythons (no compiling) and honors .python-version files too
#   conda               separate environments (`conda activate <env>`); nothing is
#                       active by default, so it never shadows the others
# pyenv's shims go first on PATH. With no version selected (`pyenv global system`),
# they fall through to Homebrew's python3.
export PYENV_ROOT="$HOME/.pyenv"
if command -v pyenv >/dev/null; then
    eval "$(pyenv init - zsh)"
fi

#######
# Conda
#######
# Written by `conda init zsh` (install_packages.sh runs it). The `conda` command is
# available in every shell, but no env is activated until you run `conda activate`,
# because install_packages.sh sets `conda config --set auto_activate false`.
# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/opt/homebrew/Caskroom/miniconda/base/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh" ]; then
        . "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh"
    else
        export PATH="/opt/homebrew/Caskroom/miniconda/base/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

#######
# ALIAS
#######
# Git
alias gs="git status"
alias ga="git add ."
alias gc="git commit -m '"
alias gco="git checkout "
alias gcob="git checkout -b "

# tmux
alias tks="tmux kill-server"

# Claude Code
#   caffeinate -i                   keep the Mac from idle sleeping while claude runs
#                                   (released automatically when claude exits)
#   --dangerously-skip-permissions  skip every permission prompt: claude edits files and
#                                   runs commands without asking first
alias claude="caffeinate -i /opt/homebrew/bin/claude --dangerously-skip-permissions"

#########
# OPTIONS
#########
# Allow `# comments` in interactive commands (so pasted snippets with comments work)
setopt interactivecomments

############
# PROJECTS #
# ##########
