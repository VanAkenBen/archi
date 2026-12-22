#!/usr/bin/env bash
# Installs the pre-push guard in this clone's hooks folder, which every worktree shares.
# Run once per clone, and again after scripts/hooks/pre-push changes.
# Usage: scripts/install-hooks.sh
set -euo pipefail

cd "$(dirname "$0")/.."
hooks="$(git rev-parse --path-format=absolute --git-path hooks)"
mkdir -p "$hooks"
# A copy, not a link: the guard must also work on a branch that has no scripts/ folder.
install -m 755 scripts/hooks/pre-push "$hooks/pre-push"
echo "Installed $hooks/pre-push"
