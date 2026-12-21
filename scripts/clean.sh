#!/usr/bin/env bash
# Frees disk taken by old session leftovers. Dry run by default; --apply deletes.
# Usage: scripts/clean.sh [--apply] [--keep <worktree-name or scratch id>]...
# Brought over from Swift Business Studio's scripts/clean.sh (2026-12-21).
set -uo pipefail

# The main checkout, also when this script runs from inside a worktree (whose own .claude/worktrees is empty).
ROOT="$(cd "$(dirname "$0")/.." && cd "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")" && pwd -P)"   # real path, as lsof reports it
DD="$HOME/Library/Developer/Xcode/DerivedData"
TMP="/private/tmp/claude-$(id -u)"
SLUG="$(echo "$ROOT" | sed 's#[/.]#-#g')"   # how Claude Code names per-project temp folders
APPLY=0; KEEP=" "
# Work is safe once it is in one of these. master mirrors upstream Archi, so a commit in it is none of ours.
BASES="origin/dev origin/main origin/master upstream/master"

while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --keep) KEEP="$KEEP$2 "; shift ;;
    *) echo "unknown option $1"; exit 1 ;;
  esac
  shift
done

cd "$ROOT"
git fetch -q --all

run() { if [ $APPLY = 1 ]; then "$@"; else echo "  would run: $*"; fi; }
merged() { local b; for b in $BASES; do git merge-base --is-ancestor "$1" "$b" 2>/dev/null && return 0; done; return 1; }

