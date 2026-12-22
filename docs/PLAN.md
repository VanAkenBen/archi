# Archimate (working name) — implementation plan

94 specs: 94 First release, 0 Next, 0 Later. 3 built, 91 specified, 0 still to write. Design: [DESIGN.md](DESIGN.md).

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
| 6 | MDL-02 | Relationships and views | First | Specified | MDL-01 | Relationship with its 11 types; the lists of a concept's relationships; View (ArchiMate) | M1 |
| 7 | MDL-08 | Diagram objects and connections | First | Specified | MDL-02 | Diagram object, group, note, image, view reference; connection, bendpoint, bounds; the bookkeeping of connections and of the diagram components that show a concept | M1 |
| 8 | MDL-03 | Change events, copy and lookups | First | Specified | MDL-08 | Change events; copy with new ids; id index; model and diagram utilities | M1 |
| 9 | MDL-04 | The validity matrix and viewpoints | First | Specified | MDL-08 | Relationship matrix (bundled `relationships.xml`); 25 viewpoints (bundled `viewpoints.xml`) | M1 |
| 10 | MDL-05 | Properties, features and specializations | First | Specified | MDL-03 | Property; Feature and the 12 feature keys; Profile; Metadata | M1 |
| 11 | MDL-06 | Sketch and canvas model classes | First | Specified | MDL-03 | Sketch view, sticky, actor; canvas view, block, sticky, image, connection | M1 |
| 12 | FMT-01 | Read `.archimate` | First | Specified | MDL-05, MDL-06 | XML reader; load errors | M1 |
| 13 | FMT-02 | Write `.archimate`, byte-exact | First | Specified | FMT-01, FND-02 | Writer; tables generated from `archimate.ecore` and `canvas.ecore`; the first parity tests (L2) | M1 |
| 14 | FMT-03 | Archive files and images | First | Specified | FMT-02 | Zip library; image store; the folder layout for images | M1 |
| 15 | FMT-04 | Old models | First | Specified | FMT-02 | Rename table for old types; version comparison; the five repairs | M1 |
| 16 | FMT-05 | Later versions and unknown content | First | Specified | FMT-03, FMT-04 | Version check; unknown content kept through a save | M1 |
| 17 | MDL-07 | The integrity check | First | Specified | MDL-04, MDL-05 | Model check that gates a save | M1 |
| 18 | CLI-01 | Command line: load, save, new | First | Specified | FMT-03, FMT-04, FMT-05, MDL-07 | Command-line tool; `--loadModel`, `--saveModel`, `--createEmptyModel` | M1 |
| 19 | RND-01 | Drawing interface, colours and fonts | First | Specified | MDL-08, FND-04 | The drawing interface; the Core Graphics back end; colour values; the font to draw with: the system font by default, a file's own font as stored (D-12) | M2 |
| 20 | RND-02 | Text layout | First | Specified | RND-01, FND-03 | Text laid out by the system, with its own line breaks (D-12); alignment and text position | M2 |
| 21 | RND-03 | Figure base and defaults | First | Specified | RND-02, MDL-05 | The figure protocol; the values a figure draws with; the outline inset and line styles; the rectangle and rounded rectangle; the label box; defaults per type (size, colours, alignment); the corpus model `figures` and the picture comparison | M2 |
| 22 | RND-16 | The other shared shapes, gradient and images | First | Specified | RND-03 | The box, cylinder, parallelogram, process and service shapes; the gradient; the place of a user's image on an object | M2 |
| 23 | RND-04 | Element figures: business | First | Specified | RND-16 | Figures, icons and variants of the 13 business types; the eight figures that other layers share | M2 |
| 24 | RND-05 | Element figures: application, strategy and implementation | First | Specified | RND-16, RND-04 | Figures, icons and variants of 18 types: application, strategy, and implementation and migration | M2 |
| 25 | RND-06 | Element figures: technology and physical | First | Specified | RND-16, RND-04 | Figures, icons and variants of 17 types: technology and physical | M2 |
| 26 | RND-07 | Element figures: motivation and other | First | Specified | RND-16 | Figures, icons and variants of 13 types: motivation, and location, grouping and junction | M2 |
| 27 | RND-08 | Group, note, view reference, image, sketch and canvas figures | First | Specified | RND-16, MDL-06 | The non-ArchiMate figures | M2 |
| 28 | RND-09 | Connection lines and ends | First | Specified | RND-01 | Line style and ends per relationship; rounded bends; line jumps | M2 |
| 29 | RND-10 | Anchors, bendpoints and the fan router | First | Specified | RND-03, RND-09 | Anchors; relative bendpoints; the fan router; self-connections; connection to connection | M2 |
| 30 | RND-11 | The Manhattan router | First | Specified | RND-10 | The Manhattan router | M2 |
| 31 | RND-12 | Label expressions | First | Specified | MDL-04, MDL-05, MDL-08 | The expression language | M2 |
| 32 | RND-13 | Connection labels | First | Specified | RND-02, RND-10, RND-12 | Label positions and backgrounds | M2 |
| 33 | RND-14 | The legend | First | Specified | RND-04, RND-05, RND-06, RND-07, RND-16 | The legend figure and its options; the icons of the 11 relationships | M2 |
| 34 | RND-15 | Viewpoints and hidden nested connections | First | Specified | RND-08, RND-10, MDL-04 | The ghost and hide modes; the filter for connections implied by nesting | M2 |
| 35 | EXP-01 | Whole-view rendering and PNG | First | Specified | RND-11, RND-13, RND-14, RND-15, FMT-03 | Whole-view rendering; the extent of a view; PNG data; the image map; the picture and bounds parity tests for whole views | M2 |
| 36 | EXP-02 | SVG, PDF and the export options on the command line | First | Specified | EXP-01, CLI-01 | The SVG back end; PDF and SVG data of a view; the picture export options on the command line | M2 |
| 37 | APP-01 | The document window | First | Specified | EXP-01, FMT-03, FMT-04, FMT-05 | The document type; the window with the tree, the views and room for the inspector; zoom and scroll; the background of a sketch view on screen; read-only | M2 |
| 38 | APP-05 | Export As Image and Copy As Image | First | Specified | APP-01, EXP-02 | Export As Image for the view in front, with the save panel, the formats and the scale; Copy As Image | M2 |
| 39 | APP-02 | The inspector, read-only | First | Specified | APP-01 | The inspector; Markdown documentation | M2 |
| 40 | APP-03 | File type next to the Java app; Quick Look | First | Specified | APP-01, EXP-02 | The file type declaration; the Quick Look preview and thumbnails | M2 |
| 41 | EDT-01 | Commands, undo and saving | First | Specified | APP-01, MDL-07 | Commands on the document's undo, with rename in the tree as the first one; save; autosave; changes on disk | M3 |
| 42 | TRE-01 | Tree: new and delete | First | Specified | EDT-01 | New element, folder and ArchiMate view; delete with its cascade | M3 |
| 43 | TRE-03 | Tree: duplicate, move, drag and drop, cut and paste | First | Specified | TRE-01 | Duplicate of elements and views; move by drag and drop and by cut and paste | M3 |
| 44 | EDT-03 | Set Concept Type | First | Specified | TRE-01 | Set Concept Type for elements and relationships; relationships that become invalid turned into associations | M3 |
| 45 | TRE-02 | Tree search, filters and decorations | First | Specified | APP-01 | Search and filters; hidden folders; decorations | M3 |
| 46 | INS-01 | Inspector: name, documentation, type fields | First | Specified | EDT-01, APP-02 | Editable main sections | M3 |
| 47 | INS-02 | Properties and the Properties Manager | First | Specified | INS-01 | Properties table; Properties Manager | M3 |
| 48 | INS-03 | Specializations | First | Specified | INS-01 | Specialization field in the inspector; Specializations Manager | M3 |
| 49 | INS-05 | The Image Manager | First | Specified | INS-03 | Image Manager; the image of a specialization | M3 |
| 50 | INS-04 | Analysis | First | Specified | APP-02 | Used in views; model relations | M3 |
| 51 | EDT-02 | Find and replace | First | Specified | EDT-01 | Find and replace | M3 |
| 52 | APP-04 | New model, recent files, settings | First | Specified | EDT-01 | New model; recent files; the view and the open folders of the last session; Settings window with the first pages | M3 |
| 53 | TRE-04 | Tree: Go Into, sorting and folder colours | First | Specified | TRE-02, APP-04 | Go Into, Back and Home in the tree; alphanumeric sorting; folder colours chosen by the user | M3 |
| 54 | VAL-01 | The validator | First | Specified | APP-01, APP-04, MDL-07 | Validation checks; Validator panel | M3 |
| 55 | CNV-01 | Canvas: hit-testing, click selection and handles | First | Specified | EDT-01, RND-15, FND-04 | Canvas view; hit-testing; click selection; handles | M4 |
| 56 | CNV-19 | Canvas: marquee, keyboard, context menu and tooltips | First | Specified | CNV-01, EDT-03 | Marquee; keyboard selection; Select All and Select Objects of Same Type; context menu; tooltips | M4 |
| 57 | CNV-02 | Move and resize; grid and snapping | First | Specified | CNV-01 | Move, resize; grid; snap to grid and to geometry | M4 |
| 58 | CNV-03 | Palette and create | First | Specified | CNV-02 | Palette; creation tool | M4 |
| 59 | CNV-20 | Edit a name in place; find and replace in a view | First | Specified | CNV-03, CNV-19, EDT-02 | In-place text editor; rename on a view; find and replace in a view | M4 |
| 60 | CNV-04 | Nesting and its relationships | First | Specified | CNV-03 | Nesting rules; relationships created by nesting | M4 |
| 61 | CNV-05 | Connections under the ArchiMate rules | First | Specified | CNV-03, CNV-19 | Connection rules; connection tool; loops; connection to connection | M4 |
| 62 | CNV-21 | Reconnect a connection | First | Specified | CNV-05, TRE-01 | Reconnect; its effect on other views | M4 |
| 63 | CNV-06 | Bendpoints and the router choice | First | Specified | CNV-05, CNV-19 | Bendpoint editing; router per view; Invert Connection Direction | M4 |
| 64 | CNV-07 | Drag from the tree onto a view | First | Specified | CNV-04, CNV-05, TRE-03 | Drop from the tree, with relationships | M4 |
| 65 | CNV-08 | Copy, cut, paste and Paste Special | First | Specified | CNV-05, CNV-19, TRE-01 | Copy snapshot; pasteboard; paste between models | M4 |
| 66 | CNV-09 | Delete from the view and from the model | First | Specified | CNV-05, CNV-19, TRE-01 | The delete variants | M4 |
| 67 | CNV-10 | Align, match size, default size, order | First | Specified | CNV-02, CNV-19 | Position and order actions | M4 |
| 68 | CNV-11 | Appearance | First | Specified | CNV-05, INS-01 | Fill, line, font, alignment, opacity, gradient, icon colour; a connection's label visibility and position; a plain connection's line style and arrowheads; a junction's hidden arrowheads | M4 |
| 69 | CNV-12 | Figure variant, custom image, label expression | First | Specified | CNV-11, INS-05 | Figure chooser; image on an object; label expression editor | M4 |
| 70 | CNV-13 | Notes, groups, images, view references, legends | First | Specified | CNV-03, CNV-07, CNV-20, RND-14 | Creating and editing the non-ArchiMate objects | M4 |
| 71 | CNV-14 | Viewpoint, lock, link with the tree | First | Specified | CNV-19, TRE-02 | Viewpoint on a view; lock; selection link | M4 |
| 72 | CNV-15 | Magic connector | First | Specified | CNV-05, CNV-20 | The magic connector | M4 |
| 73 | CNV-22 | New-element shortcut and format painter | First | Specified | CNV-12, CNV-13, CNV-20 | The new-element list; the format painter with Copy Style and Paste Style | M4 |
| 74 | CNV-16 | Generate View, overview, full screen | First | Specified | CNV-07, CNV-19 | Generate View; overview | M4 |
| 75 | CNV-17 | Print | First | Specified | CNV-01 | Printing a view | M4 |
| 76 | CNV-18 | The canvas for VoiceOver | First | Specified | CNV-13, CNV-14, CNV-19, CNV-20 | Accessibility elements, reading order, focus, contrast and rotors on the canvas | M4 |
| 77 | CNV-23 | Editing the canvas without a pointer | First | Specified | CNV-04, CNV-07, CNV-15, CNV-18, CNV-22 | The one keyboard model of the canvas; Move Into and Out of Container; the plain connection in Connect…; move and resize from VoiceOver; the keyboard-only test of the canvas | M4 |
| 78 | XCH-01 | Merge another model | First | Specified | EDT-01 | Model merge with its update rules | M5 |
| 79 | XCH-02 | CSV export | First | Specified | CLI-01 | CSV writer and its options | M5 |
| 80 | XCH-03 | CSV import | First | Specified | XCH-01, XCH-02 | CSV reader and its matching rules | M5 |
| 81 | XCH-04 | Open Exchange Format export | First | Specified | RND-03, APP-04 | Exchange writer | M5 |
| 82 | XCH-05 | Open Exchange Format import | First | Specified | XCH-04, CNV-13 | Exchange reader | M5 |
| 83 | XCH-06 | Schema check of exchange files | First | Specified | XCH-05 | Validation against the bundled schemas, before an import and after an export | M5 |
| 84 | TPL-01 | Templates | First | Specified | APP-04, EXP-01 | `.architemplate`; template chooser; save as template; `--createEmptyModel` from a template | M5 |
| 85 | RPT-01 | HTML report: the generator | First | Specified | EXP-01, APP-02 | Report generator; the bundled web files and hint pages; Markdown as HTML | M5 |
| 86 | RPT-02 | HTML report: export and preview | First | Specified | RPT-01, APP-01 | File > Report > HTML… with its progress; the report preview window | M5 |
| 87 | SKT-01 | Editing sketch views | First | Specified | CNV-13 | Sketch palette and objects; New Sketch View; choosing a sketch view's background | M5 |
| 88 | CAN-01 | Editing canvas views | First | Specified | CNV-13, CNV-14 | Canvas palette and objects; blank canvas; hint and notes fields | M5 |
| 89 | CAN-02 | Canvas templates (`.archicanvas`) | First | Specified | CAN-01, TPL-01 | `.archicanvas`; canvas from a template; model with canvas; save canvas as template; the four built-in canvas templates | M5 |
| 90 | NAV-01 | Relationships matrix | First | Specified | MDL-04, APP-01 | Matrix window | M5 |
| 91 | NAV-02 | Navigator | First | Specified | INS-04, CNV-07 | Navigator panel | M5 |
| 92 | VIS-01 | Visualiser | First | Specified | RND-09, INS-04 | Graph view with its own layout | M5 |
| 93 | HLP-01 | Help and hints | First | Specified | APP-01 | Help window; Hints panel; the bundled help pages | M5 |
| 94 | CLI-02 | The remaining command-line options | First | Specified | XCH-01, XCH-03, XCH-05, XCH-06, RPT-01, VAL-01 | Import, export and report options with the Java names; `--validate`, which the Java app lacks | M5 |

