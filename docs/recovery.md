# Recovery Guide

## Lost YubiKey

1. If you have a second YubiKey set up as a backup recipient, use it to decrypt `~/.gnupg/kiro-bundle.pass.gpg`.
2. If no backup key exists, you need the bundle password. If you saved it elsewhere (e.g. a password manager), use it directly:
   ```zsh
   hdiutil attach ~/kiro.sparsebundle -mountpoint /Volumes/kiro -nobrowse
   # enter password manually when prompted
   ```
3. Set up a new YubiKey and re-encrypt the bundle password to the new key.

## Revoke a compromised key

```zsh
gpg --import ~/.gnupg/openpgp-revocs.d/<fingerprint>.rev
gpg --keyserver keys.openpgp.org --send-keys <fingerprint>
```

## Add a backup YubiKey

```zsh
# Export current bundle password
gpg --decrypt ~/.gnupg/kiro-bundle.pass.gpg > /tmp/kiro.pass

# Re-encrypt to both keys
cat /tmp/kiro.pass | gpg \
  --recipient <primary-fingerprint> \
  --recipient <backup-fingerprint> \
  --trust-model always \
  --output ~/.gnupg/kiro-bundle.pass.gpg \
  --encrypt

rm /tmp/kiro.pass
```

## Export public key for backup

```zsh
gpg --export --armor eddie.lopez729@yahoo.com > ~/kiro-pubkey.asc
```
