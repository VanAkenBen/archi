# A native Mac app next to Archi (proposed)

Research of 2026-12-21 on the Java source at upstream commit `04778f21a` (nine commits past `release_5.12.1`). It follows the research format of Swift Business Studio. The owner's first decisions (2026-12-21) are in §8. The current scope and order are in [DESIGN.md](../DESIGN.md) and [PLAN.md](../PLAN.md); where §3 and §6 below differ from them, those two files win.

Product and module names below are placeholders (open question 2).

## 1. In one paragraph

Archi is a free ArchiMate modelling tool: a Java 25 desktop app built on Eclipse RCP, EMF and GEF, with about 207,000 lines of Java and a Mac version that is the Java app in a Mac wrapper. The owner wants **a second Mac app next to it, fully native** (owner, 2026-12-21): Swift and SwiftUI, with AppKit, Core Graphics and Core Text where SwiftUI is not enough. The two apps live side by side and open and save the same `.archimate` files, so a modeller can move between them and share files with colleagues on Windows and Linux. The native app is not a line-by-line translation. Roughly half of the Java code is generated or is glue to Eclipse frameworks that a Mac app replaces with system frameworks. What has to be rebuilt with care is what those frameworks did for Archi: a model with change tracking, a file reader and writer that match the Java output exactly, and a diagram canvas that lays out and draws every view the way the Java app does.

## 2. What the research found

1. **The model is small once EMF is taken away.** 136 classes and 52,000 lines are almost all generated: 76 hand-written methods in 17 files. Sixty of the 61 element classes add no field. About 25 Swift types cover it ([model-and-file-format.md §1, §4](model-and-file-format.md)).
2. **The file is the contract, and nothing in the Java tests pins it.** `.archimate` is XML with a fixed shape, or a zip of `model.xml` and `images/` when the model has images. No test compares a saved file with an expected one, and there is no old-format fixture. Our reference files must come from running the Java app ([model-and-file-format.md §3](model-and-file-format.md), [tests-and-fixtures.md §3, §7](tests-and-fixtures.md)).
3. **How a diagram looks is decided by code, not by the file.** The file stores bounds, colours, fonts and manual bendpoints. Text wrapping, anchors, the fan and Manhattan routers, label positions and default sizes are computed by Draw2D and GEF, which are not in the repo. Reproducing them is the main risk ([diagram-engine.md §3, §8](diagram-engine.md)).
4. **The diagram engine is 38,600 lines in 313 files,** of which 45 element figures (7,800 lines) and 11 relationship figures are plain drawing that maps directly onto Core Graphics. The interaction code (policies, tools, commands) leans on GEF's design and should be redesigned, not transliterated ([diagram-engine.md §2, §4, §5](diagram-engine.md)).
5. **Undo is one stack per model,** shared by the tree and every open diagram. That fits a Mac document with its own undo manager ([app-shell-and-ui.md §1, §10](app-shell-and-ui.md)).
6. **The shell is wide rather than deep:** one window holding several models, a tree with search, 8 property tabs with 42 sections, 13 preference pages with about 100 keys, about 2,100 user-visible strings (English only), 332 PNG icons ([app-shell-and-ui.md](app-shell-and-ui.md)).
7. **Each feature plug-in has a clear verdict.** Port: CSV, Open Exchange Format, model merge, validator, templates, HTML report. Replace natively: SVG and PDF export, the Visualiser, the command line. Drop: Jasper reports. The canvas plug-in's five model classes are needed from the start, or files with a canvas view cannot be saved ([plug-ins-and-cli.md §1](plug-ins-and-cli.md)).
8. **71% of the Java tests are pure logic.** 842 of 1,180 test methods carry over to Swift Testing nearly line for line, including 320 model tests and 127 for label expressions. Drawing, routing and the saved file have no tests ([tests-and-fixtures.md §1, §6](tests-and-fixtures.md)).
9. **The Java app can be the oracle.** Its command line saves a model in canonical form, exports CSV and exchange XML, and writes one PNG per view through the HTML report. The released app bundles its own Java, so no Java toolchain is needed for that ([tests-and-fixtures.md §7](tests-and-fixtures.md)).
10. **Java plug-ins cannot load in a Swift app.** That includes jArchi (scripting) and coArchi (collaboration), which are separate projects outside this repo and matter to many Archi users ([app-shell-and-ui.md §11](app-shell-and-ui.md)).
11. **Upstream keeps moving:** 55 commits in the last 90 days, one maintainer, the model version last changed for ArchiMate 3.2. The native app needs a pinned baseline and a habit of reviewing upstream changes.

