#!/bin/bash

command -v brew >/dev/null 2>&1 && exit 0

brew_url=https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
echo "Installing homebrew from ${brew_url}"
bash -c "$(curl -fsSL ${brew_url})"
