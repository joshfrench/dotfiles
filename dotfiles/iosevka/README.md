Custom Iosevka build used by Ghostty (`Iosevka Custom Extended`).

Rebuild: clone https://github.com/be5invis/Iosevka, copy `private-build-plans.toml` into it, then
`npm install && npm run build -- ttf-unhinted::IosevkaCustom`. Copy the four `*Extended*.ttf` files from
`dist/IosevkaCustom/TTF-Unhinted/` into `fonts/` (built with Iosevka 34.9.2). `run_once_after_install_iosevka.sh`
copies them into `~/Library/Fonts`.
