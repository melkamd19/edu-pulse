#!/usr/bin/env bash

# push-to-github.sh
# Usage:
#   ./push-to-github.sh <file> [remote-url] [branch]
# Example:
#   ./push-to-github.sh index.html git@github.com:username/repo.git main

set -euo pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 3 ]; then
  echo "Usage: $0 <file> [remote-url] [branch]"
  echo "Example: $0 index.html git@github.com:username/repo.git main"
  exit 1
fi

FILE="$1"
REMOTE_URL="${2:-}"
BRANCH="${3:-main}"

if [ ! -f "$FILE" ]; then
  echo "Error: file '$FILE' does not exist."
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "Error: git is not installed or not on PATH."
  exit 1
fi

if [ ! -d .git ]; then
  echo "Initializing a new git repository..."
  git init
fi

if [ -n "$REMOTE_URL" ]; then
  if git remote get-url origin >/dev/null 2>&1; then
    echo "Updating origin remote to $REMOTE_URL"
    git remote set-url origin "$REMOTE_URL"
  else
    echo "Adding origin remote $REMOTE_URL"
    git remote add origin "$REMOTE_URL"
  fi
fi

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)
if [ -z "$CURRENT_BRANCH" ] || [ "$CURRENT_BRANCH" = "HEAD" ]; then
  git checkout -b "$BRANCH"
elif [ "$CURRENT_BRANCH" != "$BRANCH" ]; then
  git checkout -B "$BRANCH"
fi

echo "Adding file '$FILE' to git..."
git add "$FILE"

COMMIT_MESSAGE="Update $FILE"
if git diff --cached --quiet; then
  echo "No staged changes to commit."
else
  git commit -m "$COMMIT_MESSAGE"
fi

if git remote get-url origin >/dev/null 2>&1; then
  echo "Pushing branch '$BRANCH' to origin..."
  git push -u origin "$BRANCH"
else
  echo "No origin remote configured. Please provide a GitHub remote URL as the second argument or set origin manually."
  exit 1
fi

echo "File '$FILE' pushed to GitHub on branch '$BRANCH'."