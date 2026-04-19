#!/usr/bin/env bash
# Bump version of changed packages without changesets.
# Usage: bash scripts/bump-version.sh [patch|minor|major] [base-ref]
set -euo pipefail

BUMP="${1:-patch}"
BASE="${2:-HEAD~1}"

CHANGED_FILES=$(git diff --name-only "$BASE" HEAD 2>/dev/null || echo "")

if [ -z "$CHANGED_FILES" ]; then
  echo "No changes to version."
  exit 0
fi

bump_version() {
  local version="$1" part="$2"
  IFS='.' read -r major minor patch <<< "$version"
  case "$part" in
    major) echo "$((major + 1)).0.0" ;;
    minor) echo "${major}.$((minor + 1)).0" ;;
    patch) echo "${major}.${minor}.$((patch + 1))" ;;
  esac
}

for dir in packages/* apps/*; do
  if echo "$CHANGED_FILES" | grep -q "^${dir}/"; then
    PKG_JSON="${dir}/package.json"
    CURRENT=$(node -p "require('./${PKG_JSON}').version")
    NEW=$(bump_version "$CURRENT" "$BUMP")
    # Use node to update version in-place
    node -e "
      const fs = require('fs');
      const pkg = JSON.parse(fs.readFileSync('${PKG_JSON}', 'utf8'));
      pkg.version = '${NEW}';
      fs.writeFileSync('${PKG_JSON}', JSON.stringify(pkg, null, 2) + '\n');
    "
    echo "${dir}: ${CURRENT} -> ${NEW}"
  fi
done
