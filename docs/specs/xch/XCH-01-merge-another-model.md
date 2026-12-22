# XCH-01 Merge another model

Milestone: M5 · Depends on: EDT-01 · Introduces: model merge with its update rules

## 1. Goal

The content of another `.archimate` file is brought into the open model. What the model lacks is added; what it already has is left alone or, on request, replaced by the other file's version. Objects are matched by id, so an update only means something between two files of the same origin. The whole merge is one step on the document's undo. CSV import (XCH-03) and the command line (CLI-02) run on the same code.

## 2. Click-through test

1. Copy `Archisurance.archimate` and `Archisurance-exchange.archimate` from `native/Reference/corpus/` to a scratch folder. Open the copy of `Archisurance`: 120 elements, 176 relationships, 17 views, no properties.
2. File > Import > Another Model…. Leave both update options off and "Show the log" on. Choose `Archisurance-exchange.archimate`.
3. The log opens. It says "Element added" for Resource and Grouping, "Relationship added" once, "View added" for New Sketch, A View and New Canvas, and "not updated" for everything else. The tree shows Resource under Strategy, Grouping under Other, and 20 views.
4. Select the business actor Archisurance: it has no properties. Select the model: no properties.
5. Edit > Undo Import Model, once. The model is as in step 1. Redo brings the merge back. Undo again.
6. Repeat step 2 with "Update existing objects and folders" on. The business actor Archisurance now has Property1, Property2 and Property3. The model still has none.
7. Undo. Repeat with "Update model information and top-level folders" on as well. The model now has Property1 and Property2.
8. Save and open the file in the Java app: it opens without a message. Do steps 2 to 7 in the Java app on a fresh copy (File > Import > Another Model Into Selected Model…): its log and its tree are the same.
9. Import a text file renamed to `.archimate`: an alert says it cannot be opened, and nothing changes.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `ModelImporter`: `update` and `updateAll` (setting `updateAll` also sets `update`). Given the imported model and the target model it returns one command for the document's undo (EDT-01) and the status messages.
- `StatusMessage`: a level (info or warning), a message and the objects it names.
- `ImportError`: thrown while the command is built, so before anything has changed.

## 4. Java reference

Checked against the baseline `04778f21a`. All in `com.archimatetool.modelimporter/src/com/archimatetool/modelimporter/`: `ModelImporter.java`, `AbstractImporter.java`, `FolderImporter.java`, `ConceptImporter.java`, `ViewImporter.java`, `ProfileImporter.java`, `DefaultObjectMatcher.java`, `StatusMessage.java`, `ImportException.java`, and for the screens `ImportModelHandler.java`, `ImportModelPage.java`, `StatusDialog.java`, `PreferenceInitializer.java`, `messages.properties`.

Behaviour that must match:

- **Order.** The imported model is walked in the order of its file. Each folder, concept, view and specialization is handled when it is met.
- **Matching.** By id. A specialization is matched by its concept type plus its name in lower case, not by id. A match of another class is an error ("Found object with same id but different class") and the import stops with nothing changed.
- **The model itself.** Only with `updateAll`: name, purpose, properties and features are replaced. Never the id, the file or the model version.
- **Top-level folders.** Matched by id, else by folder type. Changed only with `updateAll`: name, documentation, properties, features.
- **User folders.** Not found: copied with the same id. Found: changed only with `update`. A new folder, and with `update` an existing one, goes under the folder that matches its parent in the imported model (by id for a user folder, by type for a top-level one); a missing parent is an error.
- **Elements and relationships.** Not found: copied with the same id, without its specializations at first. Found with `update`: every attribute except the id (name, documentation, access type, strength, directed, junction type), and properties and features are replaced whole. Found without `update`: untouched. For a new concept, and with `update` for an existing one:
  - A relationship gets the ends that match its imported ends. An end the target lacks is imported first, and so on down.
  - It is placed in the folder that matches its imported folder: a user folder by id, else the default top-level folder for its type.
  - Its specializations become the target's specializations that match the imported ones.
- **Views.** Not found: copied with the same id. Found with `update`: attributes, properties and features are replaced. In both cases all its diagram objects and connections are replaced by copies of the imported ones with the same ids, and the view is placed in its folder as above. Found without `update`: untouched. While copying:
  - An ArchiMate object or connection points to the target's concept with the same id; none found is an error.
  - An image is copied into the target's image store and the path is set to where it landed. `imagePath` is otherwise never copied.
  - A view reference to a view of the imported model is pointed at the target's view with the same id.
  - Connections are made in two passes, so a connection can end on a connection.
