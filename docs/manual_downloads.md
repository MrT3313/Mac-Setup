# Manual Installs

>  The following applications can't be installed by `install_packages.sh`: they either have no
>  working Homebrew formula/cask or aren't available in the Mac App Store

## Protégé (ontology editor)
- Download: https://protege.stanford.edu/
- Why manual: the Homebrew cask (`protege`) was disabled on 2026-09-01 because the app fails
  macOS Gatekeeper checks. Installing it with `brew` errors out, which would stop the whole
  install script (`set -e`).
