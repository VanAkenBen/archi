# FND-01 Repository, workspace and rules

Milestone: M0 · Depends on: – · Introduces: a guard against pushing our working files; `CLAUDE.md`; `native/` with the Xcode workspace, the Swift package, the Mac app and the command-line tool

Changed after building (D-13, 2026-12-22): work is now pushed to the fork. The guard only refuses remotes other than `origin`, and `/sync` merges through a pull request. Click-through steps 6 and 7 and the guard described below are the earlier rule.

## 1. Goal

The clone is ready to build in. It has the standing rules in `CLAUDE.md`, a guard that keeps our working files off GitHub, and under `native/` an Xcode workspace with one Swift package and a Mac app that launches. Nothing in it does anything yet; every later spec starts from here. The Java project is not touched, and nothing is pushed.

## 2. Click-through test

1. In the clone, run `git remote -v`. `origin` is `VanAkenBen/archi`; `upstream` is `archimatetool/archi` with a push address that is not a repository.
2. Open `native/Archimate.xcworkspace` in Xcode, choose the Archimate scheme and run it. One window opens and shows the app's name and version.
3. Switch the Mac between light and dark appearance: the window follows. Turn on VoiceOver: it reads the name and the version.
4. In Xcode, run the tests (Product → Test). They pass.
5. In Terminal: `swift run --package-path native/Packages/ArchimateKit archimate --version` prints the same version.
6. Change one word in a file under `docs/` on a new branch and run `/sync`. The change is merged into the local `dev` with a merge commit. `git ls-remote --heads origin` still lists only `master`.
7. Run `git push origin dev`. The push is refused, with a message that names the folders that must stay on this Mac.
8. Run `git diff upstream/master --stat -- . ':!native' ':!docs' ':!scripts' ':!.claude' ':!CLAUDE.md' ':!.gitignore'`. It prints nothing: no file of the Java project changed.

## 3. Data model

None.

Layout this spec creates:

- `native/Archimate.xcworkspace`: the workspace, holding the app project and the package.
- `native/App/Archimate.xcodeproj`: the Mac app target `Archimate` and its UI test target.
- `native/Packages/ArchimateKit/`: one Swift package. Library targets `ArchimateModel`, `ArchimateIO` (depends on Model), `ArchimateRendering` (Model), `ArchimateCanvas` (Rendering), `ArchimateFeatures` (IO, Rendering); executable target `archimate` (IO, Rendering, Features). Each is empty apart from what this spec needs.
- `CLAUDE.md` at the repo root:
  - What the repo is: the Java project (read-only reference) and our own folders.
  - The baseline: upstream commit `04778f21a`, release 5.12.1, model version 5.0.0.
  - Standing rules, taken over from Swift Business Studio: build the minimum; short code comments; few subagents; questions to the owner in a numbered list; native SwiftUI with standard controls; accessibility on every screen; String Catalogs from day one; clean up after every session.
  - Git: feature branches off the local `dev`, merged locally with a merge commit (`/sync`); `master` mirrors upstream; nothing is pushed unless the owner asks, and then only a clean branch with `native/` to the fork (D-8, P11, P12); no `#<number>`, upstream link or @name in a commit message.
  - The skills table: `swiftui-pro`, `apple-hig`, `swift-concurrency`, `swift-testing-pro`, `ios-accessibility`, `ios-localization`.
  - Pointers to `docs/specs/README.md`, `docs/DESIGN.md` and `docs/PLAN.md`.
- `scripts/install-hooks.sh` and the `pre-push` hook it installs in the clone (shared by every worktree). The hook refuses to push any branch whose files include `docs/`, `scripts/`, `.claude/` or `CLAUDE.md`, and any push that is not to `origin`.
- `.claude/settings.json`: the plugins Swift Business Studio enables (`swiftui-pro`, `swift-concurrency`, `swift-lsp`).
- `.gitignore`, lines added at the end: `.DS_Store`, `.build/`, `.swiftpm/`, `xcuserdata/`, `DerivedData/`, `*.xcuserstate`, `/.derived/`, `.claude/settings.local.json`, `.claude/worktrees/`. This is the only file of the Java project that changes.

## 4. Java reference

None. Nothing is ported in this spec.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The app: macOS 27.0, Swift 6 language mode, hardened runtime, App Sandbox on (D-11) with read and write access to files the user selects.
- Bundle identifier `io.github.vanakenben.archimate` (D-10). Signed to run locally, with no team set, until a release is near.
- One placeholder window with the app's name and version, until APP-01 replaces it with the document window. No document type yet.
- The standard menus a SwiftUI app gets, unchanged.
- The app's name, bundle identifier and signing team are build settings in one place (`native/App/Config/App.xcconfig`), so the working name can change without touching code.

## 6. Automation

`archimate --version` and `archimate --help`, built on swift-argument-parser (Apple, Apache 2.0), the only third-party package in this spec.

## 7. File compatibility

None: no model file is read or written.

## 8. Localization

The app gets a String Catalog with generated symbols. Two strings: the app's name as shown in the window, and `Version %@`. English only.

## 9. Tests

- L1 Unit: one test in `ArchimateModelTests` that reads the version constant, so the package's test target is proven to run. Other targets get a test target when they get logic.
- L3 UI: the app launches and its window shows the name and the version.
- The `pre-push` hook, run by hand against three cases: `dev` to `origin` is refused, a branch with only `native/` to `origin` passes (dry run), anything to `upstream` is refused.

## 10. Done when

Tested code is merged to the local `dev` and the click-through passes.