echo "== Worktrees (clean and merged into one of: $BASES)"
CWDS=$(lsof -a -d cwd -Fn 2>/dev/null | sed -n 's/^n//p')   # working folders of every running process
# Without it a long run in an idle worktree can't be seen; remove no worktree then.
[ -n "$CWDS" ] || echo "skipping worktree removal: lsof returned no working folders"
for w in .claude/worktrees/*/; do
  [ -d "$w" ] || continue
  n=$(basename "$w")
  case "$KEEP" in *" $n "*) echo "keep $n (asked)"; continue ;; esac
  # A Package.resolved bump alone is not work worth keeping.
  # Here-strings, not `echo | grep -q`: under pipefail an early grep exit (SIGPIPE) reads as no match.
  if ! st=$(git -C "$w" status --porcelain); then echo "keep $n (git status failed)"; continue; fi
  if [ -n "$st" ] && grep -qv 'Package.resolved$' <<< "$st"; then echo "keep $n (uncommitted changes)"; continue; fi
  if ! merged "$(git -C "$w" rev-parse HEAD)"; then echo "keep $n (unmerged commits)"; continue; fi
  # A long run can outlive its idle session; removing its worktree breaks it.
  [ -n "$CWDS" ] || continue
  if grep -qE "^$ROOT/${w%/}(/|$)" <<< "$CWDS"; then echo "keep $n (a process is running in it)"; continue; fi
  echo "remove $n"
  run git worktree remove --force "$w"
done
run git worktree prune

echo "== Local branches merged into one of: $BASES"
in_use=$(git worktree list --porcelain | sed -n 's#^branch refs/heads/##p')
for b in $(git for-each-ref --format='%(refname:short)' refs/heads); do
  case "$b" in dev|main|master|testflight) continue ;; esac
  grep -qxF "$b" <<< "$in_use" && continue
  merged "$b" || continue
  echo "delete branch $b"
  run git branch -D "$b"
done

echo "== Repo build output"
[ -d .derived ] && { echo "remove .derived"; run rm -rf .derived; }
find . -name Package.swift.bak -not -path './.claude/worktrees/*' | while read -r f; do echo "remove $f"; run rm -f "$f"; done

echo "== Xcode DerivedData for workspaces that no longer exist"
for d in "$DD"/*-*/; do
  [ -d "$d" ] || continue
  # Folders without an info.plist (leftover xcodebuild output) stay until our project names are known.
  ws=$(plutil -extract WorkspacePath raw "$d/info.plist" 2>/dev/null || true)
  [ -n "$ws" ] || continue
  # Our repo, or a workspace copied into a Claude scratch folder (/tmp/claude-<uid>/<slug>...).
  case "$ws" in "$ROOT"/*|"$TMP/$SLUG"*|"/tmp/claude-$(id -u)/$SLUG"*) [ -e "$ws" ] && continue ;; *) continue ;; esac
  echo "remove $(basename "$d")"
  run rm -rf "$d"
done

echo "== Claude scratch and task folders for worktrees that are gone"
for t in "$TMP/$SLUG--claude-worktrees-"*; do
  [ -d "$t" ] || continue
  n=${t#"$TMP/$SLUG--claude-worktrees-"}
  [ -d ".claude/worktrees/$n" ] && continue
  # A session that ran in a removed worktree may still be running and writing here.
  case "$KEEP" in *" $n "*) echo "keep $(basename "$t") (asked)"; continue ;; esac
  echo "remove $(basename "$t")"
  run rm -rf "$t"
done

echo "== Build output in idle session scratchpads ($TMP/s/*/scratchpad)"
# Removes only folders shaped like Xcode derived data, and .xcresult bundles, up to two levels
# down; never anything in or under a git work tree. A scratchpad is idle when nothing in it
# changed for 3 hours and no process has a file open (or its working folder) in its session folder.
# Names are compared exactly: APFS is case-insensitive, so `test -d x/Build` also finds `build/`.
exact() { local p="$1" part; shift; for part in "$@"; do grep -qxF "$part" <<< "$(ls -1a "$p" 2>/dev/null)" || return 1; p="$p/$part"; done; }
is_derived() {
  case "$(basename "$1")" in *.xcresult) return 0 ;; esac
  exact "$1" Build Products || exact "$1" Build Intermediates.noindex || exact "$1" ModuleCache.noindex && return 0
  exact "$1" info.plist && plutil -extract WorkspacePath raw "$1/info.plist" >/dev/null 2>&1
}
in_git() { exact "$1" .git || git -C "$1" rev-parse --is-inside-work-tree >/dev/null 2>&1; }
subdirs() { find "$1" -mindepth 1 -maxdepth 1 -type d -print0 2>/dev/null; }
# This session's own scratchpad can't be detected (no variable names it), so --apply needs it in --keep.
SCRATCH_KEPT=0
for k in $KEEP; do case "$k" in *[!A-Za-z0-9_-]*) continue ;; esac; [ -d "$TMP/s/$k" ] && SCRATCH_KEPT=1; done
OPEN=""; FREED=0; SKIP=""
if [ $APPLY = 1 ] && [ $SCRATCH_KEPT = 0 ]; then SKIP="pass --keep <your scratch id> with --apply"; fi
[ -z "$SKIP" ] && for s in "$TMP"/s/*/scratchpad; do
  [ -d "$s" ] || continue
  id=$(basename "$(dirname "$s")")
  in_git "$s" && continue
  found=()
  while IFS= read -r -d '' d; do
    in_git "$d" && continue
    if is_derived "$d"; then found+=("$d"); continue; fi
    while IFS= read -r -d '' e; do
      in_git "$e" && continue
      is_derived "$e" && found+=("$e")
    done < <(subdirs "$d")
  done < <(subdirs "$s")
  [ ${#found[@]} -gt 0 ] || continue
  case "$KEEP" in *" $id "*) echo "keep $id (asked)"; continue ;; esac
  if [ -z "$OPEN" ]; then
    # One slow (~20 s) pass, only once there is something to remove. Without it, removing is unsafe.
    OPEN=$(lsof -Fn 2>/dev/null)
    if [ -z "$OPEN" ]; then SKIP="lsof returned nothing"; break; fi
    OPEN=$(echo "$OPEN" | sed -n 's/^n//p' | sed 's#^/tmp/#/private/tmp/#')
  fi
  if grep -qE "^$TMP/s/$id(/|$)" <<< "$OPEN"; then echo "keep $id (a process has files open in it)"; continue; fi
  if [ -n "$(find "$s" -mmin -180 -print -quit 2>/dev/null)" ]; then echo "keep $id (changed in the last 3 hours)"; continue; fi
  for d in "${found[@]}"; do
    kb=$(du -sk "$d" | cut -f1); FREED=$((FREED + kb))
    echo "remove ${d#"$TMP/s/"} (about $((kb / 1024)) MB)"
    run rm -rf "$d"
  done
done
if [ -n "$SKIP" ]; then echo "skipped: $SKIP"; else
  GB=$(awk -v k="$FREED" 'BEGIN { printf "%.1f", k / 1048576 }')
  if [ $APPLY = 1 ]; then echo "scratch build output freed: about $GB GB"; else echo "scratch build output to free: about $GB GB"; fi
fi

echo "== Simulators whose runtime is gone"
run xcrun simctl delete unavailable

[ $APPLY = 1 ] || echo "Dry run. Rerun with --apply to delete."
