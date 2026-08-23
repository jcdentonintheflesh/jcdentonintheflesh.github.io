#!/usr/bin/env bash
# Pushes this site to GitHub Pages. Safe to re-run.
#
# Note: pushes force HTTP/1.1. Git over HTTP/2 fails with "RPC failed; HTTP 400"
# on this repo because index.html carries ~2MB of inlined base64.
set -euo pipefail

OWNER="jcdentonintheflesh"
REPO="$OWNER.github.io"

cd "$(dirname "$0")"

if ! gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
  gh repo create "$REPO" --public \
    --description "Selected work — dashboards, internal tools and command-line software."
fi

git remote get-url origin >/dev/null 2>&1 \
  || git remote add origin "https://github.com/$OWNER/$REPO.git"

git -c http.version=HTTP/1.1 -c http.postBuffer=524288000 push -u origin main

# Enable Pages. 409 means it is already on; anything else is a real failure.
code=$(gh api -X POST "repos/$OWNER/$REPO/pages" \
        --input - <<< '{"source":{"branch":"main","path":"/"}}' \
        >/dev/null 2>&1; echo $?)
if [ "$code" -ne 0 ]; then
  if gh api "repos/$OWNER/$REPO/pages" >/dev/null 2>&1; then
    echo "Pages already enabled."
  else
    echo "Could not enable Pages — check: gh api repos/$OWNER/$REPO/pages" >&2
    exit 1
  fi
fi

echo "Deployed: https://$OWNER.github.io/  (build takes ~1 min)"
