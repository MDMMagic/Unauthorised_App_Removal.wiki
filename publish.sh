#!/bin/bash
# Publishes the contents of wiki/ to the GitHub wiki repo.
#
# The wiki repo only exists once the wiki has been initialised on GitHub:
#   https://github.com/MDMMagic/Unauthorised_App_Removal/wiki  →  "Create the first page"  →  Save.
# After that, this script mirrors everything here (pages + images/) to it.

set -euo pipefail

WIKI_REMOTE="https://github.com/MDMMagic/Unauthorised_App_Removal.wiki.git"
SRC="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if ! git clone "$WIKI_REMOTE" "$TMP/wiki" 2>/dev/null; then
  echo "Could not clone $WIKI_REMOTE"
  echo "Initialise the wiki first: create and save any page at"
  echo "  https://github.com/MDMMagic/Unauthorised_App_Removal/wiki"
  exit 1
fi

rsync -a --delete \
  --exclude '.git' \
  --exclude 'publish.sh' \
  "$SRC"/ "$TMP/wiki"/

cd "$TMP/wiki"
git add -A
if git diff --cached --quiet; then
  echo "Wiki already up to date."
  exit 0
fi
git commit -m "Update wiki"
git push
echo "Wiki published."
