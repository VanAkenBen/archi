# Archimate (working name)

A native Mac app for ArchiMate models, built next to the Java app Archi in the owner's fork `VanAkenBen/archi`. Both apps open and save the same `.archimate` files.

- **The Java project** is everything outside our own folders: the `com.archimatetool.*` and `org.opengroup.*` bundles, `tests/`, `other/`, `pom.xml` and the rest. It is the reference to port from and the oracle for files and views. It is read-only: never change it. The one exception is `.gitignore`, which has our lines at its end.
- `native/`: the app. `Archimate.xcworkspace` holds the app project (`App/Archimate.xcodeproj`: the app and its UI tests) and one Swift package (`Packages/ArchimateKit`: `ArchimateModel`, `ArchimateIO`, `ArchimateRendering`, `ArchimateCanvas`, `ArchimateFeatures` and the command-line tool `archimate`). The app's name, bundle identifier and signing team are in `App/Config/App.xcconfig`.
- `docs/`: research, design, plan and specs.
- `scripts/`: `install-hooks.sh` (the push guard) and `clean.sh` (`/clean`).
- `.claude/`: `/sync`, `/clean`, three vendored skills and the plugin settings.

`docs/`, `scripts/`, `.claude/` and this file stay on this Mac and never go to GitHub.

Read before building: the spec template and the rules for every spec in [docs/specs/README.md](docs/specs/README.md), the scope in [docs/DESIGN.md](docs/DESIGN.md) and the build order in [docs/PLAN.md](docs/PLAN.md). Decisions D-1 onwards in [docs/research/README.md](docs/research/README.md) §8 win over everything else.

## Baseline

The port follows upstream commit `04778f21a`: nine commits past release 5.12.1, model version 5.0.0. A spec checked against a later commit says so.

## Standing rules

Taken over from Swift Business Studio.

- **Build the minimum.** Build only what the current spec needs, in the simplest way that works. No speculative abstractions, configuration or future-proofing. When unsure between two options, pick the simpler one and move on.
- **Short code comments.** Say why, not what the code already says. No long explanations or commented-out code.
- **Few subagents.** Do the work and verify it yourself in the main thread. Use a subagent only for a genuinely independent, large piece of work, and almost never for verification.
- **Questions to the owner** always go in a numbered list, each understandable without opening the spec.
- **Native SwiftUI with standard controls.** No custom-drawn buttons, tabs or fields. AppKit only where SwiftUI is not enough, such as the canvas.
- **Accessibility on every screen:** VoiceOver, full keyboard access and increased contrast. From APP-01 on, the UI test of every screen also runs Apple's accessibility audit (`performAccessibilityAudit()`), once in the light and once in the dark appearance. It may ignore one issue, the missing description of the window's container group, which SwiftUI makes itself; any other exception needs a comment that says why.
- **String Catalogs from day one,** with generated symbols. English only for now.
- **Clean up after every session.** Once the session's branch is merged into `dev`, delete the branch, remove its worktree and stop anything the session started: the app, test runners, simulators, the Java app. Leave nothing running or dangling for the next session.

## Build and test

Command-line builds go to `.derived/` at the repo root, never to the default DerivedData.

```bash
swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests
xcodebuild test -workspace native/Archimate.xcworkspace -scheme Archimate -destination 'platform=macOS' -derivedDataPath .derived
swift run --package-path native/Packages/ArchimateKit archimate --version
```

The `Archimate` scheme runs the app's UI tests and the package tests listed in it. A spec runs only its own tests (`--filter`, `-only-testing:`); each milestone ends with one full run.

## Git

- Feature branches off the local `dev`, named `feat/<spec id in lower case>-<short-name>`, merged locally with a merge commit by `/sync`. Never squash, never fast-forward.
- `master` mirrors upstream and takes no work of ours.
- **Nothing is pushed** unless the owner asks (D-8, P11). Then only a clean branch cut from `upstream/master` that holds only `native/` goes to the fork, `origin` (P12). Pushing to `upstream` is disabled in this clone and stays disabled. No pull requests, issues or comments on the original repository.
- The `pre-push` hook guards this: it refuses any push that is not to `origin`, and any branch whose files or unpublished commits include `docs/`, `scripts/`, `.claude/` or `CLAUDE.md`. `scripts/install-hooks.sh` installs it once per clone, for every worktree. Never skip it with `--no-verify`.
- **Commit messages** are conventional (`feat(model): …`, `docs(specs): …`) and contain no `#` followed by a number, no link to the original repository and no @name: once published, GitHub shows such references to the original project.

## Skills

Load the relevant skill before writing or reviewing that kind of code, every time.

| Work | Skill |
|---|---|
| Any SwiftUI code or review | `swiftui-pro` (plugin) |
| UI design and design review | `apple-hig` |
| async/await, actors, `Sendable`, Swift 6 concurrency | `swift-concurrency` (plugin) |
| Swift Testing tests (`@Test`, `#expect`) | `swift-testing-pro` |
| Accessibility (VoiceOver, keyboard) | `ios-accessibility` |
| Localization, String Catalogs (`.xcstrings`) | `ios-localization` |

The plugins are declared in `.claude/settings.json`. `swift-testing-pro`, `ios-accessibility` and `ios-localization` are vendored in `.claude/skills/`; `apple-hig` is installed for the owner's account.
