---
description: Commit the current work and merge the branch into the local dev branch; nothing is pushed
argument-hint: "[commit message]"
---

Bring the current work into the local `dev` branch. Use `$ARGUMENTS` as the commit message when given.

**Nothing leaves this Mac** (owner, 2026-12-21): no push, no pull request, no issue, no comment on GitHub. `dev` holds our specs, rules and scripts, which never go to GitHub.

1. **Check where you are.** Run `git status` and `git branch --show-current`.
   - On `master`: stop and tell the user; it mirrors upstream Archi and takes no work of ours.
   - On `dev` with uncommitted changes: create a feature branch first (`git switch -c <type>/<short-name>`, named after the changes).
   - Nothing to commit and nothing ahead of `dev`: say so and stop.
2. **Commit** all changes on the feature branch. Use `$ARGUMENTS` as the message, or write one in the repo's style (`docs(specs): …`, `feat(model): …`). No `#` followed by a number, no link to the original repository and no @name in any message: once a commit is published, GitHub shows such references to the original project. Never commit secrets such as `*.p8` keys or `.env` files.
3. **Take in the latest dev:** `git merge dev` into the branch. If there are conflicts, resolve the obvious ones; for anything unclear, stop and ask the user, showing the conflicting files.
4. **Merge into dev** with a merge commit, never squash and never fast-forward: `git switch dev && git merge --no-ff <branch> -m "Merge <branch> into dev"`, then switch back. If git refuses because `dev` is checked out in another worktree (a coordinator session's), don't merge: report that the branch is ready and let that session merge it.
5. **Report** in a few lines: the commits, the merge commit, and anything skipped.

**Publishing is a separate step, only when the owner asks for it.** What goes out is a clean branch cut from `upstream/master` that holds only `native/`, pushed to the fork (`origin`, `VanAkenBen/archi`). Never push `dev` or any branch that contains `docs/`, `scripts/`, `.claude/` or `CLAUDE.md`. Pushing to `upstream` is disabled in this clone on purpose: never turn it back on. Never open a pull request or an issue on the original repository without the owner asking.
