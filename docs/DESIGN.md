# Archimate (working name) — design

A native Mac app for ArchiMate models · Open source, in the fork `VanAkenBen/archi` · No public release before the plan is built · Prefixes: FND, MDL, FMT, CLI, RND, EXP, APP, EDT, TRE, INS, VAL, CNV, XCH, TPL, RPT, SKT, CAN, NAV, VIS, HLP · Requires: macOS (version: open point 7)
Sources: [research](research/README.md) · [plan](PLAN.md) · decisions D-1 to D-11

## 1. Purpose

Archi's Mac app is a Java app in a Mac wrapper, and it does not look or behave like a Mac app. This is a second Mac app next to it (D-1), built because of that look and feel (D-2): a modeller opens the same `.archimate` files, sees the same views and does the same work, in an app that is native from the window down to the last control. People who model on a Mac use it daily; colleagues on Windows and Linux keep the Java app and exchange files with them without noticing a difference.

## 2. What it does

### The release (M0 to M5)

Everything below is built before any public release (D-5). The milestones are internal checkpoints.

- Opens and saves any `.archimate` file, plain or archive, old or new, with output identical to the Java app's (FMT-01 to FMT-04).
- A command-line tool for load, save, export, import, report and validation, with the Java app's option names (CLI-01, CLI-02).
- Draws every ArchiMate, sketch and canvas view with the same layout as the Java app (RND-01 to RND-15) and exports to PNG, PDF and SVG (EXP-01).
- A document window with the model tree, the views and an inspector; Quick Look and thumbnails in Finder (APP-01 to APP-04).
- Edits the model: the tree, properties, documentation, specializations, images, find and replace, with undo for everything (EDT-01, EDT-02, TRE-01, TRE-02, INS-01 to INS-04).
- Edits diagrams: select, move, resize, nest, connect under the ArchiMate rules, bendpoints, drag from the tree, copy and paste, appearance, notes, groups, images, view references, legends, viewpoints, the magic connector, the format painter, printing (CNV-01 to CNV-18).
- The validator (VAL-01).
- Interchange: merging another model, CSV, the Open Exchange Format (XCH-01 to XCH-05).
- Templates and the HTML report (TPL-01, RPT-01).
- Editing sketch and canvas views (SKT-01, CAN-01).
- The relationships matrix, the Navigator and the Visualiser (NAV-01, VIS-01).
- Help and hints from Archi's existing pages (HLP-01).

### Later

Not specs yet, and not part of the release unless the owner says so (open point 4):

- Scripting that runs jArchi scripts.
- Collaboration on coArchi repositories.
- iPad and iPhone (D-1: optional).
- A native PDF report; Shortcuts and App Intents; Spotlight.

## 3. What it won't do

| What | Why | Instead |
|---|---|---|
| Load Java plug-ins (`.archiplugin`) | They are bundles for a Java runtime | Features built in; scripting later |
| Jasper reports (PDF, RTF, PPTX, ODT, DOCX) | A Java report engine | The HTML report; a native PDF report later |
| Look or behave like the Java app around a diagram | D-2 | Standard Mac windows, controls, menus and settings |
| Eclipse workbench features: detachable views, perspectives, a key-binding editor, CSS themes, proxy settings, "reset to defaults" | The system provides the Mac equivalents | System appearance, system keyboard shortcuts, standard windows |
| Store anything in the model file that the Java app does not know | The Java app would drop it or refuse the file | App state stays outside the file |
| Windows and Linux | The Java app serves them | The same file format |
| The shortest-path router, rulers and guides | Dead code in the Java app | – |
| Eclipse cheat sheets | Eclipse only | The help pages |

## 4. Boundaries