## 3. Scope

### First release

The smallest app a modeller can work in all day and hand the file back to the Java app:

- Open and save any `.archimate` file, plain or archive, old or new, with output identical to the Java app's.
- A document window with the model tree, the views as tabs and an inspector.
- Every ArchiMate view drawn as the Java app draws it, with zoom, export to PNG, PDF and SVG, printing, and Quick Look.
- Editing the model: create, rename, delete, duplicate and move in the tree; properties, documentation, specializations; find and replace; undo for everything.
- Editing diagrams: select, move, resize, nest, connect under the ArchiMate rules, bendpoints, drag from the tree, copy and paste, appearance, notes, groups, images, view references, legends, viewpoints, the magic connector and the format painter.
- The validator.
- A command-line tool for load, save and image export.

### Next

- CSV import and export; Open Exchange Format import and export; merging another model.
- Templates; the HTML report with preview.
- Sketch views and canvas views (shown and saved from the first release, edited from here).
- The relationships matrix, the Navigator, the Visualiser.
- Help and hints from the existing HTML.
- The rest of the command-line options.

### Later

- Scripting compatible with jArchi scripts.
- Collaboration compatible with coArchi repositories.
- iPad and iPhone.
- A native PDF report; Shortcuts and App Intents; Spotlight.

### Won't do

| What | Why | Instead |
|---|---|---|
| Load Java plug-ins (`.archiplugin`) | They are OSGi bundles for a Java runtime | Features built in; scripting later |
| Jasper reports (PDF, RTF, PPTX, ODT, DOCX) | A Java report engine | HTML report; a native PDF report later |
| Windows and Linux | The Java app serves them | Same file format |
| Eclipse workbench behaviour: detachable views, perspectives, a key-binding editor, CSS themes, proxy settings, "reset to defaults" | Platform features a Mac app gets from the system | System appearance, system keyboard shortcuts, standard windows |
| Data only the native app understands inside the model file | The Java app would drop it or refuse the file | App state stays outside the file |
| The shortest-path router, rulers and guides | Dead code in the Java app | – |
| Eclipse cheat sheets | Eclipse only | The help pages |

## 4. Building blocks

One Xcode workspace. Packages hold everything that is not a screen, so the command-line tool and the tests use the same code as the app.

| Block | Holds | Replaces in Java | Depends on |
|---|---|---|---|
| **Model** | Types, containment, ids, change events, copy, validity matrix, viewpoints, integrity check, the command layer with undo | `com.archimatetool.model`, EMF, `editor/model`, GEF commands | Foundation |
| **ModelIO** | `.archimate` reader and byte-exact writer, archive and images, old-model repair, templates | EMF XML, `ArchiveManager`, compatibility handlers, JDOM | Model, a zip library |
| **Rendering** | A drawing interface with Core Graphics and SVG back ends; text layout; figures; connections, anchors and routers; label expressions; presentation defaults per type; export | Draw2D, `diagram/figures`, `ui/factory`, `ui/textrender`, `export.svg` | Model, Core Graphics, Core Text |
| **Canvas** | The interactive diagram view: hit-testing, tools, handles, snapping, drag and drop, in-place text editing, accessibility | GEF, `diagram/editparts`, `policies`, `tools`, `actions` | Rendering, AppKit |
| **Features** | CSV, exchange format, merge, validator, HTML report | The feature plug-ins | Model, ModelIO, Rendering |
| **Command line** | Load, save, export, report, with the Java option names | `com.archimatetool.commandline` | All of the above except Canvas |
| **App** | The document, windows, tree, inspector, palette, settings, menus, help | The Eclipse workbench and the rest of `com.archimatetool.editor` | SwiftUI, everything above |

Design choices that follow from the findings:

