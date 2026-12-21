# Tests and fixtures

Research of 2026-12-21 on the Java source at upstream commit `04778f21a`. Nothing was built or run: this Mac has no Java 25 or Maven. Method counts are exact; the split into categories is a judgement from the imports of all 160 test classes and a reading of about 45. Paths are relative to the repo root.

The Java tests are the best executable description of how Archi behaves. This report says how much of it carries over to Swift, and where we need our own checks against the Java app.

## 1. What the suite covers

There are **1,180 test methods** in 160 classes: 1,037 `@Test` and 143 with the project's own `@ParamsTest` (a parameterised test). More cases run than that, because parameterised methods fan out over about 60 element types and 14 abstract test classes are inherited. *Inferred, not run.*

Categories:

- **a** — pure logic with no UI: portable to Swift Testing almost line for line. Value types such as GEF's command and Draw2D's point count as pure.
- **b** — needs SWT or GEF objects but really tests logic: portable once the logic is separated.
- **c** — bound to Eclipse UI behaviour: not portable.

| Bundle (`tests/…`) | Classes | Methods | a / b / c | Covers |
|---|---|---|---|---|
| `com.archimatetool.model.tests` | 35 | 320 | 320 / 0 / 0 | model objects, utilities, matrix, viewpoints |
| `com.archimatetool.editor.tests` | 83 | 623 | 341 / 221 / 61 | see below |
| `com.archimatetool.csv.tests` | 2 | 52 | 52 / 0 / 0 | row formatting, import and update rules |
| `com.archimatetool.jasperreports.tests` | 7 | 61 | 53 / 0 / 8 | report data sources |
| `com.archimatetool.hammer.tests` | 11 | 29 | 26 / 3 / 0 | validation checks |
| `com.archimatetool.canvas.tests` | 7 | 28 | 0 / 20 / 8 | defaults, presentation data |
| `com.archimatetool.markdown.tests` | 1 | 18 | 18 / 0 / 0 | Markdown conversion |
| `com.archimatetool.export.svg.tests` | 3 | 16 | 0 / 4 / 12 | viewBox arithmetic; "file is larger than 100 bytes" |
| `com.archimatetool.zest.tests` | 1 | 11 | 11 / 0 / 0 | graph depth, direction, viewpoint filter |
| `org.opengroup.archimate.xmlexchange.tests` | 3 | 6 | 6 / 0 / 0 | exchange import and export |
| `com.archimatetool.commandline.tests` | 3 | 5 | 5 / 0 / 0 | load and create-empty |
| `com.archimatetool.jdom.tests` | 1 | 5 | 5 / 0 / 0 | XML wrapper (not relevant to Swift) |
| `com.archimatetool.modelimporter.tests` | 1 | 4 | 4 / 0 / 0 | merge: update, update all, none |
| `com.archimatetool.help.tests` | 1 | 1 | 1 / 0 / 0 | one command with undo |
| `com.archimatetool.reports.tests` | 1 | 1 | 0 / 1 / 0 | HTML report folder structure |
| **Total** | **160** | **1,180** | **842 / 249 / 89** | |

So 71% is pure logic, 21% is logic behind UI objects and 8% is UI-bound.

The editor bundle in more detail:

- **a, 341:** label expressions 127 (`ui/textrender`), model logic 107 (`model/**`), utilities 60, tree delete and duplicate 17, copy and paste 9, other 21.
- **b, 221:** presentation data per type 75 (`ui/factory`: default size, colour, alignment), figures 39, tree drag-drop and find/replace 22, colours 15, recent-files menu 11, properties labels 11, connection policy 8, diagram factory 8, other 32.
- **c, 61:** image factory 14, font factory 14, edit-part factories 16, image export providers 8, plug-in install 5, other 4.

## 2. Test infrastructure