| With | What they share | Owner | Hand-over |
|---|---|---|---|
| The Java Mac app on the same Mac | `.archimate` files | Each app owns its own settings | Both stay installed. This app has its own name, bundle identifier (`io.github.vanakenben.archimate`, D-10; the Java app's is `com.archimatetool.editor`) and settings folder, and never touches `~/Library/Application Support/Archi`. It notices a file changing on disk; the Java app does not, so one file should not be edited in both at once. |
| The Java source in this repo | The behaviour to match | Upstream | Read-only for us. Every spec names the Java classes it ports and the upstream commit it was checked against. |
| Upstream `archimatetool/archi` | The file format, the model version, perhaps one day this app (D-3) | Upstream's maintainer | We write `version="5.0.0"` and nothing the Java app cannot read. We push nothing there. Offering the app is the owner's call, and upstream's rules (their wiki, read 2026-12-21) then apply: present a new feature in an issue first, written without an AI; open a draft pull request to `master`; one squashed commit, rebased on the latest `master`; tests that prove it works; and say in the description where an AI was used. |
| The fork `VanAkenBen/archi` | All our work | The owner | `master` mirrors upstream. Our work is on `dev`, which exists only on this Mac (P11). The fork receives nothing until the owner publishes, and then only a clean branch with `native/` (P12). |
| jArchi and coArchi | Scripts and collaboration repositories | Their own projects | Out of the release (open point 4). |
| Swift Business Studio | The way of working | The owner | Same spec pipeline, `/sync` and `/clean`. No shared code (open point 5). |

## 5. Building blocks

One Xcode workspace in `native/`. Everything that is not a screen lives in packages, so the command-line tool and the tests run the same code as the app. Names are working names.

- **Model:** the types, containment, ids, change events, copy, the validity matrix, viewpoints, the integrity check, and the commands with undo. Replaces `com.archimatetool.model`, EMF and the model logic in the editor bundle. Foundation only.
- **ModelIO:** the `.archimate` reader and byte-exact writer, archives and images, repair of old models, templates. Replaces EMF's XML, `ArchiveManager`, the compatibility handlers and JDOM.
- **Rendering:** one drawing interface with Core Graphics and SVG back ends; text layout; figures; connections, anchors and routers; label expressions; the defaults per type; export. Replaces Draw2D, `diagram/figures`, `ui/factory`, `ui/textrender` and `export.svg`.
- **Canvas:** the interactive diagram view: hit-testing, tools, handles, snapping, drag and drop, in-place text editing, accessibility. An AppKit view inside SwiftUI. Replaces GEF and `diagram/editparts`, `policies`, `tools`, `actions`.
- **Features:** CSV, the exchange format, merge, the validator, the HTML report.
- **Command line:** uses everything above except Canvas.
- **App:** the document, windows, tree, inspector, palette, settings, menus and help, in SwiftUI.

What the design rests on:

- Model objects are classes with identity, observable for SwiftUI, and they publish typed change events for the canvas.
- The writer's tables are generated from `archimate.ecore` and `canvas.ecore`, so they cannot drift from the Java output.
- The screen, PNG, PDF and SVG are drawn by the same code.
- Model, ModelIO and Rendering do not use AppKit, so an iPad app stays possible (D-1).

## 6. Look and feel

This is why the app exists (D-2). Each rule applies to every spec with a screen; those specs load `apple-hig` and `swiftui-pro` first.

- **A Mac document app, one window per model (D-7).** The window is a sidebar (the model tree), the content (a view) and an inspector (what the Java app calls Properties), under a standard toolbar.
- **Standard controls only.** Outline and table views, forms in the inspector, the standard Settings window, the system colour and font panels, standard sheets and alerts. No custom-drawn buttons, tabs or fields.
- **What the system gives, the app takes:** light and dark appearance and the accent colour, full screen, window tabs, Quick Look, drag and drop with Finder, trackpad gestures (pinch to zoom, smart zoom), the standard Edit and Window menus with their usual shortcuts.
- **Icons.** System symbols for the app's own actions. ArchiMate icons in the tree and palette are drawn as vectors by the code that draws them on a view, not from the Java app's bitmap icons.
- **Accessible everywhere:** VoiceOver, full keyboard access and increased contrast on every screen, including the canvas (CNV-18).
- **Words.** Mac terms where the Java app uses Eclipse terms (Settings, not Preferences; Inspector, not Properties view). ArchiMate terms stay exactly as the standard has them.
- **Inside a view** everything follows the Java app (D-9): layout, shapes, colours, line ends and the default font. A diagram looks the same in both apps and does not shift when a file moves between them. Selection handles, guides and other editing feedback are not part of the diagram and are native.

## 7. Rules that shape it

- D-1: macOS first; nothing in the core blocks iPad and iPhone.
- D-2: native look and feel outweighs resemblance to the Java app everywhere except inside a view.
- D-3: all work in the fork; `/sync` never pushes upstream.
- D-4: open source under the repo's licence; third-party Swift packages are kept few and permissively licensed.
- D-5: one release at the end; every milestone ends with a full test run against the Java app's reference output.
- D-6: the Java app is the oracle for files and for the layout of views, never for the app's own design.
- D-7: one window per model, so undo, autosave and window tabs are the document's own.
- D-8: work is local and pushed only to the fork.
- D-9: a view looks the same in both apps, so drawing is checked against the Java app's pictures, not designed anew.
- D-10: bundle identifier `io.github.vanakenben.archimate`, one build setting; signed to run locally for now.
- D-11: App Sandbox from the first build, so file access always goes through what the user opened or chose.
- P3, P10 ([research §8](research/README.md)): byte-identical files, unknown content kept.

## 8. Languages and platforms

English first, with String Catalogs from the first spec (P8). Archi's own translations are separate language packs outside this repo. The minimum macOS version is open point 7. Paper sizes follow the locale. iOS and iPadOS are optional (D-1) and not planned in detail.

## 9. Open points

1. ~~How many models does a window hold?~~ Decided (owner, 2026-12-21, D-7): one window per model. Each model is a Mac document with its own window, tree, views and undo; windows can be merged into tabs; copying between models is copy and paste or a drag between two windows.
2. ~~Should a view look the same in both apps?~~ Decided (owner, 2026-12-21, D-9): yes, alike in colour, shape and the rest.
3. **Content the app does not know.** The Java app drops unknown attributes when it loads a file. If a later Java version adds one, saving from this app would delete it. *Recommend:* keep unknown attributes and elements through a save, and ask before saving a file with a later model version (P10).
4. **What does "everything" cover (D-5)?** This design reads it as everything the Java app in this repository does, minus §3. jArchi scripting and coArchi collaboration are separate projects, both large. *Recommend:* Later, after the release.
5. **Share canvas code with Swift Business Studio's Diagrams app?** Diagrams plans its own canvas layer, connector routing and export. This canvas must copy Draw2D's behaviour exactly, which a general diagram editor does not want. *Recommend:* separate code; look again after FND-04.
6. **The name.** "Archimate" is the working name (D-4). ArchiMate is The Open Group's trademark and Archi is the Archi project's; a public name needs settling with both in mind, and with the maintainer if the app is offered upstream (D-3). *Recommend:* keep the working name in code and docs, decide before any public release.
7. **Spec template and tooling.** [Research §7](research/README.md) replaces two of Swift Business Studio's ten spec sections (API becomes Java reference, Permissions becomes File compatibility) and uses four test layers. Not yet said: the minimum macOS version, and whether specs get ClickUp tasks. *Recommend:* the template as proposed, the current macOS release only, ClickUp only if the owner wants status there.
8. **What goes to GitHub, and upstream.** `native/` holds the app. `docs/`, `scripts/`, `.claude/` and `CLAUDE.md` describe how we work and stay on this Mac. *Recommend:* P11 and P12: nothing is pushed while the app is built; a contribution is a clean branch with only `native/`. FND-01 adds a guard that refuses to push the working files.
9. **Branches.** With no release before the end (D-5), `testflight` and `main` have no use yet. *Recommend:* a local `dev` only; `master` keeps mirroring upstream.
