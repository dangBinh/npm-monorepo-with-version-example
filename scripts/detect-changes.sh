#!/usr/bin/env bash
# Detect which workspaces changed since the given base ref (default: HEAD~1)
set -euo pipefail

BASE="${1:-HEAD~1}"
CHANGED_FILES=$(git diff --name-only "$BASE" HEAD 2>/dev/null || echo "")

if [ -z "$CHANGED_FILES" ]; then
  echo "No changes detected."
  exit 0
fi

CHANGED_PACKAGES=""

for dir in packages/* apps/*; do
  if echo "$CHANGED_FILES" | grep -q "^${dir}/"; then
    PKG_NAME=$(node -p "require('./${dir}/package.json').name" 2>/dev/null || echo "$dir")
    CHANGED_PACKAGES="${CHANGED_PACKAGES}${PKG_NAME}\n"
  fi
done

if [ -z "$CHANGED_PACKAGES" ]; then
  echo "No workspace packages changed."
else
  echo "Changed packages:"
  echo -e "$CHANGED_PACKAGES" | sort -u | sed '/^$/d'
fi
