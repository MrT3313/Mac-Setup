#!/usr/bin/env bash
# Checks the Mac setup WITHOUT installing anything or changing any settings.
# Run it locally (./tests/check.sh) or let GitHub Actions run it (.github/workflows/check.yml).
#
#   1. lint      shellcheck on every script, zsh syntax check of .zshrc
#   2. Brewfile  every formula/cask exists under that exact name and isn't disabled,
#                renamed or deprecated upstream; every Mac App Store id exists
#   3. dry run   runs the real scripts in a throwaway HOME with fake brew, mas, curl,
#                defaults and killall commands that only record what they were asked to do
#
# Needs: brew, shellcheck, jq, curl, zsh

# "~/..." in the messages below is just text for humans, not a path to expand
# shellcheck disable=SC2088

set -u
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_DIR" || exit 1

failures=0
ok()   { echo "  ok    $*"; }
fail() { echo "  FAIL  $*"; failures=$((failures + 1)); }
warn() { echo "  warn  $*"; }

###############################################################################
echo "== 1. Lint"
###############################################################################
SCRIPTS=(install.sh install_packages.sh customize_mac.sh check_executable.sh files_list.sh backup_before_wipe.sh tests/check.sh)
if shellcheck -S warning "${SCRIPTS[@]}"; then ok "shellcheck: ${SCRIPTS[*]}"; else fail "shellcheck (see above)"; fi
if zsh -n .zshrc; then ok ".zshrc zsh syntax"; else fail ".zshrc zsh syntax"; fi

###############################################################################
echo "== 2. Brewfile"
###############################################################################
# For each entry: missing, disabled or renamed = FAIL (fix the Brewfile), deprecated = warn
check_entry() { # $1 = formula|cask, $2 = name as written in the Brewfile
    local kind=$1 name=$2 json verdict
    if ! json=$(brew info --json=v2 "--$kind" "$name" 2>/dev/null); then
        fail "$kind \"$name\" not found"
        return
    fi
    verdict=$(jq -r --arg n "$name" --arg kind "$kind" '
        (if $kind == "formula" then .formulae[0] else .casks[0] end) as $p
        | ($p.name // null) as $fname
        | (if $kind == "formula" then $fname else $p.token end) as $current
        | ([$p.oldnames[]?, $p.oldname?, $p.old_tokens[]?] | map(select(. != null))) as $old
        | if $p.disabled then "FAIL disabled upstream (\($p.disable_reason // "no reason given"))"
          elif ($old | index($n)) and ($current != $n) then "FAIL renamed to \"\($current)\""
          elif $p.deprecated then "WARN deprecated upstream (\($p.deprecation_reason // "no reason given"))"
          else "OK" end' <<<"$json")
    case "$verdict" in
        OK)     ok "$kind $name" ;;
        WARN*)  warn "$kind $name: ${verdict#WARN }" ;;
        *)      fail "$kind $name: ${verdict#FAIL }" ;;
    esac
}

while read -r f; do check_entry formula "$f"; done < <(sed -nE 's/^brew "([^"]+)".*/\1/p' Brewfile)
while read -r c; do check_entry cask "$c"; done < <(sed -nE 's/^cask "([^"]+)".*/\1/p' Brewfile)
while read -r id; do
    count=$(curl -fsS "https://itunes.apple.com/lookup?id=$id" | jq -r '.resultCount' 2>/dev/null)
    if [ "${count:-0}" -ge 1 ]; then ok "mas $id"; else fail "mas $id not found in the App Store"; fi
done < <(sed -nE 's/^mas .*id: *([0-9]+).*/\1/p' Brewfile)

###############################################################################
echo "== 3. Dry run (fake commands, throwaway HOME)"
###############################################################################
SB="$(mktemp -d)"
trap 'rm -rf "$SB"' EXIT
STUBS="$SB/stubs"           # fake commands, with brew
NOBREW="$SB/stubs-nobrew"   # same fake commands, minus brew (a brand-new Mac)
FAKE_PREFIX="$SB/prefix"    # what the fake `brew --prefix` returns
mkdir -p "$STUBS" "$NOBREW" "$FAKE_PREFIX/Caskroom/miniconda/base/bin"

# make_stub <path> <body>: a fake command that logs "<name> <args>" to $LOG, then runs <body>
make_stub() {
    printf '#!/bin/bash\necho "%s $*" >> "$LOG"\n%s\n' "$(basename "$1")" "$2" > "$1"
    chmod +x "$1"
}
make_stub "$STUBS/brew" '
case "$1" in
    shellenv) echo "export PATH=\"$(dirname "$0"):\$PATH\"" ;;
    --prefix) echo "$FAKE_PREFIX" ;;
    bundle)   [ -z "${FAKE_BUNDLE_FAIL:-}" ] || exit 1 ;;
esac'
make_stub "$STUBS/curl" '
case "$*" in
    *Homebrew/install*) echo "mkdir -p \"\$HOMEBREW_PREFIX/bin\" && cp \"\$STUBS/brew\" \"\$HOMEBREW_PREFIX/bin/brew\"" ;;
    *api.github.com*)   echo "  \"tag_name\": \"v0.0.0-test\"," ;;
    *nvm*install.sh*)   echo "echo \"nvm-installer ran\" >> \"\$LOG\"" ;;
