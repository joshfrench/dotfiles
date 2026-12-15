#!/bin/bash
# Install the custom-built Iosevka fonts (see dotfiles/iosevka/private-build-plans.toml
# for how they were built) into the user font folder.
set -e
mkdir -p "$HOME/Library/Fonts"
cp -f "$HOME"/dotfiles/iosevka/fonts/*.ttf "$HOME/Library/Fonts/"
