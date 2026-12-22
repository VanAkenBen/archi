# MDL-01 Model core

Milestone: M1 · Depends on: FND-01 · Introduces: Model, Folder and folder types, Element with its 61 types (layer and aspect), ids, defaults, containment

## 1. Goal

The first model classes exist in the `ArchimateModel` target: a model, its folders and its elements. A new model has the nine default folders in the Java app's order, every new object has an id in the Java app's form, every field starts at the Java app's default, and every object knows its parent and its model. One `Element` class with a type replaces the 61 Java element classes. Relationships and views come in MDL-02, change events in MDL-03, properties in MDL-05. Nothing is read from or written to a file yet.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. In the output, the test over the element types ran with 61 cases, and the test of a new model's folders passed: Strategy, Business, Application, Technology & Physical, Motivation, Implementation & Migration, Other, Relations, Views.
3. Run `grep -rn "import AppKit\|import SwiftUI" native/Packages/ArchimateKit/Sources/ArchimateModel`. It prints nothing.

## 3. Data model

In the `ArchimateModel` target. The model class is called `Model`, because the module already has the name `ArchimateModel`.

- `ModelObject`: the base of everything with an id and a name. `id`, `name` (""), `parent`, and `model`, found by walking up the parents (nil outside a model).
- `Model`: `purpose` (""), `version` (""), `folders`.
- `Folder`: `type` (`user`), `documentation` (""), `folders`, `elements` (an ordered list of concepts and, from MDL-02, views).
- `FolderType`: `user`, `strategy`, `business`, `application`, `technology`, `relations`, `other`, `diagrams`, `motivation`, `implementationMigration`. Each gives its word in a file (`implementation_migration` for the last) and the name of its default folder.
- `Concept`: the base of elements and, from MDL-02, relationships. `documentation` ("").
- `Element`: `type`, and `junctionType` (""), which only a junction uses.
- `ElementType`: 61 cases. Each gives its name in a file (`BusinessActor`), its `layer` and its `aspect`.
- `Layer`: strategy, business, application, technology, physical, motivation, implementation and migration. `Aspect`: behaviour, active structure, passive structure, structure, composite. Both can be absent.

The classes are `@Observable` (Observation ships with Swift, not with SwiftUI). Assumed: they are not `Sendable` and not tied to an actor, so a model is used from one place at a time and the app keeps it on the main actor.

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore`: the classes, their fields and defaults.
- In `com.archimatetool.model/src/com/archimatetool/model/`:
  - `impl/ArchimateModel.java`: the default folders and the default folder of an object.
  - `impl/Folder.java`, `FolderType.java` and `messages.properties` (the folder names).
  - `impl/ArchimateConcept.java`, `impl/ArchimateElement.java`, `impl/Junction.java`, `IJunction.java`.
  - `util/UUIDFactory.java`.
  - `util/ArchimateModelUtils.java`, `getStrategyClasses` to `getConnectorClasses`: the order of the element types.

What must match:

- **Ids.** A new object gets `id-` followed by 32 lower-case hex digits: a random UUID without its hyphens. An id that comes from a file is kept, whatever its form (`11f5304f`, `650`).
- **Defaults.** `name`, `documentation`, `purpose`, `version` and the junction type are empty strings, never nil. A folder's type is `user`.
- **Default folders.** `setDefaults` adds each top-level folder that is missing, at positions 0 to 8 in this order of type: strategy, business, application, technology, motivation, implementation_migration, other, relations, diagrams. Their names: Strategy, Business, Application, Technology & Physical, Motivation, Implementation & Migration, Other, Relations, Views. A folder that is already there stays where it is, and so does any other top-level folder. So a model with only Business and Views gets Strategy before Business and the other six between them.
- **Folder by type.** `getFolder(type)` is the first top-level folder of that type, or nothing. Sub-folders have the type `user`.
- **Default folder of an element.** Strategy → strategy; business → business; application → application; technology and physical → technology; motivation → motivation; implementation and migration → implementation_migration; junction, location and grouping → other. The lookup first adds any default folder that is missing.
- **Containment.** An object has one parent at most. Adding it to another list takes it out of the list it was in. An object outside a model has no model.
- **Junction.** The type is a string: "" is an and-junction, `or` an or-junction. Any other string from a file is kept.
- **The 61 types.**
  - Strategy: Resource (structure), Capability, ValueStream, CourseOfAction (behaviour).
  - Business: BusinessActor, BusinessRole, BusinessCollaboration, BusinessInterface (active structure); BusinessProcess, BusinessFunction, BusinessInteraction, BusinessEvent, BusinessService (behaviour); BusinessObject, Contract, Representation (passive structure); Product (composite).
  - Application: ApplicationComponent, ApplicationCollaboration, ApplicationInterface (active); ApplicationFunction, ApplicationInteraction, ApplicationProcess, ApplicationEvent, ApplicationService (behaviour); DataObject (passive).
  - Technology: Node, Device, SystemSoftware, TechnologyCollaboration, TechnologyInterface, Path, CommunicationNetwork (active); TechnologyFunction, TechnologyProcess, TechnologyInteraction, TechnologyEvent, TechnologyService (behaviour); Artifact (passive).
  - Physical: Equipment, Facility, DistributionNetwork (active); Material (passive).
  - Motivation: Stakeholder (active); Driver, Assessment, Goal, Outcome, Principle, Requirement, Constraint, Meaning, Value (no aspect).
  - Implementation and migration: WorkPackage (behaviour), Deliverable (passive), ImplementationEvent (no aspect), Plateau (composite), Gap (passive).
  - No layer: Location, Grouping (composite); Junction (no aspect).
- **Order of the types.** `ElementType.allCases` follows the lists above, layer by layer and in the order written: it is the order of `ArchimateModelUtils`, which the palette and the viewpoints use. Junction is last.

Different on purpose:

- One class with a type in place of 61 classes ([model-and-file-format.md §4](../../research/model-and-file-format.md)). In Java a `Contract` is also a `BusinessObject`; here the two are separate types, and code that means both names both.
- `file` is not a field of the model. The document or the command-line tool knows the file (D-7).
- The Java adapter map, which hangs the undo stack and the archive manager on a model, and `dispose` are not ported.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

None: no file is read or written. The defaults listed here are the values FMT-02 leaves out of a file, and the ids are the form the Java app expects in one.

## 8. Localization

The `ArchimateModel` target gets its own String Catalog, with English as the package's default language. Ten strings: the folder names User, Strategy, Business, Application, Technology & Physical, Relations, Other, Views, Motivation, Implementation & Migration. A default folder takes its name from the catalog when it is made, so the name ends up in the file, as in the Java app.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/`:
  - `impl/ArchimateModelTests.java`: `addDefaultFolders`, `setDefaults`, `getFolder`, `getDefaultFolderForObject`, `getDefaultFolderForWrongElement`, and the defaults of name, purpose and version.
  - `impl/FolderTests.java`: name, id, documentation, type, sub-folders, elements, the folder's model.
  - `impl/AllArchimateElementTypeTests.java` with `impl/ArchimateConceptTests.java`: once per element type, as a test with 61 arguments: id, name, documentation, the model of an element in and out of a folder; the junction type.
  - `util/UUIDFactoryTests.java`: `createID_Concept`, `createID_Folder`, `createID_Model`.
- New: every element type has the layer, the aspect and the default folder listed in section 4; an object moved to another folder is gone from the first.
- No L2: nothing is read or written.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
