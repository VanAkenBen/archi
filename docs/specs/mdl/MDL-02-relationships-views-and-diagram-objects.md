# MDL-02 Relationships, views and diagram objects

Milestone: M1 · Depends on: MDL-01 · Introduces: Relationship with its 11 types; View (ArchiMate); diagram object, group, note, image, view reference; connection, bendpoint, bounds; reference bookkeeping

## 1. Goal

The model can hold everything an ArchiMate view needs: relationships between concepts, views, the objects on a view and the connections between them, with bendpoints and bounds. The lists that tie these together are kept up to date the way the Java model keeps them: which relationships start and end at a concept, which diagram objects show an element, which connections start and end at an object. One `Relationship` class with a type replaces the 11 Java relationship classes. The diagram classes keep their Java names.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. In the output, the test over the relationship types ran with 11 cases.
3. The tests named after connect, disconnect and reconnect passed, for relationships and for connections.

## 3. Data model

In the `ArchimateModel` target.

- `Relationship`, a `Concept`: `type`, `source`, `target` (any concept, so also a relationship), `accessType` (0, access only), `isDirected` (false, association only), `strength` ("", influence only).
- `RelationshipType`: 11 cases. Each gives its name in a file (`CompositionRelationship`) and its category: structural, dependency, dynamic or other.
- `Concept` gains `sourceRelationships`, `targetRelationships` and the diagram components that show it.
- `DiagramModel`, a `ModelObject` and the base of every kind of view: `documentation` (""), `connectionRouterType` (0), `children`. `ArchimateDiagramModel` adds `viewpoint` ("").
- `DiagramModelComponent`, a `ModelObject`: the base of what is on a view. Its view is found through the parents.
- `Connectable`: the base of objects and connections. `sourceConnections` (it owns these) and `targetConnections` (a stored list of references).
- `DiagramModelObject`: `bounds`, `font`, `fontColor`, `lineWidth` (1), `lineColor`, `textAlignment` (2), `fillColor`, `alpha` (255).
- `DiagramModelArchimateObject`: `archimateElement`, `type` (0, the figure variant), `textPosition` (0), `imagePath`, `imagePosition` (2), `children`.
- `DiagramModelGroup`: `documentation`, `textPosition` (0), `borderType` (0), `imagePath`, `imagePosition` (2), `children`.
- `DiagramModelNote`: `content` (""), `textPosition` (0), `borderType` (0), `imagePath`, `imagePosition` (2).
- `DiagramModelImage`: `borderColor`, `imagePath`, `documentation`.
- `DiagramModelReference`: `referencedModel` (a view), `textPosition` (0), `imagePath`, `imagePosition` (2).
- `DiagramModelConnection`: `source`, `target`, `bendpoints`, `font`, `fontColor`, `lineWidth` (1), `lineColor`, `textAlignment` (2), `textPosition` (1), `type` (0), `documentation`.
- `DiagramModelArchimateConnection` adds `archimateRelationship`.
- `DiagramModelBendpoint`: `startX`, `startY`, `endX`, `endY` (all 0). `Bounds`: `x`, `y` (0), `width`, `height` (-1). Both are values.

Two rules for the fields, both needed for FMT-02:

