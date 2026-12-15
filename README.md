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
