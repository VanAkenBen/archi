# MDL-03 Change events, copy and lookups

Milestone: M1 · Depends on: MDL-08 · Introduces: Change events; copy with new ids; id index; model and diagram utilities

## 1. Goal

The model tells its listeners what changed, can copy its objects the way the Java app copies them, finds an object by its id, and has the small helper functions the Java app keeps in two utility classes. The reader (FMT-01) needs the id index, the canvas and the tree need the events, and editing needs copy and the helpers. Change events replace the notifications EMF sends for free in the Java app.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. The tests named after copy passed for a concept, a relationship, a view, an ArchiMate object, a group and a connection.
3. The test that renames an element inside a model received one change, with the element, the field `name`, the old name and the new name. The same rename on an element outside a model received none.

## 3. Data model

In the `ArchimateModel` target.

- `ModelChange`: what happened to one object. The object, the field, and one of: set (old and new value), added (the object added and its position), removed (the object removed and its position), moved (from and to).
- `Model` gains listeners: add one, remove one. A listener gets every `ModelChange` of every object inside that model.
- Concepts, views and everything on a view gain `copy()`. A model and a folder have none, as in Java.
- `Model` gains `object(withID:)`, backed by an index from id to object.
- Free functions for the helpers in section 4; no new types.

## 4. Java reference

- In `com.archimatetool.model/src/com/archimatetool/model/`:
  - `impl/ArchimateModel.java`: `addModelContentListener`, `removeModelContentListener`.
  - `util/IModelContentListener.java`, `util/LightweightAdapter.java`, `util/LightweightEContentAdapter.java`.
  - `getCopy` in `impl/ArchimateConcept.java`, `impl/ArchimateRelationship.java`, `impl/DiagramModel.java`, `impl/DiagramModelComponent.java`, `impl/DiagramModelObject.java`, `impl/DiagramModelArchimateObject.java`, `impl/DiagramModelGroup.java`, `impl/DiagramModelConnection.java`, `impl/DiagramModelArchimateConnection.java`, `impl/Bounds.java`, `impl/DiagramModelBendpoint.java`.
  - `util/UUIDFactory.java`: `generateNewIDs`.
  - `util/ArchimateModelUtils.java`: the lookups and folder paths.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/DiagramModelUtils.java`: the diagram helpers.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/IEditorModelManager.java`: how the editor passes model changes on (`PROPERTY_ECORE_EVENT`).

What must match:

- **Events.** A listener on a model hears every change of every object in it, however deep: a field set, an object added to or removed from a list, an object moved inside a list. Setting a relationship's source or target sends a set for that field; the lists of MDL-02 and MDL-08 that are kept up to date behind it send nothing. An object outside a model reaches no listener.
- **Copy** gives a new object with a new id and the same field values. What it leaves out:
  - A relationship: no source and no target.
  - A view: no children.
  - A diagram object: no connections, neither starting nor ending at it. An ArchiMate object and a group also lose their children.
  - An ArchiMate object: its element is copied too. The copied element has a new id and is in no folder.
  - A connection: no source, no target, and no connections starting or ending at it. Its bendpoints are copied. An ArchiMate connection also gets a copy of its relationship, without ends.
  - A view reference keeps pointing to the same view.
  - Bounds and bendpoints are plain copies.
- **New ids for a tree.** `generateNewIDs` gives a new id to an object and to everything inside it that has one.
- **Lookup by id** (`getObjectByID`, `getObjectIDMap`): the model itself counts. When two objects share an id, the lookup gives the first in the order of the file.
- **Model helpers** (`ArchimateModelUtils`): the folders above an object, top first, with or without the top-level folder, and the same as text with a separator after each name (`Processes/Claims/`); sorting a list of types into the order of a given list.
- **Diagram helpers** (`DiagramModelUtils`):
  - The views a concept is shown on, and whether it is shown on any. Both give nothing for a concept outside a model.
  - The ArchiMate objects of an element and the ArchiMate connections of a relationship on one view, found by walking the view.
  - The view references to a view inside a container, however deep, and whether any view of the model refers to a view.
  - Whether an ArchiMate connection for a relationship runs from one given end to another.
  - `getAncestorContainer`: of the objects above a diagram object, the one directly on the view. For an object that is itself directly on a view it is the view, and for one without a parent nothing.
  - `hasExistingConnectionType`: looks at the first ArchiMate connection from the source to the target, and says whether it has that type.
  - `hasCycle`: whether the target is reached by following the connections that end at the source backwards.
  - Absolute bounds: an object's x and y plus those of every diagram object above it; width and height as they are. Relative bounds: the opposite, for a given parent.
  - Absolute bendpoint positions. For bendpoint i of n, counting from 1, the weight is i / (n + 1). x is (centre x of the source + `startX`) × (1 − weight) + (centre x of the target + `endX`) × weight, cut to a whole number; y the same. A centre is absolute x + width / 2 in whole numbers. The list is empty when either end is a connection.
  - A bendpoint from an absolute position: `startX` is x − centre x of the source, `endX` is x − centre x of the target; y the same. Nothing when either end is a connection.
  - Whether one bounds lies inside another, edges included.

Different on purpose:

- EMF sends its notifications to listeners on single objects and on whole models, and tells adding one object from adding several. Here listeners are on the model only and several objects give one change each. Simpler, and enough for the tree and the canvas.
- A set to the value a field already has sends nothing.
- `Model.object(withID:)` uses an index instead of walking the model every time. The index is built on first use and thrown away when an object enters or leaves the model.
- Not here: `isNestedConnectionTypeRelationship` and `shouldBeHiddenConnection` read the Java app's preferences and belong to RND-15. The functions of `ArchimateModelUtils` that need the validity matrix are in MDL-04, its profile helpers in MDL-05. The editor's signals for the start and the end of a batch of changes wait until a spec needs them.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

None: no file is read or written. FMT-01 resolves the references in a file through the lookup by id.

## 8. Localization

None.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over:
  - From `tests/com.archimatetool.model.tests/src/com/archimatetool/model/`: the `testGetCopy` methods of `impl/ArchimateConceptTests.java`, `impl/AllArchimateRelationshipTypeTests.java` (`testGetCopy_SourceAndTargetComponentsAreNull`), `impl/DiagramModelTests.java`, `impl/DiagramModelComponentTests.java`, `impl/DiagramModelObjectTests.java`, `impl/DiagramModelArchimateObjectTests.java`, `impl/DiagramModelConnectionTests.java`, `impl/DiagramModelArchimateConnectionTests.java`.
  - `util/UUIDFactoryTests.java`: `generateNewID`, `generateNewIDs`.
  - `util/ArchimateModelUtilsTests.java`: `testGetObjectByID`, `testGetObjectIDMap`, `testGetParentFolderHierarchy`, `testSortClasses_BusinessClasses`, `testSortClasses_Mixed`.
  - `impl/ArchimateModelTests.java`: `addModelContentListener`, `removeModelContentListener`.
  - `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/DiagramModelUtilsTests.java`: its 15 methods. The ones that look things up in `Archisurance.archimate` are written in FMT-01, when the file can be read.
- New: one change per kind (set, added, removed, moved) for a folder, an element, a view and a connection; the bendpoint arithmetic with two bendpoints between two nested objects; the index after an object is added and after it is removed.
- No L2.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