- **A side effect to keep.** Connecting a copied ArchiMate connection sets its relationship's ends to the concepts at the connection's ends. So a new view can change the ends of an existing relationship even with `update` off. The log then has a warning "Relationship '…' now connects '…' to '…'", and undo puts the ends back.
- **Specializations.** Not found: added, with its image. Found with `update`: replaced, with its image. Otherwise untouched.
- **Last pass,** whenever anything was done, with or without `update`: every ArchiMate connection in the target whose source or target object no longer shows its relationship's source or target is reconnected to the first object in the same view that does. If there is none, the connection is deleted. Each case is a warning.
- **The log.** One line per folder, concept, view and specialization: added, synchronized or not updated, in the words of `messages.properties`, prefixed `[Info]` or `[Warn]`. An object is shown by its name, or by the default name of its type when it has none.
- **Undo.** One compound command named "Import Model". A merge that changes nothing adds no undo step. After the merge the integrity check runs (`ModelChecker`, our MDL-07); its errors are shown in place of the log.
- **Defaults.** Update off, update all off, show the log on. Update all can only be chosen with update on.

Different on purpose:

- "Into Selected Model" is dropped from the command's name: a window holds one model (D-7).
- The last file is not remembered and no path can be typed: the file comes from an open panel (D-11).
- The log is a standard list in a sheet, not blue and red text (D-12).
- The Java app connects the connections of a copied view in the order of a hash table keyed by object identity (`ViewImporter.createConnections`), so the order of the connections under one diagram object in the saved file changes from run to run. We connect them in the order of the imported view.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Import > Another Model…. No shortcut; the Java app has none. The Import submenu is made by whichever M5 spec is built first.
- A sheet on the document window: two checkboxes, "Update existing objects and folders" and under it "Update model information and top-level folders" (disabled and off while the first is off), a checkbox "Show the log", and the buttons Cancel and Import…. Import… opens the open panel for one `.archimate` file. The three options are remembered in the app's settings.
- A model that fails to load, or an `ImportError`, gives a standard alert with the message. The model is unchanged.
- If the integrity check finds errors after the merge, its errors are shown as EDT-01 shows them on a save.
- Otherwise, if asked for, the log: a sheet with a scrolling list of the lines, two toggles (Information, Warnings) that filter it, and the buttons Copy and Close. A toggle is disabled when the log has no line of its kind. An empty log reads "Nothing updated."

## 6. Automation

None here. CLI-02 adds `--importModel`, `--importModel.update` and `--importModel.updateAll` on `ModelImporter`.

## 7. File compatibility

- Reads the other file with the normal reader, so an archive gives its images and an old model is repaired first (FMT-01, FMT-03, FMT-04).
- Writes nothing itself. After a save the file is a normal model file. Ids come from the imported file unchanged, so the Java app sees the objects it would have after its own import.
- Assumed: unknown content that FMT-05 keeps on an imported object comes along when the object is copied; an update leaves the target's own unknown content as it is.

## 8. Localization

The menu item, the sheet, the alerts, the log's title and filters, and the log lines of `messages.properties` (added, synchronized, not updated, and the four warnings), with the object's label as a parameter.

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.modelimporter.tests/src/com/archimatetool/modelimporter/ModelImporterTests.java` (4 tests, on the corpus model `modelimporter-test`). Add: same id with another class; relationship ends imported first; a view rebuilt on update; the side effect on relationship ends; the last pass (reconnected and deleted); a specialization matched by type and lower-case name; an image copied; undo gives back a model that saves to the same bytes as before.
- **L2 Parity.** The reference output has no merge. On this spec's branch `scripts/reference.sh` gets one more step for the pair of the click-through: the Java app loads `Archisurance`, imports `Archisurance-exchange` and saves, three times (no option, `--importModel.update`, `--importModel.updateAll`). Our three saves are the same, read as XML with one allowance: the order of the `sourceConnection` elements under one diagram object and of the ids in `targetConnections` (see above).
- **L3 UI.** The flow of steps 2 to 5 on a small model, and the accessibility audit of the options sheet and of the log, in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
