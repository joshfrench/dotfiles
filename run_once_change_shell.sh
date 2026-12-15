#!/bin/sh
# chezmoi scripts don't inherit HOMEBREW_PREFIX from .zshenv, so ask brew.
zsh_path="$(brew --prefix)/bin/zsh"
echo "Enter password to allow chezmoi to change default shell to ${zsh_path}:"
grep -qx "${zsh_path}" /etc/shells || sudo sh -c "echo ${zsh_path} >> /etc/shells"
chsh -s "${zsh_path}"
