# Mac Setup

[![check](https://github.com/MrT3313/Mac-Setup/actions/workflows/check.yml/badge.svg)](https://github.com/MrT3313/Mac-Setup/actions/workflows/check.yml)

## What's in here

| File | What it does |
|---|---|
| `install.sh` | Entry point. Links `.zshrc`, then runs the scripts listed in `files_list.sh` and reports any that failed |
| `install_packages.sh` | Installs Homebrew (if missing), everything in the `Brewfile`, and NVM; sets up conda |
| `Brewfile` | The list of apps and tools (Homebrew + Mac App Store). Add or remove apps here |
| `customize_mac.sh` | macOS settings: Dock, Finder, screenshots, dark mode, window tiling, menu bar clock |
| `.zshrc` | Shell config. `install.sh` symlinks `~/.zshrc` to it |
| `docs/manual_downloads.md` | Apps the scripts can't install |
| `tests/check.sh` | Checks everything without installing anything (also runs on GitHub, see below) |

## 1. Get the Repo

On a brand-new Mac, the first `git` command asks to install Apple's Command Line Tools
(which include `git`). Accept, wait for it to finish, then clone:

```
git clone https://github.com/MrT3313/Mac-Setup.git
cd Mac-Setup
```

## 2. Sign in to the App Store

The `mas` lines in the `Brewfile` install Mac App Store apps, which only works while you're
signed in. If you skip this, those apps fail and everything else still installs.

## 3. Run the '_install.sh_' script

```
./install.sh
```

- Installs Homebrew first if it's missing (it asks for your password), then everything in the `Brewfile`
- Moves any existing `~/.zshrc` to `~/.zshrc.backup.<timestamp>` and replaces it with a link to this repo's `.zshrc`
- Safe to re-run: anything already installed or set is skipped
- If something fails, the rest still runs and the end of the output lists what failed

Log out and back in afterwards so dark mode and mouse speed fully apply.

## 4. Configure SSH Key(s)

[Managing Multiple Keys](https://www.youtube.com/watch?v=pE3EuiyShoM)

1. got home directory and confirm there is an .ssh directory
    ```
    ls -a
    ```

2. if non exists then make one
    ```
    mkdir .ssh
    ```


3. Make Keys

    - Bitbucket
        - https://support.atlassian.com/bitbucket-cloud/docs/set-up-personal-ssh-keys-on-macos/
    - Github
        - TBD...

    - enter the .ssh directory and create the ssh key

        ```
        ssh-keygen -t ed25519 -C "YOUR_EMAIL@gmail.com" -f PREFIX_FOR_FILES
        ```

4. Update ~/.ssh/config with Host(s)

    The `Host *` block applies to every host: keys get loaded into the agent on first
    use, and their passphrases are stored in the macOS Keychain.

    ```
    Host *
        AddKeysToAgent yes
        UseKeychain yes

    Host bitbucket.org
        IdentityFile ~/.ssh/PREFIX_FOR_FILES
    ```


5. Save the key's passphrase to the Keychain (one time per key)

    macOS starts `ssh-agent` automatically, so nothing needs to go in `.zshrc`.

    ```
    ssh-add --apple-use-keychain ~/.ssh/PREFIX_FOR_FILES
    ```

## 5. Update git Author

```
git config --global user.name "New Author Name"
git config --global user.email "<email@address.example>"
```

## 6. Manage Postgres

1. Start Postgres
    - `brew services start postgresql@17`
      - starts PostgreSQL now **and** every time you log in (registers it as a login service)

    - `brew services run postgresql@17`
      - starts PostgreSQL now only. It keeps running in the background after you close the
        terminal, but won't start again after a reboot

    - `brew services stop postgresql@17` stops it (and unregisters it from login)

2. Confirm psql

    ```
    psql postgres
    ...
    postgres=# \l

    ** should see at least a postgres table **

    ```

## Python

`.zshrc` explains how the Python tools fit together. In short:

- `python3`: the latest Python, from Homebrew
- `pyenv`: switch Python versions per project, like `nvm` for Node (`pyenv install 3.12 && pyenv local 3.12`)
- `uv`: fast venvs and packages. `uv python install 3.12` gets a Python without compiling
- `conda`: its own environments (`conda activate <env>`). Nothing is active by default

## Adding or Removing Apps

Edit the `Brewfile`, then:

```
brew bundle --file=Brewfile                  # install anything new
brew bundle check --verbose --file=Brewfile  # list what's missing on this Mac
brew bundle cleanup --file=Brewfile          # list what's installed but NOT in the Brewfile
```

## Checking for Problems

```
./tests/check.sh
```

Installs nothing and changes no settings. It:

1. lints every script
2. confirms every `Brewfile` entry still exists under that name (apps get renamed or removed from Homebrew)
3. dry-runs the install scripts in a throwaway home folder with fake `brew`/`defaults`/etc. commands,
   covering an existing Mac, a brand-new Mac without Homebrew, and a failed install

GitHub runs the same checks on every push and once a week (`.github/workflows/check.yml`),
so a renamed or removed app shows up as a failed check (and an email) before you need the script.
