# MDL-07 The integrity check

Milestone: M1 · Depends on: MDL-04, MDL-05 · Introduces: Model check that gates a save

## 1. Goal

One function walks a model and lists what is broken in its structure: an object without an id, a relationship without an end, a diagram object whose element is gone, a concept in the wrong folder, a specialization that belongs to another model. The Java app runs this check before every save from its window and refuses to save a model that fails, so that a bug in an editing command cannot end up in a file. This spec builds the check and its messages. EDT-01 puts it in front of the app's save.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. The test over the kinds of problem ran with 21 cases, one per message in section 4, each on a model that was broken on purpose.
3. A new model with one element, one relationship and one view that shows both passes the check with no message.
4. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateIOTests`. The corpus test ran the check over every model that loads; `Archisurance` passes with no message.

## 3. Data model

In the `ArchimateModel` target.

- `ModelCheck`: takes a model and gives a list of `ModelProblem`. An empty list means the model may be saved.
- `ModelProblem`: its kind, the ids of the objects involved, and a message for the user.

## 4. Java reference

- `com.archimatetool.editor/src/com/archimatetool/editor/model/ModelChecker.java`: the checks.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/messages.properties`: the messages, `ModelChecker_10` to `ModelChecker_32`.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/EditorModelManager.java`, `saveModel`: where the check gates a save.
- `com.archimatetool.editor/src/com/archimatetool/editor/ui/ArchiLabelProvider.java`, `getLabel`: the name used in the first message.

What must match. The check walks the model and every object in it. "Not in a model" means the object has no model above it (MDL-01): it was deleted or never added.

- **Ids.** The model and every object that has an id field must have one that is not empty: "No identifier set on '…'".
- **A relationship.** No source: "Relationship has missing referenced source element (id)". A source that is not in a model: "Relationship has orphaned source element (id)". The same two for the target.
- **An ArchiMate object.** No element: "Diagram Element has missing referenced ArchiMate element in 'view' (id)". An element that is not in a model: "Diagram Element has orphaned ArchiMate element in …". Only the first that applies is reported.
- **Any connection.** No source: "Diagram Connection has missing source end in …". No target: "Diagram Connection has missing target end in …".
- **An ArchiMate connection.** No relationship: "Diagram Connection has missing referenced ArchiMate relation in …". With a relationship, each of these that applies:
  - the relationship is not in a model: "… has orphaned ArchiMate relation in …";
  - its source is not in a model: "… orphaned ArchiMate source element in …"; its target: "… orphaned ArchiMate target element in …";
  - the connection starts at an ArchiMate object or connection whose concept is not the relationship's source: "Diagram connection relationship has wrong source end component in …"; the same for the target end.
- **The folder of a concept or a view.** It must be the default folder for it (MDL-01, MDL-02) or a folder below that one: "Object is in wrong folder type: 'name' (id) is in folder 'folder'". An object whose parent is not a folder is not checked here.
- **The contents of a folder.** Its elements list may hold concepts and views only: "Folder contains wrong child object (Folder: id Object: id)".
- **Specializations of a concept.** More than one profile: "Concept has more than one Specialization Profile: id". A profile that is not in this model: "Profile reference is orphaned: id". A profile whose concept type is not the concept's type: "Profile has wrong concept type: id".
- **The count.** For every concept that an ArchiMate object or connection found on the walk points to: the number found must equal the number in the concept's own list of components that show it (MDL-02). If not: "Wrong number of diagram component instances (id)".
- **Where.** The "in …" part is the view's name in single quotes and the component's id in brackets, or "(unknown)" for a component that is on no view.
- **The summary** for the user is the messages sorted as text, one per line.

Different on purpose:

- The first message names the object by its name, or by its type's name in a file when the name is empty. The Java app takes the type's display name from its user-interface classes, which the model target does not have.
- The Java app can be started with `-noModelCheck` to turn the check off. Not ported.
- `checkFolderStructure`, the nine "… Folder Missing" messages, is in the Java class but is not called. Not ported: the default folders come back by themselves (MDL-01).
- A problem also carries its kind and the ids, so the app can lead the user to the object. The Java check gives text only.

## 5. UI on macOS

None. EDT-01 shows the problems when a save is refused.

## 6. Automation

None.

## 7. File compatibility

The check reads and writes no file. It is why a file saved from the app's window can be trusted to load: a model that fails is not written. The Java app's command line saves without this check, and CLI-01 follows it there.

## 8. Localization

21 messages in the String Catalog of the `ArchimateModel` target, taken from the Java app's English texts, with the name and ids as arguments, and "(unknown)".

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/ModelCheckerTests.java`: `checkAll`, `checkModel`, `checkHasIdentifier`, `checkObjectInCorrectFolder_Element`, `checkObjectInCorrectFolder_Relationship`, `checkObjectInCorrectFolder_DiagramModel`, `checkRelationship`, `checkDiagramModelArchimateObject`, `checkDiagramModelConnection`, `checkDiagramModelArchimateConnection`, `checkFolderContainsCorrectObjects`, `checkProfiles`, `checkMultipleProfiles`. Not `checkFolderStructure` and `checkObject`. `checkAll` loads `Archisurance.archimate` and expects no problem; it is written in `ArchimateIOTests`, which can read files.
- New: the count check, on a model whose list of components is made wrong from inside the test; a clean model built in the test passes.
- L2 Parity, in `ArchimateIOTests`: every corpus model that loads is run through the check. The Java app's window would refuse to save a model that fails, so each is expected to pass. A model that does not is listed in the test with its messages, once they are checked by hand.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