- `tests/com.archimatetool.testsupport`: `TestUtils` (temp files, locating fixtures through the OSGi bundle, three reflection helpers, making sure a display exists) and `TestData` (one constant, the Archisurance model). `AsyncTestRunner` is unused.
- The real helpers are in the editor tests: `…/testingtools/ArchimateTestModel.java` (load or create a model with its undo stack and image store) and `ArchimateTestEditor.java` (a window with a GEF viewer).
- No test uses the Eclipse workbench. A display is created on demand; macOS adds `-XstartOnFirstThread` (`tests/pom.xml`); Linux CI runs under `xvfb-run`.
- Reflection is rare (8 call sites in 3 classes) because the test bundles are OSGi fragments that reach package-private members directly. Swift needs `@testable import`.
- `@ParamsTest` maps to `@Test(arguments:)`.
- `tests/com.archimatetool.tests/…/AllTests.java` names the 15 per-bundle suites and is not a Maven module. *Inferred:* it is a launcher for the IDE.

## 3. Fixtures

Native models are `version="5.0.0"` unless noted.

| Path | Bytes | What it exercises |
|---|---|---|
| `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` | 110,250 | the main fixture: 17 views, 38 bendpoints |
| `tests/org.opengroup.archimate.xmlexchange.tests/testdata/Archisurance.archimate` | 115,938 | a variant with properties, sketch and canvas views |
| `tests/com.archimatetool.editor.tests/testdata/models/testmodel1.archimate` | 3,326 | four views including a sketch |
| `…/models/testCopySnapshot.archimate`, `testDeleteHandler.archimate`, `testFindReplace.archimate` | 4,629 / 6,481 / 3,616 | copy and paste, delete cascade, find |
| `…/models/model_zipped.archimate` | 32,770 | the archive format: `model.xml` and two images; it declares version 5.8.0 |
| `…/models/compatibility_test1.archimate`, `…test2…`, `…test3…` | 267 / 174 / 1,465 | a future version 10.0.0 with unknown content; a wrong namespace; unknown types |
| `tests/com.archimatetool.modelimporter.tests/testdata/test.archimate` | 4,561 | the merge source |
| `tests/com.archimatetool.reports.tests/testdata/test.archimate` | 5,493 | ArchiMate, sketch and canvas views |
| `tests/com.archimatetool.csv.tests/testdata/*.csv` (13 files) | 144–428 | CRLF, quotes and newlines in fields, blank IDs, changed IDs, comments, duplicates |
| `tests/org.opengroup.archimate.xmlexchange.tests/testdata/Sample1.xml`, `bendpoint.test.xml` | 925 / 2,572 | Open Exchange Format input |
| `tests/com.archimatetool.editor.tests/testdata/img/*.png`, `zip/test.zip` | up to 662,299 / 11,969 | image storage, zip helpers |

Shipped with the app, untested, and valuable as fixtures:

- `com.archimatetool.templates/templates/customizable-report.architemplate` (145,599) and four `com.archimatetool.canvas/templates/*.archicanvas` (62,472 to 433,221). Each holds `Thumbnails/1.png`, an image rendered by the Java app. In three canvas templates the inner `model.archimate` is itself an archive with images.
- Reference data: `com.archimatetool.model/model/relationships.xml` (233,233), `viewpoints.xml`, `archimate.ecore`; `org.opengroup.archimate.xmlexchange/xsd/*.xsd`.

**There is no fixture in an old format.** The only pre-ArchiMate-3 file is an Archisurance model, version 2.6.0, inside `tests/com.archimatetool.editor.tests/testdata/zip/test.zip`, and it is only used as zip content, never loaded as a model. Backward compatibility therefore lives in code that tests barely pin:

- the version history in `com.archimatetool.model/src/com/archimatetool/model/ModelVersion.java`;
- the type renames in `…/model/util/ConverterExtendedMetadata.java` (no test);
- the five handlers in `com.archimatetool.editor/…/editor/model/compatibility/handlers/` (three have tests, mostly of their version checks).

## 4. Tests that compare with expected output

- **Exact strings, the best parity checks:**
  - `tests/com.archimatetool.csv.tests/…/export/CSVExporterTests.java` (rows, delimiters, Excel fixes)
  - `tests/com.archimatetool.editor.tests/…/ui/textrender/*` (label expressions)
  - `MarkdownConverterTests`, `StringUtilsTests`
  - `LegendOptionsTests`, `FeatureOptionsTests` (how options are encoded in a feature string)
