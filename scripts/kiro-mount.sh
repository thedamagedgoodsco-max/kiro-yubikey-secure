#!/usr/bin/env zsh
# kiro-mount.sh — Decrypt bundle password with YubiKey and mount ~/.kiro
set -euo pipefail

BUNDLE="$HOME/kiro.sparsebundle"
MOUNT="/Volumes/kiro"
PASS_FILE="$HOME/.gnupg/kiro-bundle.pass.gpg"

if mount | grep -q "$MOUNT"; then
  echo "Already mounted at $MOUNT"
  exit 0
fi

echo "==> YubiKey PIN required to decrypt bundle password..."
DECRYPTED=$(gpg --batch --yes --decrypt "$PASS_FILE" 2>/dev/null)

echo "==> Mounting kiro bundle..."
hdiutil attach "$BUNDLE" \
  -mountpoint "$MOUNT" \
  -nobrowse \
  -stdinpass <<< "$DECRYPTED"
unset DECRYPTED

# Ensure symlink is in place
if [[ ! -L "$HOME/.kiro" ]]; then
  [[ -d "$HOME/.kiro" ]] && mv "$HOME/.kiro" "$HOME/.kiro.bak"
  ln -s "$MOUNT" "$HOME/.kiro"
fi

echo "✅ Kiro bundle mounted. ~/.kiro is live."