## Milestones

| Milestone | Specs | Done when |
|---|---|---|
| M0 Foundation | 4 | The workspace builds an empty Mac app, reference output exists for the corpus, and the questions on text layout and canvas technology have an answer |
| M1 Model and files | 14 | Every file in the corpus loads and saves byte for byte like the Java app, from the command line |
| M2 Viewer | 22 | The app opens any model and every view has the Java app's layout |
| M3 Editing the model | 14 | A model can be built and changed without a diagram, saved, and opened in the Java app |
| M4 Editing diagrams | 23 | The click-through "model a small landscape from scratch" passes |
| M5 Interchange and reports | 17 | Every import, export and report matches the Java app's output for the corpus |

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
- The "#" column is the build order. When a spec was split, its first part kept the ID and its second part got the next free number of the prefix, so the IDs no longer run in order: CNV-19 follows CNV-01.
- RND-04 to RND-08 come after RND-16. RND-04 builds the figures that several layers share, so RND-05 and RND-06 come after it. RND-07, RND-08, RND-09 and RND-12 do not depend on each other and can be built in parallel sessions. So can most of M3 after EDT-01 and most of M5.
- MDL-06 is in M1 although sketch and canvas views are edited only in M5: without those classes a file that holds one cannot be saved.
- TRE-04 comes after APP-04: its sorting switch and folder colours need the Settings window to be clicked through.
- CLI-02 comes last because it only exposes what the other M5 specs build.