- **Structure only:**
  - `XMLModelExporterTests`: validates against the XSD, asserts nothing about content.
  - `XMLModelImporterTests.testImportValid`: export, import, then the integrity check.
  - `HTMLReportExporterTests`: counts files per folder.
  - The Jasper, SVG and PDF tests: the file exists or is larger than 100 bytes.
  - `ArchiveManagerTests`, `MetadataTests`: save and load.
- **Numbers tied to fixtures:**
  - `ValidatorTests`: Archisurance has 120 elements, 176 relationships and 17 views.
  - `SelectAllActionTests`: 47 edit parts.
  - `DiagramImageFactoryTests`: one view of `testmodel1` has extents (12, 24, 587, 323).

No test compares a produced file with an expected file.

## 5. What the model tests pin down

- **IDs:** `id-` plus 32 hex characters; new IDs across a whole tree.
- **Defaults:** empty strings for name, documentation, purpose and version; bounds 0, 0, -1, -1; alpha 255; line width 1; centred text (left for note, group and sticky); the bendpoint router.
- **Containment:** nine default folders in a fixed order; the default folder per type; only user folders can be deleted.
- **Relationships:** the bookkeeping of connect, disconnect and reconnect; relationship-to-relationship rules; six junction cases.
- **Copy:** a new object with a new ID; a copied relationship has no ends.
- Also: profiles, the features list, viewpoints.

The validity matrix is only spot-checked; `relationships.xml` is the real specification.

Densest classes:

- `tests/com.archimatetool.model.tests/…/model/impl/FeaturesEListTests.java` (41)
- `…/model/util/ArchimateModelUtilsTests.java` (35)
- `…/model/impl/DiagramModelObjectTests.java` (24), `DiagramModelConnectionTests.java` (23), `ArchimateModelTests.java` (19)
- `…/model/util/RelationshipsMatrixTests.java` (10)
- `tests/com.archimatetool.editor.tests/…/editor/model/ModelCheckerTests.java` (15), `DiagramModelUtilsTests.java` (15)
- `…/editor/views/tree/commands/DeleteCommandHandlerTests.java` (11)
- `…/editor/diagram/actions/CopySnapshotTests.java` (9)

## 6. Gaps

- **Drawing:** the 104 figure classes are tested for passing properties through, never for what they draw. There are no connection-figure tests.
- **Routing and anchors:** the routers are Draw2D's and not in this repo; `OrthogonalAnchor` and `LineConnectionAnchor` are untested.
- **Thin UI coverage** (main classes / test classes): property sections 68 / 1, preferences 18 / 0, tree 45 / 4, diagram commands 37 / 2, actions 42 / 2, policies 19 / 2.
- **No tests at all:** the canvas model, templates (31 classes), widgets, browser.
- **Serialisation:** nothing asserts the content of a saved `.archimate`, of an exchange export, or the loading of an old model.

The Swift project needs its own tests in exactly the places where parity matters most: the saved file and the drawing.

## 7. Using the Java app as the oracle

The Java command line (see [plug-ins-and-cli.md](plug-ins-and-cli.md) §3) can produce reference output for any model:

1. **Canonical save:** `--loadModel X --saveModel Y` gives Java's own serialisation of X. Swift's load-and-save is compared with it byte for byte. The load runs the compatibility handlers, so the 2.6.0 model from `test.zip` gives a first old-format reference.
2. **CSV:** `--csv.export`; the exporter sorts by type, then name.
3. **Exchange XML:** `--xmlexchange.export`, plus validation against the shipped XSDs.
4. **Pictures:** `--html.createReport` writes `<modelId>/images/<viewId>.png` for every view, and the view pages hold each element's absolute bounds in the image map. The five templates already contain a Java-rendered thumbnail.
5. **Matrix:** load `relationships.xml` in Swift and compare a full source-by-target dump.
6. **Smoke counts:** the fixture numbers in §4.

The command line needs a display, so the oracle runs on a Mac with the Java app installed, not on a headless server. The released Archi app bundles its own Java, so reference output does not need a Java toolchain; building upstream from source does (Java 25 and Maven 3.9).
