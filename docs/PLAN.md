# Archimate (working name) — implementation plan

76 specs: 76 First release, 0 Next, 0 Later. 3 built, 73 specified, 0 still to write. Design: [DESIGN.md](DESIGN.md).

Everything in this table is built before any public release (D-5), so every spec has stage First. The milestones M0 to M5 are internal checkpoints; each ends with a test session that runs every test and compares with the Java app's reference output. There are no dates. One spec is at most about 3 to 4 days of work.

Spec files go in `docs/specs/<prefix in lower case>/<ID>-<short-name>.md` and follow the ten sections in [research §7](research/README.md).

## Specs in build order

| # | Spec | Title | Stage | Status | Depends on | Introduces | Milestone |
|---|---|---|---|---|---|---|---|
| 1 | FND-01 | Repository, workspace and rules | First | Built | – | A guard against pushing our working files; `CLAUDE.md`; folder `native/` with the Xcode workspace, the packages (Model, ModelIO, Rendering, Canvas, Features), the Mac app target and the command-line target; String Catalog; test targets | M0 |
| 2 | FND-02 | Reference output from the Java app | First | Built | FND-01 | Model corpus (the repo's fixtures, old-format models, one large generated model); script that runs the Java app's command line; reference output: canonical saves, CSV, exchange XML, view pictures, element bounds | M0 |
| 3 | FND-03 | Font strings and text layout | First | Built | FND-02 | The font-string value: an SWT font string, read and written back unchanged; the report on text layout after D-12 | M0 |
| 4 | FND-04 | Spike: canvas technology and speed | First | Specified | FND-01 | Decision on the canvas technology; drawing benchmark with 2,000 objects | M0 |
| 5 | MDL-01 | Model core | First | Specified | FND-01 | Model, Folder and folder types, Element with its 61 types (layer and aspect), ids, defaults, containment | M1 |
| 6 | MDL-02 | Relationships, views and diagram objects | First | Specified | MDL-01 | Relationship with its 11 types; View (ArchiMate); diagram object, group, note, image, view reference; connection, bendpoint, bounds; reference bookkeeping | M1 |
| 7 | MDL-03 | Change events, copy and lookups | First | Specified | MDL-02 | Change events; copy with new ids; id index; model and diagram utilities | M1 |
| 8 | MDL-04 | The validity matrix and viewpoints | First | Specified | MDL-02 | Relationship matrix (bundled `relationships.xml`); 25 viewpoints (bundled `viewpoints.xml`) | M1 |
| 9 | MDL-05 | Properties, features and specializations | First | Specified | MDL-03 | Property; Feature and the 12 feature keys; Profile; Metadata | M1 |
| 10 | MDL-06 | Sketch and canvas model classes | First | Specified | MDL-03 | Sketch view, sticky, actor; canvas view, block, sticky, image, connection | M1 |
| 11 | FMT-01 | Read `.archimate` | First | Specified | MDL-05, MDL-06 | XML reader; load errors | M1 |
| 12 | FMT-02 | Write `.archimate`, byte-exact | First | Specified | FMT-01, FND-02 | Writer; tables generated from `archimate.ecore` and `canvas.ecore`; the first parity tests (L2) | M1 |
| 13 | FMT-03 | Archive files and images | First | Specified | FMT-02 | Zip library; image store; the folder layout for images | M1 |
| 14 | FMT-04 | Old models, later versions and unknown content | First | Specified | FMT-02 | Rename table for old types; the five repairs; version check; unknown content kept through a save | M1 |
| 15 | MDL-07 | The integrity check | First | Specified | MDL-04, MDL-05 | Model check that gates a save | M1 |
| 16 | CLI-01 | Command line: load, save, new | First | Specified | FMT-03, FMT-04, MDL-07 | Command-line tool; `--loadModel`, `--saveModel`, `--createEmptyModel` | M1 |
| 17 | RND-01 | Drawing interface, colours and fonts | First | Specified | MDL-02, FND-04 | Drawing interface; Core Graphics back end; colour values; the font to draw with: the system font by default, a file's own font as stored (D-12) | M2 |
| 18 | RND-02 | Text layout | First | Specified | RND-01, FND-03 | Text laid out by the system, with its own line breaks (D-12); alignment and text position | M2 |
| 19 | RND-03 | Figure base, shared shapes and defaults | First | Specified | RND-02, MDL-05 | Figure protocol; the seven shared shapes; gradient, line styles, custom image placement; defaults per type (size, colours, alignment) | M2 |
| 20 | RND-04 | Element figures: business | First | Specified | RND-03 | Figures, icons and variants of the 13 business types | M2 |
| 21 | RND-05 | Element figures: application and strategy | First | Specified | RND-03, RND-04 | Figures, icons and variants of 13 types | M2 |
| 22 | RND-06 | Element figures: technology and physical | First | Specified | RND-03, RND-04 | Figures, icons and variants of 17 types | M2 |
| 23 | RND-07 | Element figures: motivation, implementation, other | First | Specified | RND-03, RND-04 | Figures, icons and variants of 18 types, including location, grouping and junction | M2 |
| 24 | RND-08 | Group, note, view reference, image, sketch and canvas figures | First | Specified | RND-03, MDL-06 | The non-ArchiMate figures | M2 |
| 25 | RND-09 | Connection lines and ends | First | Specified | RND-01 | Line style and ends per relationship; rounded bends; line jumps | M2 |
| 26 | RND-10 | Anchors, bendpoints and the fan router | First | Specified | RND-03, RND-09 | Anchors; relative bendpoints; fan router; self-connections; connection to connection | M2 |
| 27 | RND-11 | The Manhattan router | First | Specified | RND-10 | Manhattan router | M2 |
| 28 | RND-12 | Label expressions | First | Specified | MDL-05 | Expression language | M2 |
| 29 | RND-13 | Connection labels | First | Specified | RND-02, RND-10, RND-12 | Label positions and backgrounds | M2 |
| 30 | RND-14 | The legend | First | Specified | RND-04, RND-05, RND-06, RND-07, RND-12 | Legend figure and its options | M2 |
| 31 | RND-15 | Viewpoints and hidden nested connections | First | Specified | RND-08, RND-10, MDL-04 | Ghost and hide modes; filter for connections implied by nesting | M2 |
| 32 | EXP-01 | Export to PNG, PDF and SVG | First | Specified | RND-11, RND-13, RND-14, RND-15, CLI-01 | Whole-view rendering; SVG back end; export option on the command line; picture and bounds parity tests for whole views | M2 |
| 33 | APP-01 | The document window | First | Specified | EXP-01, FMT-03, FMT-04 | Document type; window with tree, views and room for the inspector; zoom and scroll; read-only | M2 |
| 34 | APP-02 | The inspector, read-only | First | Specified | APP-01 | Inspector; Markdown documentation | M2 |
| 35 | APP-03 | File type next to the Java app; Quick Look | First | Specified | APP-01 | File type declaration; Quick Look preview and thumbnails | M2 |
| 36 | EDT-01 | Commands, undo and saving | First | Specified | APP-01, MDL-07 | Commands on the document's undo, with rename in the tree as the first one; save; autosave; changes on disk | M3 |
| 37 | TRE-01 | Tree editing | First | Specified | EDT-01 | New, delete with its cascade, duplicate, move, drag and drop | M3 |
| 38 | TRE-02 | Tree search, filters and decorations | First | Specified | APP-01 | Search and filters; hidden folders; decorations | M3 |
| 39 | INS-01 | Inspector: name, documentation, type fields | First | Specified | EDT-01, APP-02 | Editable main sections | M3 |
| 40 | INS-02 | Properties and the Properties Manager | First | Specified | INS-01 | Properties table; Properties Manager | M3 |
| 41 | INS-03 | Specializations and images | First | Specified | INS-01 | Specialization section and manager; Image Manager | M3 |
| 42 | INS-04 | Analysis | First | Specified | APP-02 | Used in views; model relations | M3 |
| 43 | EDT-02 | Find and replace | First | Specified | EDT-01 | Find and replace | M3 |
| 44 | APP-04 | New model, recent files, settings | First | Specified | EDT-01 | New model; recent files; Settings window with the first pages | M3 |
| 45 | VAL-01 | The validator | First | Specified | APP-01, APP-04, MDL-07 | Validation checks; Validator panel | M3 |
| 46 | CNV-01 | Canvas: selection, marquee, handles, keyboard | First | Specified | EDT-01, RND-15, FND-04 | Canvas view; hit-testing; selection; context menu | M4 |
| 47 | CNV-02 | Move and resize; grid and snapping | First | Specified | CNV-01 | Move, resize; grid; snap to grid and to geometry | M4 |
| 48 | CNV-03 | Palette, create, edit a name in place | First | Specified | CNV-02 | Palette; creation tool; in-place text editor | M4 |
| 49 | CNV-04 | Nesting and its relationships | First | Specified | CNV-03 | Nesting rules; relationships created by nesting | M4 |
| 50 | CNV-05 | Connections under the ArchiMate rules | First | Specified | CNV-03 | Connection tool; reconnect; connection to connection | M4 |
| 51 | CNV-06 | Bendpoints and the router choice | First | Specified | CNV-05 | Bendpoint editing; router per view | M4 |
| 52 | CNV-07 | Drag from the tree onto a view | First | Specified | CNV-04, CNV-05, TRE-01 | Drop from the tree, with relationships | M4 |
| 53 | CNV-08 | Copy, cut, paste and Paste Special | First | Specified | CNV-05 | Copy snapshot; pasteboard; paste between models | M4 |
| 54 | CNV-09 | Delete from the view and from the model | First | Specified | CNV-05, TRE-01 | The delete variants | M4 |
| 55 | CNV-10 | Align, match size, default size, order | First | Specified | CNV-02 | Position and order actions | M4 |
| 56 | CNV-11 | Appearance | First | Specified | CNV-01, INS-01 | Fill, line, font, alignment, opacity, gradient, icon colour | M4 |
| 57 | CNV-12 | Figure variant, custom image, label expression | First | Specified | CNV-11, INS-03 | Figure chooser; image on an object; label expression editor | M4 |
| 58 | CNV-13 | Notes, groups, images, view references, legends | First | Specified | CNV-03, CNV-07, RND-14 | Creating and editing the non-ArchiMate objects | M4 |
| 59 | CNV-14 | Viewpoint, lock, link with the tree | First | Specified | CNV-01, TRE-02 | Viewpoint on a view; lock; selection link | M4 |
| 60 | CNV-15 | Magic connector, new-element shortcut, format painter | First | Specified | CNV-05, CNV-11 | The three fast tools | M4 |
| 61 | CNV-16 | New view, Generate View, duplicate, overview, full screen | First | Specified | CNV-07 | View creation; overview | M4 |
| 62 | CNV-17 | Print | First | Specified | CNV-01 | Printing a view | M4 |
| 63 | CNV-18 | The canvas for VoiceOver and the keyboard | First | Specified | CNV-06, CNV-13 | Accessibility elements and keyboard editing on the canvas | M4 |
| 64 | XCH-01 | Merge another model | First | Specified | EDT-01 | Model merge with its update rules | M5 |
| 65 | XCH-02 | CSV export | First | Specified | CLI-01 | CSV writer and its options | M5 |
| 66 | XCH-03 | CSV import | First | Specified | XCH-01, XCH-02 | CSV reader and its matching rules | M5 |
| 67 | XCH-04 | Open Exchange Format export | First | Specified | RND-03, APP-04 | Exchange writer | M5 |
| 68 | XCH-05 | Open Exchange Format import and schema check | First | Specified | XCH-04 | Exchange reader; validation against the schemas | M5 |
| 69 | TPL-01 | Templates | First | Specified | APP-04, EXP-01 | `.architemplate`; template chooser; save as template; `--createEmptyModel` from a template | M5 |
| 70 | RPT-01 | HTML report and preview | First | Specified | EXP-01, APP-01 | Report generator; the bundled web files; preview window | M5 |
| 71 | SKT-01 | Editing sketch views | First | Specified | CNV-13 | Sketch palette and objects | M5 |
| 72 | CAN-01 | Editing canvas views | First | Specified | CNV-13, TPL-01 | Canvas palette and objects; `.archicanvas` | M5 |
| 73 | NAV-01 | Relationships matrix and Navigator | First | Specified | INS-04 | Matrix window; Navigator | M5 |
| 74 | VIS-01 | Visualiser | First | Specified | RND-09, INS-04 | Graph view with its own layout | M5 |
| 75 | HLP-01 | Help and hints | First | Specified | APP-01 | Help window; Hints panel; the bundled help pages | M5 |
| 76 | CLI-02 | The remaining command-line options | First | Specified | XCH-01, XCH-03, XCH-05, RPT-01, VAL-01 | Import, export and report options with the Java names; `--validate`, which the Java app lacks | M5 |

## Milestones

| Milestone | Specs | Done when |
|---|---|---|
| M0 Foundation | 4 | The workspace builds an empty Mac app, reference output exists for the corpus, and the questions on text layout and canvas technology have an answer |
| M1 Model and files | 12 | Every file in the corpus loads and saves byte for byte like the Java app, from the command line |
| M2 Viewer | 19 | The app opens any model and every view has the Java app's layout |
| M3 Editing the model | 10 | A model can be built and changed without a diagram, saved, and opened in the Java app |
| M4 Editing diagrams | 18 | The click-through "model a small landscape from scratch" passes |
| M5 Interchange and reports | 13 | Every import, export and report matches the Java app's output for the corpus |

## Needs from outside

- **M0:** the released Java app 5.12.1 on this Mac (D-6). No Java toolchain.
- **M2:** the source of Draw2D's anchors, routers and label locators, for RND-10, RND-11 and RND-13. It is not in this repo, and the Draw2D jar in the installed Java app holds compiled classes only. Its manifest names commit `7568567bac64` of the public `eclipse-gef/gef-classic` repository, and the specs were written from that source. Not established: whether the fork Archi builds against differs from it. Draw2D's text wrapping is not ported (D-12).
- **M4:** the same source, for snapping, the smallest size of a resize and the bendpoint distances (CNV-02, CNV-06).
- **M5:** the Open Group schemas and the HTML report's web files, both already in this repo.
- **Every milestone:** the Java app again, for the reference output of the corpus models that specs add (listed below).

## Notes on order

- Files come before pictures and pictures before editing, so each layer is checked against the Java app before the next builds on it.
- FND-03 and FND-04 come first because their answers shape RND-02 and CNV-01. Since D-12 the system lays out text, which makes RND-02 small; CNV-01 is still the spec most likely to be wrong.
- FND-04 leaves one point for RND-01 and CNV-01 (D-15): zooming a view of 2,000 boxes at 25% draws some 900 labelled boxes again for every frame, and the slowest of those frames take longer than 16 ms. The benchmark records it as a known issue until one of the two specs solves it.
- RND-04 builds the figures that several layers share, so RND-05 to RND-07 come after it. Those three, RND-08, RND-09 and RND-12 do not depend on each other and can be built in parallel sessions. So can most of M3 after EDT-01 and most of M5.
- MDL-06 is in M1 although sketch and canvas views are edited only in M5: without those classes a file that holds one cannot be saved.
- CLI-02 comes last because it only exposes what the other M5 specs build.

## Open after writing the specs

The 72 specs of M1 to M5 were written in one go on 2026-12-22, before M0 was finished and before FND-04 was decided. FND-04 has since been decided as those specs assumed: the canvas is one AppKit view that draws with Core Graphics and Core Text (D-15), so where a spec says "Assumed: P6", read D-15. Where the documents made no choice, a spec takes the simplest reading and marks it "Assumed:"; the owner confirms or changes those when the spec is built. What follows is about the plan itself. None of it is decided.

**To decide before the spec is built**

- **Licence of ported Draw2D code** (RND-10, RND-11, RND-13). The routers, anchors and label locators are ports of code under the Eclipse Public License 2.0. This repository is MIT and the fork is public.
- **How a model lives in memory** (MDL-01). Assumed: model classes are `@Observable`, not `Sendable` and not tied to an actor; the app keeps a model on the main actor. Every later spec builds on this.
- **Unknown content against byte-exact saves** (FMT-04, P3 against P10). Assumed: unknown attributes and elements are kept only in files that state model version 5.0.0 or later; in older files they are dropped, as the Java app does.

**Specs that look bigger than 3 to 4 days**

| Spec | Proposed split |
|---|---|
| MDL-02 | Relationships, their bookkeeping and views · diagram objects, connections, bendpoints and bounds |
| FMT-04 | Old names and the five repairs · later versions and unknown content |
| RND-03 | Figure base, defaults, two shapes, the `figures` model and the picture comparison · the other five shapes, gradient and user images |
| RND-07 | No split: move the five implementation and migration types to RND-05, which is small |
| EXP-01 | Whole-view rendering, PNG and the parity tests · SVG, PDF and the command-line options |
| TRE-01 | New and delete with its cascade · duplicate, move, drag and drop, cut and paste |
| INS-03 | Specializations · the Image Manager, which CNV-12 uses again |
| CNV-01 | Canvas view, hit-testing, click selection and handles · marquee, keyboard and context menu |
| CNV-03 | Palette and creation · the in-place text editor |
| CNV-05 | Rules, tool, loops and connection to connection · reconnect |
| CNV-15 | Magic connector · new-element list and format painter |
| CNV-18 | Accessibility elements, VoiceOver and focus · editing without a pointer |
| RPT-01 | Generator · export flow and preview window |
| XCH-05 | Schema check · importer |
| CAN-01 | Editing · `.archicanvas` and its template commands |
| NAV-01 | Relationships matrix · Navigator |

At the limit: MDL-03, RND-10, EDT-01, APP-02, CNV-08, CNV-16, VIS-01.

**In the Java app and in no spec**

- Set Concept Type: change the type of an element or relationship, turning relationships that become invalid into associations. Large enough for a spec of its own after TRE-01.
- Connections: a label's visibility and position, the line style and arrowheads of a plain connection, a junction's hidden arrowheads (fit CNV-11); Invert Connection Direction (fits CNV-06).
- Export As Image and Copy As Image in the app. EXP-01 covers the command line only.
- Find and replace inside a view. EDT-02 covers the tree.
- The tree: Go Into, Back and Home; alphanumeric sorting; folder colours chosen by the user.
- Reopening the views and expanded folders of the last session (fits APP-04).
- The background of a sketch view, which the Java app draws on screen only.
- Tooltips on diagram objects.
- A new view before M4: New View and Duplicate are in CNV-16, so a model edited in M3 cannot get a view.

**Other points**

- **Lock** exists only on the objects of a canvas view. CNV-14 builds it and CAN-01 uses it; it could move to CAN-01.
- **MDL-07** uses neither the matrix nor the viewpoints, and the Java command line saves without the check, so its dependency on MDL-04 and CLI-01's on MDL-07 could go. Its corpus test needs FMT-04.
- **Tabs for views.** The Java app opens views as tabs; APP-01 shows the one view selected in the sidebar.
- **New corpus models,** each with a run of the Java app: `format-coverage` (FMT-02), `old-names` and `old-opacity` (FMT-04), `figures` (RND-03), `objects` (RND-08), `connections` (RND-09), `routes` (RND-10), `manhattan` (RND-11), `connection-labels` (RND-13), `legend` (RND-14), `viewpoints-and-nesting` (RND-15), `markdown` (APP-02), `specializations` (INS-03), `new-model` (APP-04), and one each for XCH-04, CNV-11, CNV-12, CNV-13 and CNV-16. XCH-01, XCH-03 and XCH-05 add an import step to `scripts/reference.sh`.
- **Third-party packages the specs name:** swift-argument-parser (FND-01), ZIPFoundation, MIT (FMT-03), swift-markdown, Apache 2.0 (RND-12, APP-02). XCH-05 uses the system's libxml2.

## Later (not specs yet)

Scripting that runs jArchi scripts; collaboration on coArchi repositories; iPad and iPhone; a native PDF report; Shortcuts and App Intents; Spotlight. See DESIGN.md open point 4.