## Open after writing the specs

The specs of M1 to M5 were written on 2026-12-22, before M0 was finished and before FND-04 was decided. FND-04 has since been decided as those specs assumed: the canvas is one AppKit view that draws with Core Graphics and Core Text (D-15), so where a spec says "Assumed: P6", read D-15. The owner then had the sixteen specs that looked too big split, and the Java features that no spec covered added. That brought the plan from 76 to 94 specs.

Where the documents made no choice, a spec takes the simplest reading and marks it "Assumed:"; the owner confirms or changes those when the spec is built. What follows is about the plan itself. None of it is decided.

**To decide before the spec is built**

- **Licence of ported Draw2D code** (RND-10, RND-11, RND-13). The routers, anchors and label locators are ports of code under the Eclipse Public License 2.0. This repository is MIT and the fork is public.
- **How a model lives in memory** (MDL-01). Assumed: model classes are `@Observable`, not `Sendable` and not tied to an actor; the app keeps a model on the main actor. Every later spec builds on this.
- **Unknown content against byte-exact saves** (FMT-05, P3 against P10). Assumed: unknown attributes and elements are kept only in files that state model version 5.0.0 or later; in older files they are dropped, as the Java app does.
- **Keys on the canvas** (the table is in CNV-23; CNV-19, CNV-02 and CNV-05 follow it). Assumed: Tab steps through the items in reading order, the arrow keys move the selected ones, and Control-Tab leaves the canvas. The Java app's selection with the arrow keys is not carried over.