- **Model objects are classes with identity,** observable for SwiftUI, and they also publish typed change events for the canvas (finding 1).
- **The writer's tables are generated from `archimate.ecore`** by a script, so attribute order and defaults cannot drift from the Java output (finding 2).
- **Drawing goes through one interface,** so the screen, PNG, PDF and SVG are the same code (finding 7).
- **The canvas is an AppKit view inside SwiftUI,** drawing with Core Graphics and Core Text. SwiftUI's `Canvas` cannot host in-place text editing, drag feedback and accessibility elements well enough. Metal is not expected to be needed; a spike decides (FND-04).
- **One window per model,** as a standard Mac document with its own undo, in place of the Java app's single window (open question 3).

## 5. Boundaries

| With | What they share | Rule |
|---|---|---|
| The Java Mac app on the same Mac | `.archimate` files | Both can be installed. The native app has its own name, bundle id and settings folder, and never touches `~/Library/Application Support/Archi`. It notices when a file changes on disk; the Java app does not, so the same file should not be open for editing in both. |
| The Java source in this repo | The reference to port from | Read-only for us. Every spec names the Java classes it ports and the upstream commit it was checked against. |
| Upstream `archimatetool/archi` | The file format and model version | The native app writes `version="5.0.0"` and nothing the Java app cannot read. We never push, open pull requests or file issues there unasked. Upstream changes are reviewed at the end of every milestone. |
| jArchi and coArchi | Scripts and collaboration repositories | Out of the first release (open question 7). |
| Swift Business Studio | The way of working; possibly canvas code with its Diagrams app | Same spec pipeline, `/sync` and `/clean`. No shared code for now (open question 9). |

## 6. Implementation idea

Stages as in Swift Business Studio: **First release**, **Next**, **Later**. Each row is one spec of at most 3 to 4 days. There are no dates. IDs are proposed; `PLAN.md` will add dependencies.

### M0 Foundation (4 specs)

Done when the workspace builds an empty Mac app, reference output exists for the corpus, and both spikes have an answer.

