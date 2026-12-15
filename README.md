TL;DR:

```sh
$ chezmoi init https://github.com/joshfrench/dotfiles.git
$ chezmoi diff
$ chezmoi apply --verbose
$ chezmoi status
```

See https://chezmoi.io for deets


## SSH keys

Keys are created in and stored in 1Password (an "SSH Key" item) and served by the
1Password SSH agent; never run `ssh-keygen`. `chezmoi init` prompts for the
public key used for commit signing (`signingkey`). Check names/keys with `op`:

```sh
$ op account list
$ op vault list
$ op item list --categories "SSH Key"
```

### 1Password CLI (`op`) on macOS 27

On the machine set up 2026-12-15 (macOS 27.2, 1Password 8.12.48, `op` 2.43.0) `op` is killed by
macOS whenever it talks to the 1Password app (`System Policy ... deny file-read-data` on the app's
`Group Containers`, plus `ASP: Unable to apply provenance sandbox`), whether installed from the
Homebrew cask or the official pkg, from Ghostty or Terminal.app, and after a reboot. `op account list`
works only with `OP_BIOMETRIC_UNLOCK_ENABLED=true`. The SSH agent and commit signing are unaffected.
Validate the key and vault without `op`:

```sh
$ SSH_AUTH_SOCK=~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock ssh-add -L
$ ssh -T git@github.com
```