- A font, a colour and an image path are optional strings, kept exactly as read. No value and an empty string are two different things: the Java app writes `fillColor=""` for the second and nothing for the first. A font string that SWT would refuse is kept too; `FontString` (FND-03) is made from it when it is drawn.
- A coded field is the whole number the file holds, with named constants beside it. A number that is no known code is kept and written back.

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore`: fields and defaults.
- In `com.archimatetool.model/src/com/archimatetool/model/`:
  - `impl/ArchimateRelationship.java`, `impl/ArchimateConcept.java`: ends and their lists.
  - `impl/ArchimateElement.java`, `impl/DiagramModelArchimateObject.java`, `impl/DiagramModelArchimateConnection.java`: which diagram components show a concept.
  - `impl/Connectable.java`, `impl/DiagramModelConnection.java`: connect, disconnect, reconnect.
  - `impl/DiagramModel.java`, `impl/DiagramModelComponent.java`, `impl/DiagramModelObject.java`, `impl/DiagramModelReference.java`, `impl/Bounds.java`, `impl/DiagramModelBendpoint.java`.
  - `impl/ArchimateModel.java`: `getDiagramModels`, `getDefaultDiagramModel`, `getDefaultFolderForObject`.
  - The codes are constants on `IAccessRelationship.java`, `IDiagramModel.java`, `IDiagramModelConnection.java`, `IDiagramModelGroup.java`, `IDiagramModelNote.java`, `IIconic.java`, `ITextAlignment.java`, `ITextPosition.java`.
  - `util/ArchimateModelUtils.java`: `getRelationsClasses` (the order of the types), `getAllRelationshipsForConcept`.

What must match:

- **Relationship types**, in this order: composition, aggregation, assignment, realization (structural); serving, access, influence (dependency); triggering, flow (dynamic); specialization (other); association (dependency).
- **Ends of a relationship.** Setting the source takes the relationship out of the old source's `sourceRelationships` and puts it in the new one's; the same for the target. `connect(source, target)` sets both. `disconnect` takes it out of both lists and keeps the ends; `reconnect` puts it back. Neither list holds a relationship twice. All relationships of a concept is the two lists together, without doubles.
- **Default folder:** a relationship → relations, a view → diagrams.
- **Views of a model:** every view under the Views folder, depth first, the views in a folder's sub-folders before the folder's own. The default view is the first of these.
- **Name of an ArchiMate object or connection** is the name of its element or relationship; setting it sets that name. Without a concept the name set is lost. A view reference has the name of the view it points to, or "" without one.
- **Which components show a concept.** An element lists the ArchiMate objects that point to it, a relationship the ArchiMate connections. Pointing to another concept moves the entry. Taking a component out of its parent removes the entry and putting it back restores it. The list a caller gets holds only components that are inside a model, because removing a whole view or a parent further up leaves the entries in place.
- **Connecting.** `connect(source, target)` refuses a missing end and does nothing if both ends are the ones it has. Otherwise it disconnects, sets the ends and reconnects. `reconnect` adds the connection to the source's `sourceConnections`, which makes the source its parent, and to the target's `targetConnections`; `disconnect` removes it from both. Both do nothing while an end is missing. A connection from an object to itself is in both of that object's lists. A connection can start or end at a connection.
- **ArchiMate connection.** `connect` refuses an end that is not an ArchiMate object or ArchiMate connection. `reconnect` also sets the relationship's source and target to the concepts of the two ends.
- **Adding and removing the concept.** An ArchiMate object or connection can put its concept into a folder, the default folder when none is given, and refuses when the concept already has a parent; a relationship is reconnected after it. Removing takes the concept out of its folder; a relationship is disconnected first.
- **`targetConnections` is stored, not worked out.** A file lists it, and the list is written back in that order (FMT-02).
- **Codes.** Text alignment: left 1, centre 2, right 4. Text position of an object: top 0, centre 1, bottom 2. Text position of a connection: source 0, middle 1, target 2. Group border: tabbed 0, rectangle 1. Note border: dog-ear 0, rectangle 1, none 2. Image position: 0 to 8 from top left to bottom right, row by row, and fill 9. Access type: write 0, read 1, unspecified 2, read-write 3. Router of a view: bendpoint 0, Manhattan 2; 1 was the retired shortest-path router and is kept as stored. Connection `type` is bit flags: filled target arrow 1, dashed 2, dotted 4, filled source arrow 8, hollow target arrow 16, hollow source arrow 32, line target arrow 64, line source arrow 128.
- **Text alignment** is centre for every class. A note, a group and a sticky are left-aligned because the code that creates them says so, not the model.
- **A connection's text position** defaults to 1, middle. The ecore file says nothing; the Java class sets it by hand.

Different on purpose:

- One class with a type in place of 11 relationship classes ([model-and-file-format.md §4](../../research/model-and-file-format.md)). `accessType`, `isDirected` and `strength` exist on every relationship and mean something for one type each.
- Properties, features and specializations are added in MDL-05, copying and change events in MDL-03.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

None: no file is read or written. FMT-01 and FMT-02 depend on the two field rules in section 3 and on `targetConnections` being stored.

## 8. Localization

None.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/impl/`:
  - `AllArchimateRelationshipTypeTests.java`, as a test with 11 arguments: ends, the two lists, connect, disconnect, reconnect, the three extra fields.
  - `ArchimateConceptTests.java`: `testGetSourceRelationships`, `testGetTargetRelationships`.
  - `ArchimateModelTests.java`: `getDiagramModels`, `getDefaultDiagramModel`.
  - `DiagramModelTests.java`, `ArchimateDiagramModelTests.java`, `DiagramModelComponentTests.java`.
  - `DiagramModelObjectTests.java`, `DiagramModelArchimateObjectTests.java`, `DiagramModelGroupTests.java`, `DiagramModelNoteTests.java`, `DiagramModelImageTests.java`, `DiagramModelReferenceTests.java`.
  - `DiagramModelConnectionTests.java`, `DiagramModelArchimateConnectionTests.java`, `DiagramModelBendpointTests.java`, `BoundsTests.java`.
  - `DiagramModelExtraTests.java`: the entries that come back when a component is put back.
  - Left for later: the `testGetCopy` methods (MDL-03) and the tests of properties and of values kept as features, such as line alpha and gradient (MDL-05).
- New: an empty colour differs from no colour; an unknown code is kept; the views of a model come in the order of section 4.
- No L2.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
