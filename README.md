# kiro-yubikey-secure

Secure your Kiro AI assistant config with a YubiKey 5C NFC + AES-256 encrypted sparse bundle on macOS.

## What this does

- Moves `~/.kiro` into an AES-256 encrypted macOS sparse bundle
- Encrypts the bundle password with a GPG key stored on a YubiKey (keys never leave hardware)
- Mount/unmount scripts require YubiKey presence + PIN to access Kiro data
- Works alongside macOS FileVault for defense in depth

## Requirements

- macOS (Apple Silicon or Intel)
- YubiKey 5 series (tested: 5C NFC)
- Homebrew

## Quick start

```zsh
# 1. Install dependencies
brew install ykman gnupg pinentry-mac

# 2. Run setup
./scripts/setup.sh

# 3. Mount Kiro bundle (requires YubiKey)
./scripts/kiro-mount.sh

# 4. Unmount when done
./scripts/kiro-unmount.sh
```

## Security model

| Layer | What it protects |
|-------|-----------------|
| FileVault | Disk at rest when Mac is off/locked |
| Sparse bundle (AES-256) | `~/.kiro` even if FileVault is bypassed |
| YubiKey GPG key | Bundle password — requires physical key + PIN to decrypt |

## Files

```
~/.kiro                        → symlink → /Volumes/kiro
~/kiro.sparsebundle            → AES-256 encrypted bundle
~/.gnupg/kiro-bundle.pass.gpg  → bundle password, GPG-encrypted to YubiKey
```

## Recovery

If you lose your YubiKey, restore from the revocation certificate:
`~/.gnupg/openpgp-revocs.d/<fingerprint>.rev`

Keep a backup of the GPG public key exported via `gpg --export --armor`.

## Credits

Built with [ykman](https://github.com/Yubico/yubikey-manager), [GnuPG](https://gnupg.org), and [Kiro](https://kiro.dev).
