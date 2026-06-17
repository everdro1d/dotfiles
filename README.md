## Configs compiled from nix & home-manager configs for use on non-nix systems.

Use a script like this for easy update:
```bash
# replace this with the directory in .config/ and the target directory
CON="qutebrowser"
DIR="config"

TMP_DIR=$(mktemp -d)

git clone --no-checkout --filter=blob:none git@github.com:everdro1d/.dotfiles.git "$TMP_DIR"

cd "$TMP_DIR"

git sparse-checkout init --cone
git sparse-checkout set .config/$CON

git checkout compiled

cd -

rm -r "./$DIR"
mkdir -p "./$DIR"

cp -r "$TMP_DIR/.config/$CON/." "./$DIR/"

rm -rf "$TMP_DIR"
```
