#!/usr/bin/env zsh
# kiro-unmount.sh — Unmount the Kiro bundle (data encrypted at rest)
set -euo pipefail

MOUNT="/Volumes/kiro"

if ! mount | grep -q "$MOUNT"; then
  echo "Not mounted."
  exit 0
fi

echo "==> Unmounting kiro bundle..."
hdiutil detach "$MOUNT" -force
echo "✅ Kiro bundle unmounted. Data is encrypted."
