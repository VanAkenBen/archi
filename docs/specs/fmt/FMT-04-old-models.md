# FMT-04 Old models

Milestone: M1 · Depends on: FMT-02 · Introduces: Rename table for old types; version comparison; the five repairs

## 1. Goal

A file from an older version of Archi opens with the same result as in the Java app. Such a file uses type names that no longer exist and leaves things out that are now required. The Java app renames while it reads and repairs right after, and this spec does the same, so that saving an old model gives the Java app's bytes. With this spec the 21 old Archisurance models of the corpus, from model version 1.2.0 to 4.0.0, load and save. Files of a later version than the app knows are FMT-05.

## 2. Click-through test

1. Run `scripts/reference.sh --model old-names` and `--model old-opacity`, then `git status`: no change under `native/Reference/`.
2. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateIOTests`. It passes.
3. The parity test read and saved the 21 old Archisurance models, `Archisurance-01-2011-02-06` (version 1.2.0) to `Archisurance-21-2016-11-01` (4.0.0), and each result is byte for byte its `saved.archimate`.
4. The same test covered `old-names` and `old-opacity`.

## 3. Data model

- In `ArchimateIO`: the table of old names; the comparison of two version texts; the five repairs.
- A small table of default sizes for the first repair. RND-03 introduces the defaults per type and can take it over.
- Two small corpus models, written by hand, for what the 21 old models do not hold:
  - `old-names.archimate` (version 2.6.0): the six old names of section 4 that no corpus model uses, and an object without a size of every kind the first repair knows, some of them inside each other.
  - `old-opacity.archimate` (version 4.0.1): objects with an `alpha` below 255, for the fourth repair.

## 4. Java reference

- `com.archimatetool.model/src/com/archimatetool/model/util/ConverterExtendedMetadata.java`: the renames.
- `com.archimatetool.model/src/com/archimatetool/model/ModelVersion.java`: the history of the model version, which says what each repair is for.
- In `com.archimatetool.editor/src/com/archimatetool/editor/model/compatibility/`: `ModelCompatibility.java` (`fixCompatibility`), and `handlers/FixDefaultSizesHandler.java`, `handlers/Archimate2To3Handler.java`, `handlers/DefaultTextAlignmentHandler.java`, `handlers/OutlineOpacityHandler.java`, `handlers/Archimate32Handler.java`.
- `com.archimatetool.editor/plugin.xml`: the order the five handlers are registered in.
- `com.archimatetool.editor/src/com/archimatetool/editor/utils/StringUtils.java`: `compareVersionNumbers`.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/EditorModelManager.java`, `load`: read, then repair, then add the missing folders.
- The default sizes are in `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/` (`IGraphicalObjectUIProvider.java`, `diagram/GroupUIProvider.java`, `diagram/NoteUIProvider.java`, `diagram/DiagramModelReferenceUIProvider.java`, `elements/JunctionUIProvider.java`, `sketch/SketchStickyUIProvider.java`, `sketch/SketchActorUIProvider.java`) and `com.archimatetool.canvas/src/com/archimatetool/canvas/factory/` (`CanvasBlockUIProvider.java`, `CanvasStickyUIProvider.java`).

What must match:

