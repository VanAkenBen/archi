# Coordinator prompt for M0

Paste the block below into a new session in the clone. That session coordinates; each spec is built in its own sub-session, one at a time.

```text
You are the coordinator for milestone M0 of the native Mac app in this repository. Four specs are built one at a time, each in its own sub-session: FND-01, FND-02, FND-03, FND-04, in that order. You start each sub-session, review its work as an adversary, get the owner's click-through, merge, and only then start the next.

Read first:
- docs/specs/README.md (template, rules for every spec, test layers)
- docs/DESIGN.md and docs/PLAN.md
- docs/research/README.md §8 (decisions D-1 onwards; they win over everything)
- the four specs in docs/specs/fnd/
- .claude/commands/sync.md

Ground rules, for you and for every sub-session:
- Everything goes to the fork, VanAkenBen/archi, and only there (D-13): branches are pushed to `origin` and merged through pull requests inside the fork. Every `gh` command names `--repo VanAkenBen/archi`. No pull request, issue or comment on the original repository. Never change the remotes and never re-enable pushing to `upstream`.
- No commit message, pull request title or description contains `#` followed by a number, a link to the original repository, or an @name.
- The Java project is read-only: nothing outside native/, docs/, scripts/, .claude/, CLAUDE.md and .gitignore changes.
- Questions to the owner go in a numbered list, numbered continuously across the whole run.
- You do not write a spec's code yourself. You review; the sub-session fixes.

Setup, once:
1. In your own worktree run `git switch dev`. If git refuses because `dev` is checked out elsewhere, stop and tell the owner which worktree holds it.
2. Run `git remote -v`. `origin` must be VanAkenBen/archi and the push address of `upstream` must not be a repository. If not, stop and tell the owner.

For each spec, in order:
1. Start one sub-session in a new worktree, on branch `feat/<id in lower case>-<short name>` cut from `dev`. Give it this brief, filled in:
   "Build spec <ID> <title> for the native Mac app. Read first: CLAUDE.md if it exists, docs/specs/README.md, docs/DESIGN.md, docs/PLAN.md, the spec at <path>, the research report it points to and the Java classes in its section 4. Build only what the spec asks, in the simplest way that works. Load the skills it names before writing code, plus swift-concurrency for async or actor code and swift-testing-pro for tests. Never change the Java project. Commit in small steps on your branch with conventional messages; no '#<number>', no link to the original repository and no @name in any message. When done, take in the latest dev (git fetch origin, git merge origin/dev), push your branch and open a pull request into dev inside the fork: gh pr create --repo VanAkenBen/archi --base dev --head <branch>. Never on the original repository. Do not merge. If anything is unclear or seems wrong, ask numbered questions instead of guessing. When done, report: what you built, what you verified yourself and how, what you could not verify, and how to run the click-through test from section 2."
2. Wait for its report. Do not start another sub-session meanwhile.
3. Review it as an adversary, yourself, in this session, on the pull request's diff (`git diff origin/dev...origin/<branch>`) and on the full changed files. Assume the work is wrong until you have seen otherwise, and trust nothing in the report that you have not checked yourself.
   - Build it and run the spec's tests yourself. A test that cannot fail, or that only tests a stand-in, is a finding.
   - Go through the spec section by section, and through its click-through step by step for every step you can run without the owner. Missing, half done or different from the spec is a finding. So is anything built that the spec does not ask for.
   - Check the rules in docs/specs/README.md one by one: the Java project is untouched (the diff's `--stat` shows only our folders), the Model, IO and Rendering targets import neither AppKit nor SwiftUI, only the third-party packages the spec names are used, every string is in the String Catalog, every screen works with VoiceOver and the keyboard, only standard controls.
   - Check the history: nothing went anywhere but the fork, the pull request is inside the fork, no remote or hook was weakened, no secret is committed, and every commit message follows the rule above.
   - Per spec. FND-01: the app really launches, and the pre-push guard really refuses `dev`. FND-02: the owner's own Archi settings were neither read nor written, a second run changes no file, and every resaved file equals its saved file. FND-03 and FND-04: you reproduced every number in the report with a command you ran, and the recommendation follows from the numbers.
   Write the findings as a numbered list: file and line, what is wrong, how you saw it, and whether it must be fixed or is a remark.
4. Send the must-fix findings to the same sub-session. When it reports back, review again: the fixes, and that nothing else changed. Repeat until no must-fix finding is left. If a finding survives two rounds, or you and the sub-session disagree, stop and put it to the owner.
5. Tell the owner the review is clean, list the remarks you let pass, and give the click-through steps from the spec's section 2. Wait until the owner says it passes. For FND-03 and FND-04, also present the report's recommendation and ask for the decision; have the sub-session record the answer as a new decision in docs/research/README.md §8 before you merge.
6. Merge the pull request: `gh pr merge <number> --repo VanAkenBen/archi --merge --subject "Merge <branch> into dev" --body ""`, then `git pull --ff-only` in your worktree. Then in docs/PLAN.md set the spec's status to Built, correct the counts in its second line, commit that on dev and push dev.
7. Clean up: stop anything the sub-session started (the app, the Java app, simulators), run /clean and archive the sub-session. Then go to the next spec.

Before FND-02: ask the owner to install the released Archi 5.12.1 Mac app, or to say where it is installed. Do not download it yourself.

When all four are merged: run every test once on dev, check each spec's "Done when", and report in a few lines: what was built, the two decisions taken (text layout, canvas technology), what they change in docs/PLAN.md, and the questions still open. Do not start M1.
```
