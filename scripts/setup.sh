#!/usr/bin/env zsh
# setup.sh — One-shot setup: configure YubiKey GPG key, create encrypted
# sparse bundle, migrate ~/.kiro into it, install mount/unmount scripts.
set -euo pipefail

BUNDLE="$HOME/kiro.sparsebundle"
MOUNT="/Volumes/kiro"
PASS_FILE="$HOME/.gnupg/kiro-bundle.pass.gpg"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Checking dependencies..."
for cmd in ykman gpg hdiutil; do
  command -v "$cmd" &>/dev/null || { echo "Missing: $cmd"; exit 1; }
done

echo "==> Checking YubiKey..."
ykman list | grep -q YubiKey || { echo "YubiKey not detected. Plug it in and retry."; exit 1; }

echo "==> Checking for existing GPG key on card..."
CARD_KEY=$(gpg --card-status 2>/dev/null | grep "Encryption key" | grep -v none | awk '{print $NF}' || true)

if [[ -z "$CARD_KEY" ]]; then
  echo "No encryption key found on card."
  echo "Run: gpg --card-edit  (admin → generate) to create one, then re-run this script."
  exit 1
fi

echo "==> GPG encryption key found: $CARD_KEY"
GPG_FPR=$(gpg --list-keys --with-colons 2>/dev/null | grep "^fpr" | head -1 | cut -d: -f10)
echo "==> Using key fingerprint: $GPG_FPR"

echo "==> Generating bundle password..."
BUNDLE_PASS=$(openssl rand -base64 48 | tr -d '\n')

echo "==> Encrypting bundle password to YubiKey..."
echo "$BUNDLE_PASS" | gpg --batch --yes \
  --recipient "$GPG_FPR" \
  --trust-model always \
  --output "$PASS_FILE" \
  --encrypt
echo "    Saved to $PASS_FILE"

echo "==> Creating AES-256 encrypted sparse bundle..."
hdiutil create "$BUNDLE" \
  -size 500m \
  -fs HFS+ \
  -volname "kiro" \
  -encryption AES-256 \
  -type SPARSEBUNDLE \
  -stdinpass <<< "$BUNDLE_PASS"
unset BUNDLE_PASS

echo "==> Mounting bundle..."
DECRYPTED=$(gpg --batch --yes --decrypt "$PASS_FILE" 2>/dev/null)
hdiutil attach "$BUNDLE" \
  -mountpoint "$MOUNT" \
  -nobrowse \
  -stdinpass <<< "$DECRYPTED"
unset DECRYPTED

echo "==> Migrating ~/.kiro into bundle..."
cp -a "$HOME/.kiro/." "$MOUNT/"
mv "$HOME/.kiro" "$HOME/.kiro.bak"
ln -s "$MOUNT" "$HOME/.kiro"
echo "    Backup at ~/.kiro.bak (remove after verifying)"

echo "==> Installing scripts to /usr/local/bin..."
cp "$SCRIPT_DIR/kiro-mount.sh"   /usr/local/bin/kiro-mount
cp "$SCRIPT_DIR/kiro-unmount.sh" /usr/local/bin/kiro-unmount
chmod +x /usr/local/bin/kiro-mount /usr/local/bin/kiro-unmount

echo ""
echo "✅ Done. ~/.kiro is now inside the encrypted bundle."
echo "   Mount:   kiro-mount"
echo "   Unmount: kiro-unmount"
echo "   YubiKey PIN required to mount."
