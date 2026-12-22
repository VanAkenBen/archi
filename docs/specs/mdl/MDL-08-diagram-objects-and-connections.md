# MDL-08 Diagram objects and connections

Milestone: M1 · Depends on: MDL-02 · Introduces: Diagram object, group, note, image, view reference; connection, bendpoint, bounds; the bookkeeping of connections and of the diagram components that show a concept

## 1. Goal

The model can hold what is on an ArchiMate view: the objects, which can sit inside each other, and the connections between them, with bendpoints and bounds. Two kinds of list tie these to the rest and are kept up to date the way the Java model keeps them: which connections start and end at an object, and which objects and connections on views show a given element or relationship. With MDL-02 this is everything a file stores of an ArchiMate view except properties and features (MDL-05). The classes keep their Java names.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. The tests named after connect, disconnect and reconnect of a connection passed, for a plain connection and for an ArchiMate connection.
3. The test that takes an ArchiMate object out of its view and puts it back passed: the element lists no object in between and one afterwards.
4. The test of a new diagram object passed: it has no bounds, and new bounds are 0, 0, -1, -1.

## 3. Data model

In the `ArchimateModel` target.

- `DiagramModelComponent`, a `ModelObject`: the base of what is on a view. Its view is found through the parents.
- `Connectable`: the base of objects and connections. `sourceConnections` (it owns these) and `targetConnections` (a stored list of references).
- `DiagramModelObject`: `bounds` (nothing until set), `font`, `fontColor`, `lineWidth` (1), `lineColor`, `textAlignment` (2), `fillColor`, `alpha` (255).
- `DiagramModelArchimateObject`: `archimateElement`, `type` (0, which of an element's two figures), `textPosition` (0), `imagePath`, `imagePosition` (2), `children`.
- `DiagramModelGroup`: `documentation` (""), `textPosition` (0), `borderType` (0), `imagePath`, `imagePosition` (2), `children`.
- `DiagramModelNote`: `content` (""), `textPosition` (0), `borderType` (0), `imagePath`, `imagePosition` (2).
- `DiagramModelImage`: `borderColor`, `imagePath`, `documentation` ("").
- `DiagramModelReference`: `referencedModel` (a view), `textPosition` (0), `imagePath`, `imagePosition` (2).
- `DiagramModelConnection`: `source`, `target`, `bendpoints`, `font`, `fontColor`, `lineWidth` (1), `lineColor`, `textAlignment` (2), `textPosition` (1), `type` (0), `documentation` ("").
- `DiagramModelArchimateConnection` adds `archimateRelationship`.
- `DiagramModelBendpoint`: `startX`, `startY`, `endX`, `endY` (all 0). `Bounds`: `x`, `y` (0), `width`, `height` (-1). Both are values.
- `DiagramModel` (MDL-02) gains `children`. `Concept` gains the list of diagram components that show it.

Two rules for the fields, both needed for FMT-02:

- A font, a colour and an image path are optional text, kept exactly as read. No value and empty text are two different things: the Java app writes `fillColor=""` for the second and nothing for the first. A font string that SWT would refuse is kept too; `FontString` (FND-03) is made from it when it is drawn.
- The coded fields follow MDL-02's rule: the whole number as stored, with named constants; a number that is no known code is kept.

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore`: fields and defaults.
- In `com.archimatetool.model/src/com/archimatetool/model/`:
  - `impl/DiagramModelComponent.java`, `impl/Connectable.java`, `impl/DiagramModelObject.java`.
  - `impl/DiagramModelArchimateObject.java`, `impl/DiagramModelGroup.java`, `impl/DiagramModelNote.java`, `impl/DiagramModelImage.java`, `impl/DiagramModelReference.java`.
  - `impl/DiagramModelConnection.java`, `impl/DiagramModelArchimateConnection.java`: connect, disconnect, reconnect.
  - `impl/ArchimateElement.java`, `impl/ArchimateRelationship.java`: the lists of components that show a concept.
  - `impl/Bounds.java`, `impl/DiagramModelBendpoint.java`, `impl/ArchimateFactory.java` (`createBounds` with four numbers).
  - The codes are constants on `IDiagramModelConnection.java`, `IDiagramModelGroup.java`, `IDiagramModelNote.java`, `IIconic.java`, `ITextAlignment.java`, `ITextPosition.java`.

What must match:

- **Children.** A view, an ArchiMate object and a group hold an ordered list of diagram objects of any kind. A note, an image and a view reference hold none. The view of a component is the view at the top of its parents, and nothing for a component that is on no view.
- **Bounds.** A new diagram object has no bounds. New bounds are x 0, y 0, width -1, height -1; -1 stands for "not set". An object's x and y are counted from its parent's top left corner. An object read from a file without bounds keeps none (FMT-02 then writes none).
- **Bendpoints.** `startX` and `startY` are the bendpoint's distance from the centre of the connection's source, `endX` and `endY` its distance from the centre of the target (MDL-03 does the arithmetic). A connection keeps them in order.
- **Name of an ArchiMate object or connection** is the name of its element or relationship; setting it sets that name. Without a concept the name set is lost. A view reference has the name of the view it points to, or "" without one, and setting it renames that view. The other classes have a name of their own.
- **Which components show a concept.** An element lists the ArchiMate objects that point to it, a relationship the ArchiMate connections. Pointing to another concept moves the entry; pointing to none removes it. Taking a component out of its parent removes the entry and putting it back restores it. The list a caller gets holds only components that are inside a model, because removing a whole view or a parent further up leaves the entries in place. Two objects on one view can show the same element, and both are listed.
- **Connecting.** `connect(source, target)` refuses a missing end and does nothing if both ends are the ones it has. Otherwise it disconnects, sets the ends and reconnects. `reconnect` adds the connection to the source's `sourceConnections`, which makes the source its parent, and to the target's `targetConnections`; `disconnect` removes it from both and keeps the ends. Both do nothing while an end is missing. A connection from an object to itself is in both of that object's lists. A connection can start or end at a connection.
- **Adding a connection to an end** directly (`addConnection`) refuses a missing connection. The connection goes into the end's `sourceConnections` when the end is its source, into `targetConnections` when it is its target, and into both when it is both. Removing is the mirror.
- **ArchiMate connection.** `connect` refuses an end that is not an ArchiMate object or ArchiMate connection. `reconnect` also sets the relationship's source and target to the concepts of the two ends.
- **Adding and removing the concept.** An ArchiMate object or connection can put its concept into a folder, the default folder when none is given, and refuses when the concept already has a parent; a relationship is reconnected after it (MDL-02). Removing takes the concept out of its folder; a relationship is disconnected first.
- **Only an element or only a relationship.** Giving an ArchiMate object a relationship as its concept, or an ArchiMate connection an element, is refused.
- **`targetConnections` is stored, not worked out.** A file lists it, and the list is written back in that order (FMT-02).
- **Codes.** Text alignment: left 1, centre 2, right 4. Text position of an object: top 0, centre 1, bottom 2. Text position of a connection: source 0, middle 1, target 2. Group border: tabbed 0, rectangle 1. Note border: dog-ear 0, rectangle 1, none 2. Image position: 0 to 8 from top left to bottom right, row by row, and fill 9. Connection `type` is bit flags: filled target arrow 1, dashed 2, dotted 4, filled source arrow 8, hollow target arrow 16, hollow source arrow 32, line target arrow 64, line source arrow 128.
- **Text alignment** is centre for every class. A note and a group are left-aligned because the code that creates them says so, not the model.
- **A connection's text position** defaults to 1, middle. The ecore file says nothing; the Java class sets it by hand.

Different on purpose:

- `Bounds` and `DiagramModelBendpoint` are values here and objects in Java. Changing a bounds field replaces the object's bounds; nothing in a file depends on it.
- Properties and the values kept as features, such as line alpha and gradient, are added in MDL-05, copying and change events in MDL-03, the sketch and canvas classes in MDL-06.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

None: no file is read or written. FMT-01 and FMT-02 depend on the two field rules in section 3, on bounds that can be absent, and on `targetConnections` being stored.

## 8. Localization

None.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/impl/`:
  - `DiagramModelComponentTests.java`: `testGetID`, `testGetName`. `ArchimateDiagramModelTests.java`: `testGetChildren`.
  - `DiagramModelObjectTests.java`: bounds, the two connection lists, fill, font, alpha, line, alignment, `testAddConnection`, `testRemoveConnection` and their two tests of a missing connection.
  - `DiagramModelArchimateObjectTests.java`: children, name, element, `testSetArchimateConceptThrowsException`, figure type, `testAddArchimateElementToModel_AlreadyHasParent`, `testAdd_Remove_ArchimateElementToModel`.
  - `DiagramModelGroupTests.java`, `DiagramModelNoteTests.java`, `DiagramModelImageTests.java`, `DiagramModelReferenceTests.java`.
  - `DiagramModelConnectionTests.java`: `testConnect`, `testConnectNull`, `testDisconnect`, `testReconnect`, bendpoints, source, target, text position, type.
  - `DiagramModelArchimateConnectionTests.java`: `testConnect_WrongTypes`, `testConnect`, `testReconnect`, the relationship, and the two tests of adding and removing it.
  - `DiagramModelBendpointTests.java`, `BoundsTests.java`, and `createBounds_WithParamaters` of `ArchimateFactoryTests.java`.
  - `DiagramModelExtraTests.java`: the entries that come back when a component is put back.
  - Left for later: the `testGetCopy` methods (MDL-03), and the tests of properties, of a note as legend and of values kept as features (MDL-05).
- New: an empty colour differs from no colour; an unknown code is kept; a connection from an object to itself; a connection that ends at a connection.
- No L2.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
