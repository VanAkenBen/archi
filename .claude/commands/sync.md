---
description: Commit, push, take in the latest dev, and merge the current branch into dev through its pull request in the fork
argument-hint: "[commit message]"
---

Bring the current work into `dev`, following the git rules in CLAUDE.md. Use `$ARGUMENTS` as the commit message when given.

**Everything goes to the fork and only there** (D-13). `origin` is `VanAkenBen/archi`, which is public. Every `gh` command names it with `--repo VanAkenBen/archi`, because a pull request made in a fork goes to the original repository unless told otherwise.

1. **Check where you are.** Run `git status` and `git branch --show-current`.
   - On `master`: stop and tell the user; it mirrors upstream Archi and takes no work of ours.
   - On `dev` with uncommitted changes: create a feature branch first (`git switch -c <type>/<short-name>`, named after the changes).
   - Nothing to commit and nothing ahead of `origin/dev`: say so and stop.
2. **Commit** all changes on the feature branch. Use `$ARGUMENTS` as the message, or write one in the repo's style (`docs(specs): …`, `feat(model): …`). No `#` followed by a number, no link to the original repository and no @name in any message, pull request title or description: GitHub shows such references to the original project. Never commit secrets such as `*.p8` keys or `.env` files: the fork is public.
3. **Take in the latest dev:** `git fetch origin`, then `git merge origin/dev` into the branch. If there are conflicts, resolve the obvious ones; for anything unclear, stop and ask the user, showing the conflicting files.
4. **Push** the branch: `git push -u origin <branch>`. Never push to `upstream`; it is disabled in this clone on purpose.
5. **Pull request into dev:** if the branch has none, open one with `gh pr create --repo VanAkenBen/archi --base dev --head <branch>`, with a short title and a summary of the changes. A session that builds a spec for a coordinator stops here: the coordinator reviews and merges.
6. **Merge** with a merge commit, never squash: `gh pr merge <number> --repo VanAkenBen/archi --merge --subject "Merge <branch> into dev" --body ""`. The subject is given because GitHub's own contains a `#` and a number. Don't merge while the pull request isn't mergeable; report why instead.
7. **Update local dev:** `git fetch origin` and, if `dev` is not checked out in another worktree, `git switch dev && git pull --ff-only`, then switch back. If another worktree holds `dev` (a coordinator session's), leave it: that session pulls.
8. **Report** in a few lines: the commits, the pull request link, the merge commit, and anything skipped.

Never open a pull request, an issue or a comment on the original repository (`archimatetool/archi`) without the owner asking. A contribution there is a separate step: a clean branch cut from `upstream/master` that holds only `native/` (P12).