| Spec | Title |
|---|---|
| FND-01 | Repository, workspace, packages, rules (`CLAUDE.md`), String Catalog, test targets |
| FND-02 | Reference output from the Java app: the model corpus (fixtures, old-format models, one large generated model) and a script that produces canonical saves, CSV, exchange XML, view pictures and element bounds |
| FND-03 | Spike: wrap text like the Java app on a Mac (Draw2D's rules on Core Text measurements, SWT font strings, the 96/72 scaling) |
| FND-04 | Spike: canvas technology and speed with 2,000 objects |

### M1 Model and files (12 specs)

Done when every file in the corpus loads and saves byte for byte like the Java app, from the command line.

| Spec | Title |
|---|---|
| MDL-01 | Model core: types, folders, containment, ids, defaults |
| MDL-02 | Relationships, diagram objects and connections, and their bookkeeping |
| MDL-03 | Change events, copy, lookups and model utilities |
| MDL-04 | The validity matrix and viewpoints |
| MDL-05 | Properties, features, specializations |
| MDL-06 | Sketch and canvas model classes |
| MDL-07 | The integrity check |
| FMT-01 | Read `.archimate` |
| FMT-02 | Write `.archimate`, byte-exact |
| FMT-03 | Archive files and images |
| FMT-04 | Old models, later versions and unknown content |
| CLI-01 | Command line: load, save, new |

### M2 Viewer (19 specs)

Done when the app opens any model and every view matches the Java app's picture in geometry and text wrapping. This is the first build worth putting on a Mac every day.

| Spec | Title |
|---|---|
| RND-01 | Drawing interface, Core Graphics back end, colours and fonts |
| RND-02 | Text layout |
| RND-03 | Figure base, shared shapes, presentation defaults per type |
| RND-04 to RND-07 | The 45 element figures with icons and variants, in four batches |
| RND-08 | Group, note, view reference, image, junction, sketch and canvas figures |
| RND-09 | Connection lines, ends, rounded bends, line jumps |
| RND-10 | Anchors, bendpoints, the fan router |
| RND-11 | The Manhattan router |
| RND-12 | Label expressions |
| RND-13 | Connection labels |
| RND-14 | The legend |
| RND-15 | Viewpoint ghosting and hiding; hidden nested connections |
| EXP-01 | Export to PNG, PDF and SVG, also from the command line |
| APP-01 | The document window: open, tree, view tabs, zoom and scroll |
| APP-02 | The inspector, read-only, with Markdown documentation |
| APP-03 | File type registration next to the Java app, Quick Look and thumbnails |

### M3 Editing the model (10 specs)

Done when a model can be built and changed without a diagram, saved, and opened in the Java app.

| Spec | Title |
|---|---|
| EDT-01 | Commands and undo, save, autosave, changes on disk |
| TRE-01 | Tree editing: new, rename, delete with its cascade, duplicate, move, drag and drop |
| TRE-02 | Tree search, filters and decorations |
| INS-01 | Inspector: name, documentation, type-specific fields |
| INS-02 | Inspector: properties, and the Properties Manager |
| INS-03 | Specializations and their manager; the Image Manager |
| INS-04 | Analysis: used in views, model relations |
| EDT-02 | Find and replace |
| APP-04 | New model, recent files, settings |
| VAL-01 | The validator |

### M4 Editing diagrams (18 specs)

Done when the click-through "model a small landscape from scratch" passes.

| Spec | Title |
|---|---|
| CNV-01 | Canvas: selection, marquee, handles, keyboard, context menu |
| CNV-02 | Move and resize; grid; snap to grid and to geometry |
| CNV-03 | The palette; create an object; edit its name in place |
| CNV-04 | Nesting, and the relationships nesting creates |
| CNV-05 | Create and reconnect connections under the ArchiMate rules |
| CNV-06 | Bendpoints; choosing the router |
| CNV-07 | Drag from the tree onto a view |
| CNV-08 | Copy, cut, paste and Paste Special |
| CNV-09 | Delete from the view and from the model |
| CNV-10 | Align, match size, default size, order |
| CNV-11 | Appearance: fill, line, font, alignment, opacity, gradient, icon |
| CNV-12 | Figure variant, custom image, label expression |
| CNV-13 | Notes, groups, images, view references, legends |
| CNV-14 | Viewpoint, lock, link with the tree |
| CNV-15 | Magic connector, new-element shortcut, format painter |
| CNV-16 | New view, Generate View, duplicate view, overview, full screen |
| CNV-17 | Print |
| CNV-18 | The canvas for VoiceOver and the keyboard |

### M5 Interchange and reports (13 specs)

XCH-01 model merge · XCH-02 CSV export · XCH-03 CSV import · XCH-04 exchange export · XCH-05 exchange import with schema check · TPL-01 templates · RPT-01 HTML report and preview · CLI-02 remaining command-line options · SKT-01 editing sketch views · CAN-01 editing canvas views · NAV-01 relationships matrix and Navigator · VIS-01 Visualiser · HLP-01 help and hints.

### Later

Scripting, collaboration, iPad and iPhone, a native PDF report, App Intents. Not broken down yet.

**Size.** 94 specs from M0 to M5 (76 before the big ones were split on 2026-12-22), all built before any public release (D-5). Specs within a milestone that do not depend on each other can be built in parallel sessions: the element figures, most inspector specs and most Next specs.

**Order.** Files before pictures, pictures before editing: each milestone is checked against the Java app before the next one builds on it. The two spikes come first because their answers shape RND-02 and CNV-01, the two specs most likely to be wrong.

## 7. How specs are written here

The pipeline is Swift Business Studio's: research (this folder) → owner decisions → `docs/DESIGN.md` → `docs/PLAN.md` (every spec in build order with stage, status, dependencies and what it introduces) → one file per spec in `docs/specs/<series>/<ID>-<short-name>.md` → built from a kick-off prompt on a feature branch → `/sync`.

**The ten sections,** with two replaced because there is no server and there are no accounts:

1. **Goal**
2. **Click-through test:** the steps the owner runs in the app, where useful with the Java app beside it.
3. **Data model:** only what the spec adds or changes.
4. **Java reference** (was API): the Java classes it ports, with paths at the baseline commit; the behaviour that must match; what is different on purpose.
5. **UI on macOS**, starting with the Skills line (`swiftui-pro`, `apple-hig`, `ios-accessibility`, `ios-localization`).
6. **Automation** (was AI tools): command-line options and App Intents the spec adds, or "none".
7. **File compatibility** (was Permissions): what is read and written, and what the Java app sees afterwards.
8. **Localization**
9. **Tests**
10. **Done when:** tested code is merged to `dev` and the click-through passes.

**Test layers**

| Layer | What | When |
|---|---|---|
| L1 Unit | Pure logic, including the Java tests carried over to Swift Testing | Always where there is logic |
| L2 Parity | Output compared with the Java app's reference output: saved bytes, CSV, exchange XML, element bounds, view pictures | Any spec that reads, writes, lays out or draws |
| L3 UI | XCUITest on the Mac | Any spec with screens |
| L4 Performance | Open, draw and drag with the large model | Rendering and canvas specs |

## 8. Decisions and proposed defaults

### Decisions

Taken with the owner. They win over everything else in these documents.

| ID | Date | Decision |
|---|---|---|
| D-1 | 2026-12-21 | A second Mac app next to the existing Java Mac app, fully native: Swift and SwiftUI, with AppKit, Core Graphics and the like where needed. macOS is the target. iOS and iPadOS are optional. |
| D-2 | 2026-12-21 | The reason for the app is the look and feel: the owner does not like the current Mac app's and wants a truly native Mac app. |
| D-3 | 2026-12-21 | The work lives in the owner's fork, `VanAkenBen/archi`. Depending on the outcome, the owner may review it and ask for it to be merged into the original repository from the fork. |
| D-4 | 2026-12-21 | It is an open-source contribution. Working name: "Archimate" (as the owner wrote it; DESIGN.md open point 6). |
| D-5 | 2026-12-21 | No public release before the whole plan is built. Milestones are internal checkpoints. |
| D-6 | 2026-12-21 | The released Java app may be installed on this Mac to produce reference output (FND-02). |
| D-7 | 2026-12-21 | One window per model: each model is a Mac document with its own window, tree, views and undo. Not one window for all open models, as in the Java app. |
| D-8 | 2026-12-21 | Work stays local on the owner's Mac and is pushed only to the owner's fork, never to the original repository. In this clone `origin` is the fork and pushing to `upstream` is disabled. |
| D-9 | 2026-12-21 | A view looks the same in both apps: layout, shapes, colours, line ends and the default font follow the Java app. The native look and feel (D-2) is for everything around a view. |
| D-10 | 2026-12-21 | Bundle identifier `io.github.vanakenben.archimate`, chosen at the owner's request to be simple and logical: it follows the fork's address and claims nobody else's domain. Builds are signed to run locally until a release is near; the identifier is one build setting. |
| D-11 | 2026-12-21 | The app runs in the App Sandbox from the first build. |
| D-12 | 2026-12-22 | The owner: "We do not need to match color or UI, we want a native app using Apples defaults, I only want to match the navigation as much as possible." Read next to D-2: no screen copies the Java app's colours or layout, the app takes the system's defaults, and what is carried over from the Java app is how one gets around in it. Asked whether this also covers the inside of a view (D-9), the owner: "Shapes of the diagram objects, but for all navigation like toolbar, sidebar, inspector use the default AppKit/SwiftUI components". The owner also chose that inside a diagram labels use Apple's system font and its own line breaks: they need not use Lucida Grande 12 or wrap where the Java app wraps. So D-12 narrows D-9: the shapes of diagram objects still follow the Java app, the default font and the text wrapping do not. |
| D-13 | 2026-12-22 | Branches, pull requests and reviews live on the owner's fork, `VanAkenBen/archi`, which is public. `dev` and the feature branches are pushed there, with `docs/`, `scripts/`, `.claude/` and `CLAUDE.md`, and each branch is merged into `dev` through a pull request inside the fork. Nothing goes to the original repository. Replaces P11. A public fork is not a release (D-5). |
| D-14 | 2026-12-22 | Asked at which size a label without a font of its own is drawn, the owner: "Can we use Apples default sizes so dynamic type works?" So such a label uses the system's standard text style at the size the system gives, not a fixed 12 points, and follows the system's text size setting. The Java app's font scaling on a Mac (a setting, off by default, that draws every diagram font at its height × 96/72) is left out of the native app. Both follow on D-12; what they mean on a Mac is in [text-layout.md](text-layout.md) §3 and §6. |
| D-15 | 2026-12-22 | Asked which of the three candidates of the FND-04 spike the canvas is built on, the owner: "Candidate A". So the canvas is one AppKit view that draws with Core Graphics and Core Text, inside a scroll view and hosted in SwiftUI; the selection and other feedback are layers on top of it, a name is edited in place with a native text field, and VoiceOver gets one element per object. A layer per object and SwiftUI's `Canvas` were measured and dropped; the numbers and the reasons are in [canvas-technology.md](canvas-technology.md). One point stays open with it and goes to RND-01 and CNV-01: zooming a view of 2,000 boxes at 25% is not under 16 ms per frame on its slowest frames. Replaces P6. |
| D-16 | 2026-12-22 | Asked which keys work on the diagram canvas, the owner chose the Mac keys over the Java app's: Tab steps through the objects, the arrow keys move the selected ones, and Control-Tab leaves the canvas, as in Keynote and Pages. The Java app's way of moving the selection with the arrow keys is not carried over. The table of keys is in CNV-23. |

### Proposed defaults

These become decisions once the owner confirms them.

| # | Default |
|---|---|
| P1 | macOS first (D-1). Model, ModelIO and Rendering avoid AppKit so an iPad app stays possible. |
| P2 | The native app sits beside the Java source in the fork (D-3), in a new top-level folder `native/`; the fork is `origin` and `archimatetool/archi` is a read-only `upstream`. |
| P3 | Saving an unchanged model gives the same bytes as the Java app. The model version stays 5.0.0. |
| P4 | Decided: D-9. Small antialiasing differences between the two drawing systems are accepted. |
| P5 | Decided: D-7. |
| P6 | Decided: D-15. |
| P7 | No plug-in system and no Java plug-ins in the first release. |
| P8 | English first; String Catalogs from the first spec. |
| P9 | The reference is the released Java app 5.12.1, run through its command line. |
| P10 | Unknown attributes and elements survive a save; a file with a later model version asks before saving. |
| P11 | Decided otherwise: D-13. |
| P12 | If the app is offered upstream, it goes as a clean branch cut from `upstream/master` that holds only `native/`, following upstream's rules: an issue first, a draft pull request to `master`, one squashed commit rebased on the latest `master`, and a statement of where an AI was used. |

## 9. Open questions

Questions 1, 2, 3, 4, 5 and 8 were answered on 2026-12-21 (D-3, D-4, D-7, D-5, D-9, D-6). The ones still open are carried, reworded where needed, in [DESIGN.md §9](../DESIGN.md).

1. ~~Where does the native app live?~~ Decided: D-3. *Original context:* this clone's `origin` is upstream `archimatetool/archi`, where we cannot and must not push; `/sync` stops for that reason until we have our own remote. Option A: our own GitHub repository (a fork) as `origin`, upstream as `upstream`, Swift code in a new top-level folder, integration on `dev`. Every session then has the Java source at hand and specs can link to it. Option B: a separate new repository for the Swift app, with the Java clone only as reference; cleaner history, but every session needs a second folder. *Recommend:* A. *Question:* A or B, under which GitHub owner and name, and is the release flow `dev` → `testflight` → `main` as in Swift Business Studio?
2. **What is the product, and what is it called?** *Context:* "Archi" is a registered trademark of its author, and ArchiMate is a trademark of The Open Group, which may require a licence from commercial tools (to be checked, not legal advice). The code is MIT-licensed, so building on it is allowed with the copyright notice kept. The answer sets the app name, bundle id, icon, whether the Mac App Store and its sandbox apply, and whether to talk to the Archi maintainer first. *Recommend:* an app with its own name that says it is compatible with Archi files. *Question:* is this a contribution to the Archi project, an independent open-source app, or a product you sell, and what working name should the docs and code use?
3. **One window per model, or one window for all models?** *Context:* the Java app shows every open model in one tree and lets you drag and paste between them. A Mac document app gives each model its own window with its own undo, autosave, versions and window tabs; copying between models then goes through copy and paste. *Recommend:* one window per model. *Question:* agreed?
4. **What is the first release?** *Context:* §6 proposes M0 to M4 (62 specs) as the first release, with the viewer (end of M2) as the first build for daily use. A smaller first release would be the viewer alone. *Recommend:* viewer as a checkpoint, first release at M4. *Question:* agreed, or release the viewer on its own?
5. **How exact must the match with the Java app be?** *Context:* P3 and P4. Byte-identical files keep diffs clean for people who keep models in git. Pixel-identical pictures are not reachable across two drawing systems; the same geometry and wrap points are. *Recommend:* P3 and P4 as written. *Question:* agreed?
6. **What happens to content the native app does not know?** *Context:* the Java app drops unknown attributes on load. If a later Java version adds one, saving from the native app would delete it. *Recommend:* P10. *Question:* agreed?
7. **Scripting and collaboration.** *Context:* jArchi scripts and coArchi repositories are why many teams use Archi, and neither works in a Swift app. Both are large. *Recommend:* Later, after the Next stage. *Question:* is either needed earlier?
8. **May I install the reference tools?** *Context:* reference output needs the released Archi 5.12.1 Mac app. Building upstream from source needs Java 25 and Maven 3.9; this Mac has Java 17 and 27 from Homebrew and no Maven. *Recommend:* install the released app now, the Java toolchain only when a spec needs it. *Question:* may I download and install them?
9. **Share canvas code with Swift Business Studio's Diagrams app?** *Context:* Diagrams plans a shared canvas layer (DGM-02), connector routing (DGM-03) and export renderers (DGM-06), none built yet. Archi's canvas must copy Draw2D's behaviour exactly, which a general diagram editor does not want. *Recommend:* separate code; revisit after FND-04. *Question:* agreed?
10. **Template and tooling.** *Context:* §7 replaces two of the ten spec sections, proposes English first, and says nothing about ClickUp or the minimum macOS version. *Recommend:* the template as in §7, English first, the current macOS release only, a ClickUp list if you want status there. *Question:* agreed, and which languages and macOS version?

## 10. Reports

| Report | Covers | Reliability |
|---|---|---|
| [model-and-file-format.md](model-and-file-format.md) | The metamodel, reference data, the file on disk, old models | Verified against the ecore file, the code and the fixtures |
| [diagram-engine.md](diagram-engine.md) | The editor, figures, connections, routing, interaction, commands | Verified by reading; GEF and Draw2D internals are inferred because their source is not in the repo |
| [app-shell-and-ui.md](app-shell-and-ui.md) | Windows, tree, properties, preferences, menus, label expressions, plug-in management | Verified; preference and dialog contents from class lists and message files |
| [plug-ins-and-cli.md](plug-ins-and-cli.md) | Every feature plug-in, the command line, the HTML report, help | Verified; a few points marked inferred |
| [tests-and-fixtures.md](tests-and-fixtures.md) | The Java tests, fixtures, gaps, the Java app as oracle | Counts exact; the portable/not-portable split is a judgement; nothing was run |
| [text-layout.md](text-layout.md) | What D-12 means for fonts and text, and what it changes in the plan (FND-03, 2026-12-22) | Font strings checked against the corpus and the SWT library inside the released Java app; no text was measured or compared |
| [canvas-technology.md](canvas-technology.md) | Three ways to build the diagram view, measured on 2,000 boxes and 3,000 lines, with a recommendation (FND-04, 2026-12-22) | Built and measured on this Mac while other work kept it busy; a pinch on a trackpad and VoiceOver itself were not tried |

Nothing was built or run for this research. Before RND-02, RND-10 and RND-11 are written, read the GEF 3.29 fork's source for text wrapping and routing.

## 11. Risks

- **Text wraps differently.** Every label is affected. FND-03 exists to find out early.
- **Routes differ.** Manhattan and fan routes are not stored, so any difference moves lines on existing views.
- **The interaction design grows.** GEF's policies hold many small rules; each canvas spec must list the rules it covers.
- **Upstream changes the model.** A new model version would need the writer tables regenerated and new reference output.
- **Two apps, one file.** The Java app does not notice a file changing on disk.
- **Name and licences.** Open question 2.
