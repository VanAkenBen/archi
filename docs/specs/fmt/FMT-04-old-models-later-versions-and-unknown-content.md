# FMT-04 Old models, later versions and unknown content

Milestone: M1 · Depends on: FMT-02 · Introduces: Rename table for old types; the five repairs; version check; unknown content kept through a save

## 1. Goal

Any `.archimate` file the Java app opens, this app opens with the same result. A file from an older version of Archi uses type names that no longer exist and leaves things out that are now required; the Java app renames and repairs while loading, and this spec does the same, so that saving gives the Java app's bytes. A file from a later version is read as far as it can be, the caller is told, and what the app does not know in it is kept and written back instead of being lost (P10). With this spec the whole corpus loads and saves.

## 2. Click-through test

1. Run `scripts/reference.sh --model old-names` and `--model old-opacity`, then `git status`: no change under `native/Reference/`.
2. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateIOTests`. It passes.
3. The parity test read and saved the 21 old Archisurance models, `Archisurance-01-2011-02-06` (version 1.2.0) to `Archisurance-21-2016-11-01` (4.0.0), and each result is byte for byte its `saved.archimate`.
4. The test of `compatibility_test1` (version 10.0.0) reports a later version and two unknown elements, and its saved file still holds `<something>bogus element</something>`.

## 3. Data model

- In `ArchimateIO`: the table of old names; the five repairs; the version to write, `5.0.0`, and the comparison of two version texts.
- `LoadReport` (FMT-01) gains: whether the file's version is later than 5.0.0.
- Every object the reader builds can carry unknown content: attributes as name and value in the order read, and child elements, each with its name, attributes, text and children. This goes for bounds, a bendpoint, a property and a feature too. A copy (MDL-03) does not carry it.
- A small table of default sizes for the first repair. RND-03 introduces the defaults per type and can take it over.
- Two small corpus models, written by hand, for what the 21 old models do not hold: `old-names.archimate` (version 2.6.0) and `old-opacity.archimate` (version 4.0.1).

## 4. Java reference

- `com.archimatetool.model/src/com/archimatetool/model/util/ConverterExtendedMetadata.java`: the renames.
- `com.archimatetool.model/src/com/archimatetool/model/ModelVersion.java`: the version and its history.
- In `com.archimatetool.editor/src/com/archimatetool/editor/model/compatibility/`: `ModelCompatibility.java`, and `handlers/FixDefaultSizesHandler.java`, `handlers/Archimate2To3Handler.java`, `handlers/DefaultTextAlignmentHandler.java`, `handlers/OutlineOpacityHandler.java`, `handlers/Archimate32Handler.java`.
- `com.archimatetool.editor/plugin.xml`: the order the five handlers are registered in.
- `com.archimatetool.editor/src/com/archimatetool/editor/utils/StringUtils.java`: `compareVersionNumbers`.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/EditorModelManager.java`: `loadModel` asks about a later version and about unknown content; `load`, which the command line uses, asks nothing.
- The default sizes are in `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/` (`IGraphicalObjectUIProvider.java`, `diagram/GroupUIProvider.java`, `diagram/NoteUIProvider.java`, `diagram/DiagramModelReferenceUIProvider.java`, `elements/JunctionUIProvider.java`, `sketch/SketchStickyUIProvider.java`, `sketch/SketchActorUIProvider.java`) and `com.archimatetool.canvas/src/com/archimatetool/canvas/factory/` (`CanvasBlockUIProvider.java`, `CanvasStickyUIProvider.java`).

What must match:

