# MDL-02 Relationships and views

Milestone: M1 · Depends on: MDL-01 · Introduces: Relationship with its 11 types; the lists of a concept's relationships; View (ArchiMate)

## 1. Goal

The model gets relationships between concepts and the ArchiMate view. A relationship knows its two ends, and each concept knows which relationships start and end at it, kept up to date the way the Java model keeps them. A view is a named object in the Views folder with a viewpoint and a choice of router; what is on a view comes in MDL-08. One `Relationship` class with a type replaces the 11 Java relationship classes. The view classes keep their Java names.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. In the output, the test over the relationship types ran with 11 cases.
3. The tests named after connect, disconnect and reconnect of a relationship passed.
4. The test of a model's views passed: a view in a sub-folder of Views comes before a view directly in Views.

## 3. Data model

In the `ArchimateModel` target.

- `Relationship`, a `Concept`: `type`, `source`, `target` (any concept, so also a relationship), `accessType` (0, access only), `isDirected` (false, association only), `strength` ("", influence only).
- `RelationshipType`: 11 cases. Each gives its name in a file (`CompositionRelationship`) and its category: structural, dependency, dynamic or other.
- `Concept` gains `sourceRelationships` and `targetRelationships`.
- `DiagramModel`, a `ModelObject` and the base of every kind of view: `documentation` (""), `connectionRouterType` (0). MDL-08 adds its children.
- `ArchimateDiagramModel`, a `DiagramModel`: `viewpoint` ("").
- `Model` gains the list of its views and its default view.

One rule for the fields, needed for FMT-02 and used again in MDL-08: a coded field, here `accessType` and `connectionRouterType`, is the whole number the file holds, with named constants beside it. A number that is no known code is kept and written back.

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore`: fields and defaults.
- In `com.archimatetool.model/src/com/archimatetool/model/`:
  - `impl/ArchimateRelationship.java`, `impl/ArchimateConcept.java`: ends and their lists.
  - `impl/DiagramModel.java`, `impl/ArchimateDiagramModel.java`.
  - `impl/ArchimateModel.java`: `getDiagramModels`, `getDefaultDiagramModel`, `getDefaultFolderForObject`.
  - `IAccessRelationship.java`, `IDiagramModel.java`: the codes.
  - `util/ArchimateModelUtils.java`: `getRelationsClasses` (the order of the types), `getAllRelationshipsForConcept`.

What must match:

- **Relationship types**, in this order: composition, aggregation, assignment, realization (structural); serving, access, influence (dependency); triggering, flow (dynamic); specialization (other); association (dependency).
- **Ends of a relationship.** A new relationship has no source and no target. Setting the source takes the relationship out of the old source's `sourceRelationships` and puts it at the end of the new one's; the same for the target. `connect(source, target)` sets both. `disconnect` takes it out of both lists and keeps the ends; `reconnect` puts it back. Neither list holds a relationship twice. All relationships of a concept is the two lists together, without doubles.
- **A relationship as an end.** Source and target can be a relationship, and a relationship has the two lists like any concept.
- **The three extra fields.** Access type: write 0, read 1, unspecified 2, read-write 3; the default is write. `isDirected` is false and `strength` is empty text by default.
- **Default folder:** a relationship → relations, a view → diagrams (MDL-01's lookup).
- **A view.** A new view has an empty name, empty documentation, no viewpoint and router 0. Its viewpoint is text, the id of a viewpoint (MDL-04); any text is kept. A view's own view is itself.
- **Router of a view:** bendpoint 0, Manhattan 2. 1 was the retired shortest-path router and is kept as stored.
- **Views of a model:** every view under the Views folder, depth first, the views in a folder's sub-folders before the folder's own. The default view is the first of these, or nothing.

Different on purpose:

- One class with a type in place of 11 relationship classes ([model-and-file-format.md §4](../../research/model-and-file-format.md)). `accessType`, `isDirected` and `strength` exist on every relationship and mean something for one type each.
- Properties and specializations are added in MDL-05, copying and change events in MDL-03, sketch and canvas views in MDL-06.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

None: no file is read or written. FMT-01 and FMT-02 depend on the rule for coded fields in section 3.

## 8. Localization

None.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/impl/`:
  - `AllArchimateRelationshipTypeTests.java`, as a test with 11 arguments: ends that are elements and ends that are relationships, the two lists, connect, disconnect, reconnect, the three extra fields.
  - `ArchimateConceptTests.java`: `testGetSourceRelationships`, `testGetTargetRelationships`.
  - `ArchimateModelTests.java`: `getDiagramModels`, `getDefaultDiagramModel`.
  - `DiagramModelTests.java`: name, id, documentation, router, the view's model. `ArchimateDiagramModelTests.java`: `testGetViewpoint`.
  - Left for later: `testGetChildren` (MDL-08), the `testGetCopy` methods (MDL-03) and `testGetProperties` (MDL-05).
- New: an unknown access type and an unknown router are kept; the default folder of each relationship type and of a view; the views of a model come in the order of section 4.
- No L2.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
