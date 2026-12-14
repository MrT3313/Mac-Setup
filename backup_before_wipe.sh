#!/usr/bin/env bash
# One-time backup of secrets before wiping this Mac.
# Everything else is recreated by this repo (install.sh) or by signing back in.
# These are the files that only exist on this Mac and can't be recreated from code:
#
#   ~/.ssh          SSH keys + config        -> ssh/          in the image
#   ~/.config/wiki  wiki deploy key + secrets -> config/wiki/  in the image
#
#   usage:  ./backup_before_wipe.sh /Volumes/YourDrive
#
# Creates a password-protected disk image, secrets-backup-<date>.dmg, on the drive,
# copies the folders above into it, and checks each copy matches byte for byte.
# Restore steps: README.md, step 4.

# Folders to back up: "<path under ~>:<folder in the image>"
ITEMS=(".ssh:ssh" ".config/wiki:config/wiki")

DRIVE="${1:-}"
if [ -z "$DRIVE" ] || [ ! -d "$DRIVE" ]; then
    echo "usage: $0 /Volumes/YourDrive" >&2
    echo "drives connected right now: $(ls /Volumes | tr '\n' ' ')" >&2
    exit 1
fi
DRIVE="$(cd "$DRIVE" && pwd)"

# Refuse to back up onto this Mac's own disk: it's the one being wiped.
# Compares physical disks, since macOS splits one disk into several volumes
# (ex "Macintosh HD" and "Macintosh HD - Data" are both on the internal disk).
# (ALLOW_INTERNAL_DISK=1 only exists so the script can be tested without a drive.)
whole_disk() { diskutil info -plist "$(df "$1" | awk 'NR==2 {print $1}')" | plutil -extract ParentWholeDisk raw - 2>/dev/null; }
if [ "$(whole_disk "$DRIVE")" = "$(whole_disk "$HOME")" ] && [ "${ALLOW_INTERNAL_DISK:-0}" != 1 ]; then
    echo "Error: $DRIVE is on this Mac's internal disk, which is what you're wiping." >&2
    echo "       Connect your external drive, then pick it from: $(ls /Volumes | tr '\n' ' ')" >&2
    exit 1
fi

IMAGE="$DRIVE/secrets-backup-$(date +%Y%m%d-%H%M).dmg"
[ -e "$IMAGE" ] && { echo "Error: $IMAGE already exists." >&2; exit 1; }

# The password is the only way back in: save it in 1Password before wiping
# (nothing shows on screen while typing, so allow a few tries)
echo "Choose a password for the backup (save it in 1Password, it can't be recovered)."
echo "Nothing shows on screen while you type."
for attempt in 1 2 3; do
    read -rs -p "  password: " PASS; echo
    read -rs -p "  again:    " PASS2; echo
    if [ -n "$PASS" ] && [ "$PASS" = "$PASS2" ]; then
        break
    fi
    echo "  Passwords were empty or didn't match. Try again ($attempt of 3)."
    PASS=""
done
if [ -z "$PASS" ]; then
    echo "Error: no matching password after 3 tries." >&2
    exit 1
fi

# Create + open the encrypted image
printf '%s' "$PASS" | hdiutil create -quiet -size 20m -fs APFS -encryption AES-256 \
    -stdinpass -volname secrets-backup "$IMAGE" || { echo "Error: couldn't create $IMAGE" >&2; exit 1; }
MNT="$(mktemp -d)"
printf '%s' "$PASS" | hdiutil attach -quiet -nobrowse -stdinpass -mountpoint "$MNT" "$IMAGE" \
    || { echo "Error: couldn't open $IMAGE" >&2; exit 1; }
unset PASS PASS2
trap 'hdiutil detach -quiet "$MNT" 2>/dev/null || hdiutil detach -quiet -force "$MNT"' EXIT

# Copy each folder and verify it (agent/ in ~/.ssh only holds live connection files)
failed=0
for item in "${ITEMS[@]}"; do
    src="$HOME/${item%%:*}"
    dest="$MNT/${item#*:}"
    if [ ! -d "$src" ]; then
        echo "  skip  ~/${item%%:*} (not on this Mac)"
        continue
    fi
    mkdir -p "$dest"
    if rsync -a --exclude /agent "$src/" "$dest/" && diff -r -x agent "$src" "$dest" >/dev/null; then
        echo "  ok    ~/${item%%:*} ($(find "$dest" -type f -not -name .DS_Store | wc -l | tr -d ' ') files, verified)"
    else
        echo "  FAIL  ~/${item%%:*}: the copy doesn't match" >&2
        failed=1
    fi
done

if [ "$failed" -ne 0 ]; then
    echo "Error: something didn't copy correctly. Don't wipe; try again." >&2
    exit 1
fi
echo "Backup: $IMAGE"
echo "Double-click it once to confirm your password opens it before wiping."
