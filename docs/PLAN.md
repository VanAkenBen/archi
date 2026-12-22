# Archimate (working name) — implementation plan

76 specs: 76 First release, 0 Next, 0 Later. 2 built, 2 specified, 72 still to write. Design: [DESIGN.md](DESIGN.md).

Everything in this table is built before any public release (D-5), so every spec has stage First. The milestones M0 to M5 are internal checkpoints; each ends with a test session that runs every test and compares with the Java app's reference output. There are no dates. One spec is at most about 3 to 4 days of work.

Spec files go in `docs/specs/<prefix in lower case>/<ID>-<short-name>.md` and follow the ten sections in [research §7](research/README.md).

## Specs in build order

| # | Spec | Title | Stage | Status | Depends on | Introduces | Milestone |
|---|---|---|---|---|---|---|---|
| 1 | FND-01 | Repository, workspace and rules | First | Built | – | A guard against pushing our working files; `CLAUDE.md`; folder `native/` with the Xcode workspace, the packages (Model, ModelIO, Rendering, Canvas, Features), the Mac app target and the command-line target; String Catalog; test targets | M0 |
| 2 | FND-02 | Reference output from the Java app | First | Built | FND-01 | Model corpus (the repo's fixtures, old-format models, one large generated model); script that runs the Java app's command line; reference output: canonical saves, CSV, exchange XML, view pictures, element bounds | M0 |
| 3 | FND-03 | Font strings and text layout | First | Specified | FND-02 | The font-string value: an SWT font string, read and written back unchanged; the report on text layout after D-12 | M0 |
| 4 | FND-04 | Spike: canvas technology and speed | First | Specified | FND-01 | Decision on the canvas technology; drawing benchmark with 2,000 objects | M0 |
| 5 | MDL-01 | Model core | First | Planned | FND-01 | Model, Folder and folder types, Element with its 61 types (layer and aspect), ids, defaults, containment | M1 |
| 6 | MDL-02 | Relationships, views and diagram objects | First | Planned | MDL-01 | Relationship with its 11 types; View (ArchiMate); diagram object, group, note, image, view reference; connection, bendpoint, bounds; reference bookkeeping | M1 |
| 7 | MDL-03 | Change events, copy and lookups | First | Planned | MDL-02 | Change events; copy with new ids; id index; model and diagram utilities | M1 |
| 8 | MDL-04 | The validity matrix and viewpoints | First | Planned | MDL-02 | Relationship matrix (bundled `relationships.xml`); 25 viewpoints (bundled `viewpoints.xml`) | M1 |
| 9 | MDL-05 | Properties, features and specializations | First | Planned | MDL-03 | Property; Feature and the 12 feature keys; Profile; Metadata | M1 |
| 10 | MDL-06 | Sketch and canvas model classes | First | Planned | MDL-03 | Sketch view, sticky, actor; canvas view, block, sticky, image, connection | M1 |
| 11 | FMT-01 | Read `.archimate` | First | Planned | MDL-05, MDL-06 | XML reader; load errors | M1 |
| 12 | FMT-02 | Write `.archimate`, byte-exact | First | Planned | FMT-01, FND-02 | Writer; tables generated from `archimate.ecore` and `canvas.ecore`; the first parity tests (L2) | M1 |
| 13 | FMT-03 | Archive files and images | First | Planned | FMT-02 | Zip library; image store; the folder layout for images | M1 |
| 14 | FMT-04 | Old models, later versions and unknown content | First | Planned | FMT-02 | Rename table for old types; the five repairs; version check; unknown content kept through a save | M1 |
| 15 | MDL-07 | The integrity check | First | Planned | MDL-04, MDL-05 | Model check that gates a save | M1 |
| 16 | CLI-01 | Command line: load, save, new | First | Planned | FMT-03, FMT-04, MDL-07 | Command-line tool; `--loadModel`, `--saveModel`, `--createEmptyModel` | M1 |
| 17 | RND-01 | Drawing interface, colours and fonts | First | Planned | MDL-02, FND-04 | Drawing interface; Core Graphics back end; colour values; the font to draw with: the system font by default, a file's own font as stored (D-12) | M2 |
| 18 | RND-02 | Text layout | First | Planned | RND-01, FND-03 | Text laid out by the system, with its own line breaks (D-12); alignment and text position | M2 |
| 19 | RND-03 | Figure base, shared shapes and defaults | First | Planned | RND-02, MDL-05 | Figure protocol; the eight shared shapes; gradient, line styles, custom image placement; defaults per type (size, colours, alignment) | M2 |
| 20 | RND-04 | Element figures: business | First | Planned | RND-03 | Figures, icons and variants of the 13 business types | M2 |
| 21 | RND-05 | Element figures: application and strategy | First | Planned | RND-03 | Figures, icons and variants of 13 types | M2 |
| 22 | RND-06 | Element figures: technology and physical | First | Planned | RND-03 | Figures, icons and variants of 17 types | M2 |
| 23 | RND-07 | Element figures: motivation, implementation, other | First | Planned | RND-03 | Figures, icons and variants of 18 types, including location, grouping and junction | M2 |
| 24 | RND-08 | Group, note, view reference, image, sketch and canvas figures | First | Planned | RND-03, MDL-06 | The non-ArchiMate figures | M2 |
| 25 | RND-09 | Connection lines and ends | First | Planned | RND-01 | Line style and ends per relationship; rounded bends; line jumps | M2 |
| 26 | RND-10 | Anchors, bendpoints and the fan router | First | Planned | RND-03, RND-09 | Anchors; relative bendpoints; fan router; self-connections; connection to connection | M2 |
| 27 | RND-11 | The Manhattan router | First | Planned | RND-10 | Manhattan router | M2 |
| 28 | RND-12 | Label expressions | First | Planned | MDL-05 | Expression language | M2 |
| 29 | RND-13 | Connection labels | First | Planned | RND-02, RND-10, RND-12 | Label positions and backgrounds | M2 |
| 30 | RND-14 | The legend | First | Planned | RND-04, RND-05, RND-06, RND-07, RND-12 | Legend figure and its options | M2 |
| 31 | RND-15 | Viewpoints and hidden nested connections | First | Planned | RND-08, RND-10, MDL-04 | Ghost and hide modes; filter for connections implied by nesting | M2 |
| 32 | EXP-01 | Export to PNG, PDF and SVG | First | Planned | RND-11, RND-13, RND-14, RND-15, CLI-01 | Whole-view rendering; SVG back end; export option on the command line; picture and bounds parity tests for whole views | M2 |
| 33 | APP-01 | The document window | First | Planned | EXP-01, FMT-03, FMT-04 | Document type; window with tree, views and room for the inspector; zoom and scroll; read-only | M2 |
| 34 | APP-02 | The inspector, read-only | First | Planned | APP-01 | Inspector; Markdown documentation | M2 |
| 35 | APP-03 | File type next to the Java app; Quick Look | First | Planned | APP-01 | File type declaration; Quick Look preview and thumbnails | M2 |
| 36 | EDT-01 | Commands, undo and saving | First | Planned | APP-01, MDL-07 | Commands on the document's undo; save; autosave; changes on disk | M3 |
| 37 | TRE-01 | Tree editing | First | Planned | EDT-01 | New, rename, delete with its cascade, duplicate, move, drag and drop | M3 |
| 38 | TRE-02 | Tree search, filters and decorations | First | Planned | APP-01 | Search and filters; hidden folders; decorations | M3 |
| 39 | INS-01 | Inspector: name, documentation, type fields | First | Planned | EDT-01, APP-02 | Editable main sections | M3 |
| 40 | INS-02 | Properties and the Properties Manager | First | Planned | INS-01 | Properties table; Properties Manager | M3 |
| 41 | INS-03 | Specializations and images | First | Planned | INS-01 | Specialization section and manager; Image Manager | M3 |
| 42 | INS-04 | Analysis | First | Planned | APP-02 | Used in views; model relations | M3 |
| 43 | EDT-02 | Find and replace | First | Planned | EDT-01 | Find and replace | M3 |
| 44 | APP-04 | New model, recent files, settings | First | Planned | EDT-01 | New model; recent files; Settings window with the first pages | M3 |
| 45 | VAL-01 | The validator | First | Planned | APP-01, MDL-07 | Validation checks; Validator panel | M3 |
| 46 | CNV-01 | Canvas: selection, marquee, handles, keyboard | First | Planned | EDT-01, RND-15, FND-04 | Canvas view; hit-testing; selection; context menu | M4 |
| 47 | CNV-02 | Move and resize; grid and snapping | First | Planned | CNV-01 | Move, resize; grid; snap to grid and to geometry | M4 |
| 48 | CNV-03 | Palette, create, edit a name in place | First | Planned | CNV-02 | Palette; creation tool; in-place text editor | M4 |
| 49 | CNV-04 | Nesting and its relationships | First | Planned | CNV-03 | Nesting rules; relationships created by nesting | M4 |
| 50 | CNV-05 | Connections under the ArchiMate rules | First | Planned | CNV-03 | Connection tool; reconnect; connection to connection | M4 |
| 51 | CNV-06 | Bendpoints and the router choice | First | Planned | CNV-05 | Bendpoint editing; router per view | M4 |
| 52 | CNV-07 | Drag from the tree onto a view | First | Planned | CNV-05, TRE-01 | Drop from the tree, with relationships | M4 |
| 53 | CNV-08 | Copy, cut, paste and Paste Special | First | Planned | CNV-05 | Copy snapshot; pasteboard; paste between models | M4 |
| 54 | CNV-09 | Delete from the view and from the model | First | Planned | CNV-05, TRE-01 | The delete variants | M4 |
| 55 | CNV-10 | Align, match size, default size, order | First | Planned | CNV-02 | Position and order actions | M4 |
| 56 | CNV-11 | Appearance | First | Planned | CNV-01, INS-01 | Fill, line, font, alignment, opacity, gradient, icon colour | M4 |
| 57 | CNV-12 | Figure variant, custom image, label expression | First | Planned | CNV-11, INS-03 | Figure chooser; image on an object; label expression editor | M4 |
| 58 | CNV-13 | Notes, groups, images, view references, legends | First | Planned | CNV-03, RND-14 | Creating and editing the non-ArchiMate objects | M4 |
| 59 | CNV-14 | Viewpoint, lock, link with the tree | First | Planned | CNV-01, TRE-02 | Viewpoint on a view; lock; selection link | M4 |
| 60 | CNV-15 | Magic connector, new-element shortcut, format painter | First | Planned | CNV-05, CNV-11 | The three fast tools | M4 |
| 61 | CNV-16 | New view, Generate View, duplicate, overview, full screen | First | Planned | CNV-07 | View creation; overview | M4 |
| 62 | CNV-17 | Print | First | Planned | CNV-01 | Printing a view | M4 |
| 63 | CNV-18 | The canvas for VoiceOver and the keyboard | First | Planned | CNV-06, CNV-13 | Accessibility elements and keyboard editing on the canvas | M4 |
| 64 | XCH-01 | Merge another model | First | Planned | EDT-01 | Model merge with its update rules | M5 |
| 65 | XCH-02 | CSV export | First | Planned | CLI-01 | CSV writer and its options | M5 |
| 66 | XCH-03 | CSV import | First | Planned | XCH-01, XCH-02 | CSV reader and its matching rules | M5 |
| 67 | XCH-04 | Open Exchange Format export | First | Planned | RND-03, APP-04 | Exchange writer | M5 |
| 68 | XCH-05 | Open Exchange Format import and schema check | First | Planned | XCH-04 | Exchange reader; validation against the schemas | M5 |
| 69 | TPL-01 | Templates | First | Planned | APP-04, EXP-01 | `.architemplate`; template chooser; save as template | M5 |
| 70 | RPT-01 | HTML report and preview | First | Planned | EXP-01, APP-01 | Report generator; the bundled web files; preview window | M5 |
| 71 | SKT-01 | Editing sketch views | First | Planned | CNV-13 | Sketch palette and objects | M5 |
| 72 | CAN-01 | Editing canvas views | First | Planned | CNV-13, TPL-01 | Canvas palette and objects; `.archicanvas` | M5 |
| 73 | NAV-01 | Relationships matrix and Navigator | First | Planned | INS-04 | Matrix window; Navigator | M5 |
| 74 | VIS-01 | Visualiser | First | Planned | RND-09, INS-04 | Graph view with its own layout | M5 |
| 75 | HLP-01 | Help and hints | First | Planned | APP-01 | Help window; Hints panel; the bundled help pages | M5 |
| 76 | CLI-02 | The remaining command-line options | First | Planned | XCH-01, XCH-03, XCH-05, RPT-01, VAL-01 | Import, export, report and validation options with the Java names | M5 |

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
- **M2:** the source of the GEF 3.29 fork that Archi builds against, read before RND-10 and RND-11 are written. Draw2D's routers are not in this repo. Its text wrapping is not ported (D-12).
- **M5:** the Open Group schemas and the HTML report's web files, both already in this repo.

## Notes on order

- Files come before pictures and pictures before editing, so each layer is checked against the Java app before the next builds on it.
- FND-03 and FND-04 come first because their answers shape RND-02 and CNV-01. Since D-12 the system lays out text, which makes RND-02 small; CNV-01 is still the spec most likely to be wrong.
- The four element-figure specs (RND-04 to RND-07) and RND-08, RND-09 and RND-12 do not depend on each other and can be built in parallel sessions. So can most of M3 after EDT-01 and most of M5.
- MDL-06 is in M1 although sketch and canvas views are edited only in M5: without those classes a file that holds one cannot be saved.
- CLI-02 comes last because it only exposes what the other M5 specs build.

## Later (not specs yet)

Scripting that runs jArchi scripts; collaboration on coArchi repositories; iPad and iPhone; a native PDF report; Shortcuts and App Intents; Spotlight. See DESIGN.md open point 4.
