#!/usr/bin/env bash

set -e

if [ -z "$1" ]; then
  echo "Usage: $0 <repository-asset-url>"
  exit 1
fi

URL="$1"

# Matches:
# 1. Hostname (e.g., github.com, codeberg.org, forgejo.local)
# 2. Owner
# 3. Repository
# 4. Type keyword (tree, blob, or src)
# 5. Branch name
# 6. Asset path
PATTERN='^https?://([^/]+)/([^/]+)/([^/]+)/(tree|blob|src)/branch/([^/]+)/(.*)$'
ALTERNATIVE_PATTERN='^https?://([^/]+)/([^/]+)/([^/]+)/(tree|blob|src)/([^/]+)/(.*)$'

if [[ "$URL" =~ $PATTERN ]]; then
  HOST="${BASH_REMATCH[1]}"
  OWNER="${BASH_REMATCH[2]}"
  REPO="${BASH_REMATCH[3]}"
  TYPE="${BASH_REMATCH[4]}"
  BRANCH="${BASH_REMATCH[5]}"
  ASSET_PATH="${BASH_REMATCH[6]}"
elif [[ "$URL" =~ $ALTERNATIVE_PATTERN ]]; then
  HOST="${BASH_REMATCH[1]}"
  OWNER="${BASH_REMATCH[2]}"
  REPO="${BASH_REMATCH[3]}"
  TYPE="${BASH_REMATCH[4]}"
  BRANCH="${BASH_REMATCH[5]}"
  ASSET_PATH="${BASH_REMATCH[6]}"
else
  echo "Error: Invalid URL format. Could not parse repository components."
  exit 1
fi

REPO_URL="https://${HOST}/${OWNER}/${REPO}.git"
TARGET_NAME=$(basename "$ASSET_PATH")

echo "Target:"
echo " -> Host:        $HOST"
echo " -> Repository:  $REPO_URL"
echo " -> Branch:      $BRANCH"
echo " -> Path:        $ASSET_PATH"
echo " -> Type:        $TYPE"
echo ""

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

cd "$WORK_DIR"

git clone --depth 1 --filter=blob:none --sparse --no-checkout "$REPO_URL" repo
cd repo

git switch "$BRANCH"

git sparse-checkout set "$ASSET_PATH"
git checkout

cd "$OLDPWD"
if [ -e "$WORK_DIR/repo/$ASSET_PATH" ]; then
  cp -R "$WORK_DIR/repo/$ASSET_PATH" ./
  echo "Success: '$TARGET_NAME' downloaded to the current directory."
else
  echo "Error: Target asset path not found inside the repository."
  exit 1
fi