- **Old names,** in a file of any version: `UsedByRelationship` → `ServingRelationship`; `RealisationRelationship` → `RealizationRelationship`; `SpecialisationRelationship` → `SpecializationRelationship`; `CommunicationPath` → `Path`; `Network` → `CommunicationNetwork`; `InfrastructureInterface`, `InfrastructureFunction`, `InfrastructureService` → `TechnologyInterface`, `TechnologyFunction`, `TechnologyService`; `BusinessActivity` → `BusinessProcess`; `DiagramModel` → `ArchimateDiagramModel`; `AndJunction` and `OrJunction` → `Junction`. The Java app sets no junction type, so an old or-junction comes out as an and-junction. On an ArchiMate connection the attribute `relationship` is read as `archimateRelationship`.
- **Comparing versions.** One to three numbers with dots between, as major × 65,536 + minor × 256 + patch. An empty text, a part that is no number, or more than three parts counts as 0, so such a file gets every repair.
- **The repairs** run after reading, in this order, each on the version the file states. Then the missing top-level folders are added (FMT-01).
  1. **Sizes,** below 3.0.0. For every diagram object except an image: when width or height is -1, both are set. Without children: the default size. With children: for each child its x plus its width plus 10, and its y plus its height plus 10, where a child without a size is first given one by this same rule; the largest of these, and at least the default size. Default sizes: an ArchiMate object 120 × 55, but a junction 15 × 15; a group 400 × 140; a note 185 × 80; a view reference 120 × 55; a sketch sticky 135 × 70; an actor 75 × 100; a canvas block 200 × 200; a canvas sticky 75 × 63.
  2. **ArchiMate 2 to 3,** below 4.0.0. The missing top-level folders are added first. Then, by the name of a top-level folder: the contents of `Connectors` move to the end of the Other folder and the folder goes; `Technology` is renamed `Technology & Physical`; the contents of `Derived Relations` move to the end of the Relations folder and the folder goes. Then, in the Business folder and below it, sub-folders before a folder's own elements: a Location moves to the end of the Other folder, a Meaning or a Value to the end of the Motivation folder.
  3. **Text alignment,** below 4.4.0. A group, and an ArchiMate object whose element is a Grouping: centre becomes left.
  4. **Outline opacity,** for version 4.0.1 or 4.4.0 exactly. Every diagram object gets its `alpha` as its `lineAlpha`.
  5. **ArchiMate 3.2 figures,** below 5.0.0. For every ArchiMate object in the Views folder whose element is a Grouping, BusinessObject, Contract, Representation, Product, DataObject, Meaning, Value, Deliverable, ApplicationComponent, Artifact, Device or Node, the figure `type` changes from 0 to 1 and from 1 to 0.
- **In the corpus** this shows as: `text` gone from connections (models 01 to 05); `type="connectors"` on a folder read as a user folder; the missing folders, such as `Strategy` and `Other`, added with new ids; 14 bounds without a size given one in the models of version 2.2.0 and 2.6.0 that have them, and left as they are in the two models of version 4.0.0; `textAlignment="1"` on 12 or 15 groups; `type="1"` on 65 or 66 objects in every model.
- **A later version.** The file loads. The report says its version is later than 5.0.0. Saving writes `5.0.0`, as the Java app does: `model_zipped` states 5.8.0 and its `saved.archimate` 5.0.0. Assumed: also when the saved file keeps unknown content of that later version (P3: the version stays 5.0.0).

Different on purpose:

- **Unknown content is kept (P10).** The Java app drops an attribute or element it does not know and tells the user. Here it stays on the object it was found on and is written back: unknown attributes after the known ones, unknown elements after the known ones, both in the order read and with the layout and escapes of FMT-02. A namespace declared on the root that the app does not know is kept too. The position cannot match a Java version we do not know; the Java app reads attributes and elements in any order.
- Assumed: this holds for a file that states version 5.0.0 or later. In an older file the unknown content is dropped as the Java app drops it. An older file can only hold what a past version wrote and the current one has retired, such as `text` on a connection, and P3 asks for the Java app's bytes there: five corpus models depend on it.
- So `compatibility_test1` is the one corpus model whose saved file differs from the Java app's: the two unknown elements stay, after the nine folders.
- Asking the user is not here. `LoadReport` carries the later version and the warnings; APP-01 asks on opening and EDT-01 before saving (P10). The command-line tool asks nothing, like the Java one.
- Repair 5 walks the Views folder. A file of version 4.x without one makes the Java app fail; here the step is skipped.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

Reads every model version from 1.0.0 on, and later ones as far as the app knows them. Writes version 5.0.0 only. An old model saved here is the file the Java app would have saved, so it opens there as a current model with nothing to repair. A file of version 5.0.0 or later keeps what this app does not know, so a setting a later Java app added is still there when the file goes back.

## 8. Localization

None: the questions to the user are APP-01's and EDT-01's.

## 9. Tests

- L1 Unit, in `ArchimateIOTests`, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`:
  - `model/compatibility/ModelCompatibilityTests.java`: `isLaterModelVersion_IsLater`, `isLaterModelVersion_IsNotLater`.
  - `model/compatibility/handlers/FixDefaultSizesHandlerTests.java` (five methods), `model/compatibility/handlers/ArchiMate2To3HandlerTests.java`, `model/compatibility/handlers/OutlineOpacityHandlerTests.java`.
  - `utils/StringUtilsTests.java`: the cases of `compareVersionNumbers`.
- New: each old name; each repair just below and at its version; an unknown attribute and an unknown element on a concept, on a diagram object and on bounds, in a file of version 5.0.0 (kept, written back) and of 4.0.0 (dropped).
- L2 Parity, against `native/Reference/5.12.1/<model>/saved.archimate`, with the id replacement of FMT-02:
  - The 21 old Archisurance models, `old-names` and `old-opacity`: byte for byte.
  - `compatibility_test1`: our bytes without the two kept lines are the reference bytes.
  - With FMT-02 and FMT-03 that is every model of the corpus the Java app loads.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
