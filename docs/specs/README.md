# Specs

One spec = one fully testable feature, at most about 3–4 days of work. Split anything bigger.
Specs live in `docs/specs/<prefix in lower case>/`. The order is in [PLAN.md](../PLAN.md), the scope in [DESIGN.md](../DESIGN.md), and the decisions D-1 onwards in [research §8](../research/README.md). Decisions win over everything else.

## Template

File name: `<ID>-<short-name>.md`, e.g. `FND-01-repository-workspace-and-rules.md`.
Header line, taken from the PLAN.md row: `Milestone: <M0–M5> · Depends on: … · Introduces: …`

1. **Goal**: one paragraph.
2. **Click-through test**: the steps the owner runs on the Mac to see the feature work, with the Java app beside it where that helps.
3. **Data model**: only types and fields that are new or changed in this spec.
4. **Java reference**: the Java classes this spec ports, with their paths; the behaviour that must match; what is different on purpose and why. "None" for work with no Java counterpart.
5. **UI on macOS**: screens and flows. Starts with a **Skills** line naming the skills to load before building or reviewing that UI: `swiftui-pro`, `apple-hig`, `ios-accessibility` and `ios-localization`, plus any others the spec needs.
6. **Automation**: the command-line options and App Intents this spec adds, or "none".
7. **File compatibility**: what the spec reads and writes, and what the Java app sees when it opens the result.
8. **Localization**: new strings go in the String Catalog.
9. **Tests**: which layers apply and what each covers.
10. **Done when**: tested code is merged to `dev` and the click-through passes.

## Rules that apply to every spec

- **The Java project is read-only.** Nothing outside `native/`, `docs/`, `scripts/`, `.claude/`, `CLAUDE.md` and `.gitignore` changes. The baseline for the port is upstream commit `04778f21a` (nine commits past release 5.12.1, model version 5.0.0); a spec checked against a later commit says so.
- **Everything goes to the fork and only there (D-8, D-13).** `origin` is the fork `VanAkenBen/archi`, which is public. `dev` and the feature branches are pushed there and merged through pull requests inside the fork. Pushing to `upstream` is disabled in the clone and stays disabled. No pull requests, issues or comments on the original repository.
- **Commit messages, pull request titles and descriptions** contain no `#` followed by a number, no link to the original repository and no @name: GitHub shows such references to the original project.
- **Files (P3, P10).** Saving a model that was not changed gives the same bytes as the Java app. The model version stays 5.0.0. Nothing the Java app does not know goes into a model file; what the Java app wrote and we do not know is kept.
- **Views (D-9, D-12, D-14).** Inside a view the diagram objects follow the Java app: bounds, shapes, colours, line ends, anchors and routes. Text does not: a label without a font of its own uses the system font at the system's standard size, and the system breaks its lines. So a label can wrap at other places, and what is sized from its text can differ ([text-layout.md](../research/text-layout.md)). Small antialiasing differences are accepted.
- **Native look and feel (D-2, D-12).** Everything around a view uses standard Mac controls, the system's colours and Mac words (Settings, Inspector). No screen copies the Java app's colours or layout. What is carried over from the Java app is how one gets around in it.
- **One window per model (D-7).** Each model is a document with its own window and undo.
- **Where code lives.** Logic goes in the package under `native/Packages/`, screens in the app. The Model, IO and Rendering targets import neither AppKit nor SwiftUI.
- **Undo.** From EDT-01 on, every change to a model is a command on the document's undo.
- **Third-party packages** only when a spec names one, with its licence.
- **Accessibility on every screen:** VoiceOver, full keyboard access, increased contrast.
- **Localization from day one:** String Catalogs with generated symbols. English only for now.
- **Platform:** macOS 27.0 and Swift 6, as in Swift Business Studio (proposed; DESIGN.md open point 7).
- **Build the minimum.** Only what the spec asks for, in the simplest way that works.

## Test layers

| Layer | What | When |
|---|---|---|
| L1 Unit | Pure logic, including the Java tests carried over to Swift Testing | Always where there is logic |
| L2 Parity | Output compared with the Java app's reference output (FND-02): saved bytes, CSV, exchange XML, element bounds, view pictures | Any spec that reads, writes, lays out or draws |
| L3 UI | XCUITest on the Mac; from APP-01 on with Apple's accessibility audit on every screen (CLAUDE.md) | Any spec with screens |
| L4 Performance | Open, draw and drag with the large model | Rendering and canvas specs |

### Test scope

A spec tests only what it changes, so test time stays short: build only the targets it touches and run only its own tests (`swift test --filter …`) and its own UI tests. Every milestone ends with one session that runs everything and compares the whole corpus with the reference output.

### Reference output

`native/Reference/` holds what the Java app 5.12.1 makes of every model in the corpus. `scripts/reference.sh` produces it; nobody edits it by hand. A spec that needs a case the corpus lacks adds a model to the corpus and reruns the script on the same branch.

## Spec list

The specs in build order, with status, are the table in [PLAN.md](../PLAN.md). Change a spec's status there when its file is written (`Specified`) and when it is merged into `dev` and its click-through passed (`Built`).

## Kick-off prompt

Paste into a new session, replacing the spec ID, file and branch:

```text
Build spec FND-01 Repository, workspace and rules for the native Mac app.

Read first:
- CLAUDE.md (standing rules, git flow, skills table)
- docs/specs/README.md (template, rules for every spec)
- docs/DESIGN.md and docs/PLAN.md (scope and build order)
- docs/specs/fnd/FND-01-repository-workspace-and-rules.md (the spec itself)
- the research report the spec points to, and the Java classes in its section 4

How to work:
- Create a feature branch off the latest dev: feat/fnd-01-repository-workspace-and-rules.
- Load the skills the spec names before writing code, plus swift-concurrency for async or actor code and swift-testing-pro for tests.
- Build only what the spec asks for, in the simplest way that works. Never change the Java project.
- If anything is unclear or seems wrong, ask me numbered questions before guessing.
- Write the tests the spec lists and run only those.
- Commit in small steps with conventional messages; no '#<number>', no link to the original repository and no @name in a message.

When it's done:
- Tell me how to run the click-through test from section 2, and what you verified yourself.
- Push your branch and open a pull request into dev inside the fork: gh pr create --repo VanAkenBen/archi --base dev --head <your branch>. Never on the original repository. Don't merge it: it is merged with /sync once the review is clean and the click-through passes.
```
