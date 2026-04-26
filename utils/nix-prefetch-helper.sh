#!/usr/bin/env bash

URL=$1

if [ -z "$URL" ]; then
    echo "Usage: $0 <github-commit-url>"
    exit 1
fi

IFS='/' read -ra ADDR <<< "$URL"
OWNER="${ADDR[3]}"
REPO="${ADDR[4]}"
REV="${ADDR[6]}"

SRC_URL="https://github.com/$OWNER/$REPO/archive/$REV.tar.gz"

HASH=$(nix-prefetch-url --unpack "$SRC_URL")

NIX_HASH=$(nix hash convert --hash-algo sha256 --from nix32 "$HASH")

echo "owner = \"$OWNER\";"
echo "repo = \"$REPO\";"
echo "rev = \"$REV\";"
echo "hash = \"$NIX_HASH\";"