**Other points**

- **Still at the limit of 3 to 4 days:** MDL-03, RND-10, EDT-01, APP-02, CNV-08 and VIS-01.
- **Lock** exists only on the objects of a canvas view. CNV-14 builds it and CAN-01 uses it; it could move to CAN-01.
- **MDL-07** uses neither the matrix nor the viewpoints, and the Java command line saves without the check, so its dependency on MDL-04 and CLI-01's on MDL-07 could go. Its corpus test needs FMT-04.
- **Tabs for views.** The Java app opens views as tabs; APP-01 shows the one view selected in the sidebar.
- **New corpus models,** each with a run of the Java app: `format-coverage` (FMT-02), `old-names` and `old-opacity` (FMT-04), `figures` (RND-03), `objects` (RND-08), `connections` (RND-09), `routes` (RND-10), `manhattan` (RND-11), `connection-labels` (RND-13), `legend` (RND-14), `viewpoints-and-nesting` (RND-15), `sketch-backgrounds` (APP-01), `markdown` (APP-02), `specializations` (INS-03), `new-model` (APP-04), and one each for XCH-04, CNV-11, CNV-12, CNV-13 and CNV-16. XCH-01, XCH-03 and XCH-05 add an import step to `scripts/reference.sh`.
- **Third-party packages the specs name:** swift-argument-parser (FND-01), ZIPFoundation, MIT (FMT-03), swift-markdown, Apache 2.0 (RND-12, APP-02). XCH-06 uses the system's libxml2.

## Later (not specs yet)

Scripting that runs jArchi scripts; collaboration on coArchi repositories; iPad and iPhone; a native PDF report; Shortcuts and App Intents; Spotlight. See DESIGN.md open point 4.
