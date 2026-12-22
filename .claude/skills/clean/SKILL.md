---
name: clean
description: Free disk in this repo: remove merged session worktrees, merged local branches, .derived, stale Xcode DerivedData, old Claude scratch folders, build output in idle session scratchpads and unavailable simulators. Use when the owner asks to clean up, free space, or remove stray derived data or scratch pads.
---

# /clean

`scripts/clean.sh` does the work. It is a dry run unless you pass `--apply`. Both came from Swift Business Studio on 2026-12-21.

## Steps

1. **Find worktrees still in use.** Call `mcp__ccd_session_mgmt__list_sessions` (limit 50). Every worktree whose session is running, has an open PR, or was active in the last few hours gets `--keep <folder name>`. Never remove the worktree this session runs in. Also pass `--keep <id>` for your own scratchpad (`/private/tmp/claude-<uid>/s/<id>/scratchpad`, from your environment). The script cannot detect it (`$TMPDIR` is under `/var/folders`, no variable names the id), so `--apply` skips the scratch section unless at least one `--keep` names a folder under `s/`.
2. **Dry run:** `scripts/clean.sh --keep <name> ...`. Read the list. Anything the script keeps for "uncommitted changes" or "unmerged commits" stays; tell the owner which ones and why, and do not force them.
3. **Apply:** call `list_sessions` again and keep every running session's `cwd`, then run the same command with `--apply`. It can be slow, so run it with `run_in_background` and wait for the notification instead of polling.
4. **Report** what was freed (`df -h ~` before and after) and what was kept.

## What it removes and what it never touches

| Removed | Kept |
|---|---|
| `.claude/worktrees/*` that are clean (a lone `Package.resolved` change counts as clean) and whose HEAD is in `origin/dev`, `origin/main`, `origin/master` or `upstream/master` | Worktrees with real changes or commits in none of those, or with a process still running in them |
| Local branches merged into one of those, not checked out anywhere | `dev`, `main`, `master`, `testflight`; remote branches (deleting those is the owner's call) |
| `.derived/` (isolated xcodebuild output, rebuilt on demand), `Package.swift.bak` | `*.p8` keys, `.env` files, `xcuserdata/` (the owner's schemes and breakpoints), Maven's `target/` folders |
| `~/Library/Developer/Xcode/DerivedData/*` whose `WorkspacePath` was inside this repo and no longer exists | DerivedData of other projects, the shared module caches, folders without an `info.plist` |
| `/private/tmp/claude-<uid>/<repo slug>--claude-worktrees-<name>` for worktrees that are gone | Scratch folders of live worktrees |
| Build output in `/private/tmp/claude-<uid>/s/*/scratchpad/` up to two levels down: folders shaped like DerivedData (`Build/Products`, `Build/Intermediates.noindex`, `ModuleCache.noindex` or an `info.plist` with `WorkspacePath`, names matched case-exactly) and `.xcresult` bundles, when nothing in that scratchpad changed for 3 hours and no process has a file open in the session folder | Everything else in a scratchpad (notes, `.md`, `.png`, a project's `build/`); never anything in or under a git worktree; scratchpads of live sessions and those passed with `--keep <id>`; the whole section when `lsof` returns nothing |
| Simulators with an unavailable runtime (`simctl delete unavailable`) | Other simulators |

`master` mirrors upstream Archi, so a clean worktree that sits on an upstream commit holds nothing of ours and counts as merged.

## Not brought over

- `--server-build`: there is no server here.
- DerivedData folders without an `info.plist` were matched by project name in Swift Business Studio. Add that rule once the Xcode workspace and its package names exist.
- Docker pruning: nothing here uses Docker.

## Learned so far

Carried over from Swift Business Studio; each one cost something there.

- A session started after the first `list_sessions` can work in a worktree whose folder name came from an archived session. Call `list_sessions` again right before `--apply` and keep every running session's `cwd`, whatever its folder name.
- Several sessions can share one worktree. Check every session's `cwd`, not only the running one.
- A session can keep running after its worktree is gone, still writing to its scratch folder under the old worktree name. `--keep <old name>` also keeps that folder.
- A merged, clean worktree of an idle session can still host a long run. The script keeps worktrees where any process has its working directory; when removing one by hand, check `lsof -a -d cwd | grep <worktree>` first.
- A worktree can keep commits not on `dev` even though its PR merged (the work landed through another branch). The script keeps it; ask the owner before removing it by hand.
- The script deletes the coordinator's own branch once it is merged; the session goes on from a detached HEAD, nothing is lost. Renamed session branches leave merged `claude/…` names behind, which it deletes too.
- Subagent worktrees (`agent-<id>`) are `git worktree lock`ed by their parent session's pid, so `git worktree remove --force` refuses them. When that pid is gone (`kill -0 <pid>` fails), `git worktree unlock`, then remove.
- Worktrees can live outside `.claude/worktrees/`. The script only looks there; check `git worktree list` after `--apply` and remove leftovers by hand when clean, merged and no process has its cwd there.
- `du` across worktrees takes minutes; use `df` before and after. While sessions build, `df` can show less free space after a cleanup than before.
- The per-session scratch folders under `/private/tmp/claude-<uid>/s/` can hold tens of GB of build output. Check `du -sh /private/tmp/claude-<uid>/s` when space runs low.
- Erasing a simulator (`xcrun simctl erase <udid>`) only moves its data to `$TMPDIR/Deleting-<uuid>/`. Ask the owner first, and afterwards remove those folders for the erased UDIDs and check `df` again. The script doesn't do this.
- APFS is case-insensitive: `test -d x/Build` also matches a project's `build/`. Match folder names exactly (`ls | grep -x`) before deleting anything by name.
- Under `set -o pipefail`, `cmd | grep -q` can report no match: grep quits early, the writer gets SIGPIPE and the pipeline fails. The script has no `| grep -q`: capture the output, then `grep -q … <<< "$X"`, and guard empty output first.
- A review checkout in a session's scratchpad, built with `xcodebuild` without `-derivedDataPath`, leaves a folder in Xcode's DerivedData whose `WorkspacePath` is outside the repo, so the script does not match it. Build review checkouts with `-derivedDataPath .derived`; otherwise remove that folder by hand once its `WorkspacePath` is gone.
- An app target that was removed (the `CanvasSpike` app of FND-04) leaves its data in `~/Library/Containers/<bundle id>`, also for its UI test runner. The script does not look there, and macOS lets a shell empty such a folder but not delete it ("Operation not permitted"). Do not work around that; tell the owner, who can remove the folder in the Finder.

When a cleanup teaches you something new (a new kind of leftover, a false positive), add it to the script or to this list in the same session.
