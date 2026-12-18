#!/usr/bin/env bash
# Push the stash config repo to https://github.com/doubidev/stash
#
# Usage:
#   GH_TOKEN=ghp_xxx bash push.sh
#   bash push.sh                       # when gh auth login is set up
set -euo pipefail

REPO="doubidev/stash"
cd "$(dirname "$0")"

if [[ -n "${GH_TOKEN:-}" ]]; then
  git remote remove origin 2>/dev/null || true
  git remote add origin "https://x-access-token:${GH_TOKEN}@github.com/${REPO}.git"
elif gh auth status >/dev/null 2>&1; then
  git remote remove origin 2>/dev/null || true
  git remote add origin "https://github.com/${REPO}.git"
  gh auth setup-git
else
  echo "GH_TOKEN is required, or run gh auth login first" >&2
  exit 1
fi

git push -u origin main
echo "Done: https://github.com/${REPO}"