esac'
for cmd in mas defaults killall; do make_stub "$STUBS/$cmd" ""; done
make_stub "$FAKE_PREFIX/Caskroom/miniconda/base/bin/conda" ""
for cmd in curl mas defaults killall; do cp "$STUBS/$cmd" "$NOBREW/$cmd"; done

# run <name> <home> <stub dir> <script> [extra env...]: run a script with ONLY the fake commands
# in front of the system ones. Output -> $SB/<name>.out, calls -> $SB/<name>.log, exit code -> $rc
run() {
    local name=$1 home=$2 stubdir=$3 script=$4
    shift 4
    mkdir -p "$home"
    : > "$SB/$name.log"
    env -i HOME="$home" PATH="$stubdir:/usr/bin:/bin:/usr/sbin:/sbin" LOG="$SB/$name.log" \
        STUBS="$STUBS" FAKE_PREFIX="$FAKE_PREFIX" HOMEBREW_PREFIX="$SB/fresh-homebrew" "$@" \
        bash "$script" > "$SB/$name.out" 2>&1
    rc=$?
}
show_output() { sed 's/^/        | /' "$SB/$1.out" | tail -15; }
expect_log() { # <run name> <text> <description>
    if grep -qF -- "$2" "$SB/$1.log"; then ok "$3"; else fail "$3 (no \"$2\" call)"; fi
}

DEFAULTS_IN_SCRIPT=$(grep -c 'defaults write' customize_mac.sh)

# A. An existing Mac (brew installed), run twice: everything runs, nothing gets duplicated
run first "$SB/home" "$STUBS" "$REPO_DIR/install.sh"
if [ "$rc" -eq 0 ]; then ok "install.sh exits 0"; else fail "install.sh exited $rc"; show_output first; fi
run second "$SB/home" "$STUBS" "$REPO_DIR/install.sh"
if [ "$rc" -eq 0 ]; then ok "install.sh exits 0 when re-run"; else fail "re-run exited $rc"; show_output second; fi
if [ "$(readlink "$SB/home/.zshrc")" = "$REPO_DIR/.zshrc" ]; then ok "~/.zshrc links to the repo"; else fail "~/.zshrc isn't linked to the repo"; fi
if grep -q "already linked" "$SB/second.out"; then ok "re-run leaves the link alone"; else fail "re-run didn't detect the existing link"; fi
n=$(grep -c 'brew shellenv' "$SB/home/.zprofile" 2>/dev/null)
if [ "${n:-0}" -eq 1 ]; then ok "~/.zprofile has exactly one brew shellenv line"; else fail "~/.zprofile has ${n:-0} brew shellenv lines (want 1)"; fi
expect_log first "brew bundle --file=$REPO_DIR/Brewfile" "Brewfile installed with brew bundle"
expect_log first "nvm-installer ran" "nvm installer ran"
expect_log first "conda init zsh" "conda init zsh"
expect_log first "conda config --set auto_activate false" "conda base env not auto-activated"
n=$(grep -c '^defaults write' "$SB/first.log")
if [ "$n" -eq "$DEFAULTS_IN_SCRIPT" ]; then ok "all $n macOS settings written"; else fail "$n of $DEFAULTS_IN_SCRIPT macOS settings written"; fi

# B. A brand-new Mac (no brew): Homebrew gets installed, then used for the rest of the script
run fresh "$SB/fresh-home" "$NOBREW" "$REPO_DIR/install_packages.sh"
if [ "$rc" -eq 0 ]; then ok "fresh Mac: install_packages.sh exits 0"; else fail "fresh Mac: exited $rc"; show_output fresh; fi
expect_log fresh "brew bundle --file=$REPO_DIR/Brewfile" "fresh Mac: brew usable right after installing it"
if grep -q "$SB/fresh-homebrew/bin/brew shellenv" "$SB/fresh-home/.zprofile" 2>/dev/null; then
    ok "fresh Mac: ~/.zprofile loads the new brew"
else
    fail "fresh Mac: ~/.zprofile doesn't load brew"
fi

# C. A Brewfile entry fails: the rest still runs, and install.sh reports the failure
run broken "$SB/broken-home" "$STUBS" "$REPO_DIR/install.sh" FAKE_BUNDLE_FAIL=1
if [ "$rc" -ne 0 ]; then ok "failed install: install.sh exits non-zero"; else fail "failed install: install.sh still exited 0"; fi
if grep -q "Setup finished with errors in: ./install_packages.sh" "$SB/broken.out"; then
    ok "failed install: names the failing script"
else
    fail "failed install: no error summary"; show_output broken
fi
if grep -q "Setup completed!" "$SB/broken.out"; then fail "failed install: still printed 'Setup completed!'"; else ok "failed install: no false 'Setup completed!'"; fi
expect_log broken "conda init zsh" "failed install: later steps (conda) still ran"
expect_log broken "defaults write" "failed install: customize_mac.sh still ran"

###############################################################################
echo
if [ "$failures" -eq 0 ]; then
    echo "All checks passed."
else
    echo "$failures check(s) failed."
    exit 1
fi