- **Old names,** in a file of any version: `UsedByRelationship` → `ServingRelationship`; `RealisationRelationship` → `RealizationRelationship`; `SpecialisationRelationship` → `SpecializationRelationship`; `CommunicationPath` → `Path`; `Network` → `CommunicationNetwork`; `InfrastructureInterface`, `InfrastructureFunction`, `InfrastructureService` → `TechnologyInterface`, `TechnologyFunction`, `TechnologyService`; `BusinessActivity` → `BusinessProcess`; `DiagramModel` → `ArchimateDiagramModel`; `AndJunction` and `OrJunction` → `Junction`. The Java app sets no junction type, so an old or-junction comes out as an and-junction. On an ArchiMate connection the attribute `relationship` is read as `archimateRelationship`.
- **Comparing versions.** One to three numbers with dots between, as major × 65,536 + minor × 256 + patch. An empty text, a part that is no number, or more than three parts counts as 0, so such a file gets every repair.
- **The repairs** run after reading, in this order, each on the version the file states. Then the missing top-level folders are added (FMT-01).
  1. **Sizes,** below 3.0.0. For every diagram object except an image: when width or height is -1, both are set. Without children: the default size. With children: for each child its x plus its width plus 10, and its y plus its height plus 10, where a child without a size is first given one by this same rule; the largest of these, and at least the default size. Default sizes: an ArchiMate object 120 × 55, but a junction 15 × 15; a group 400 × 140; a note 185 × 80; a view reference 120 × 55; a sketch sticky 135 × 70; an actor 75 × 100; a canvas block 200 × 200; a canvas sticky 75 × 63.
  2. **ArchiMate 2 to 3,** below 4.0.0. The missing top-level folders are added first. Then, by the name of a top-level folder: the contents of `Connectors` move to the end of the Other folder and the folder goes; `Technology` is renamed `Technology & Physical`; the contents of `Derived Relations` move to the end of the Relations folder and the folder goes. Then, in the Business folder and below it, sub-folders before a folder's own elements: a Location moves to the end of the Other folder, a Meaning or a Value to the end of the Motivation folder.
  3. **Text alignment,** below 4.4.0. A group, and an ArchiMate object whose element is a Grouping: centre becomes left.
  4. **Outline opacity,** for version 4.0.1 or 4.4.0 exactly. Every diagram object gets its `alpha` as its `lineAlpha` (MDL-05).
  5. **ArchiMate 3.2 figures,** below 5.0.0. For every ArchiMate object in the Views folder whose element is a Grouping, BusinessObject, Contract, Representation, Product, DataObject, Meaning, Value, Deliverable, ApplicationComponent, Artifact, Device or Node, the figure `type` changes from 0 to 1 and from 1 to 0.
- **In the corpus** this shows as: the missing folders, such as `Strategy` and `Other`, added with new ids; 14 bounds without a size given one in the models of version 2.2.0 and 2.6.0 that have them, and left as they are in the two models of version 4.0.0; `textAlignment="1"` on 12 or 15 groups; `type="1"` on 65 or 66 objects in every model.
- **Two things FMT-01 already does** show in the same models: `type="connectors"` on a folder, which is no folder type, gives a user folder; and `text` on a connection, an attribute that was retired long ago, is skipped (models 01 to 05). FMT-05 keeps the second that way for files older than 5.0.0.

Different on purpose:

- Repair 1 reads an object's bounds. An object without bounds (MDL-08) makes the Java app fail; here it is left alone.
- Repair 5 walks the Views folder. A file of version 4.x without one makes the Java app fail; here the step is skipped.
- The Java app finds its five repairs through an extension point, so a plug-in can add one. Here they are a fixed list (P7).

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

Reads every model version from 1.0.0 on. Writes version 5.0.0 only (FMT-02). An old model saved here is the file the Java app would have saved, so it opens there as a current model with nothing left to repair. Renaming and repairing change the model only in memory; the old file is untouched until the user saves over it.

## 8. Localization

None.

## 9. Tests

- L1 Unit, in `ArchimateIOTests`, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`:
  - `model/compatibility/handlers/FixDefaultSizesHandlerTests.java` (five methods), `model/compatibility/handlers/ArchiMate2To3HandlerTests.java`, `model/compatibility/handlers/OutlineOpacityHandlerTests.java`.
  - `utils/StringUtilsTests.java`: the cases of `compareVersionNumbers`.
- New: each old name; each repair just below and at its version; a version text that counts as 0; an object without bounds and a model without a Views folder pass through unharmed.
- L2 Parity, against `native/Reference/5.12.1/<model>/saved.archimate`, with the id replacement of FMT-02: the 21 old Archisurance models, `old-names` and `old-opacity`, byte for byte.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
