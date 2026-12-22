# MDL-04 The validity matrix and viewpoints

Milestone: M1 · Depends on: MDL-08 · Introduces: Relationship matrix (bundled `relationships.xml`); 25 viewpoints (bundled `viewpoints.xml`)

## 1. Goal

The model knows which relationship ArchiMate 3.2 allows between two concepts, and which concepts each of the 25 viewpoints allows. Both come from the same data files as in the Java app, copied unchanged into the package, so the two apps cannot disagree. Connecting and reconnecting on a view (CNV-05, CNV-21), Set Concept Type (EDT-03), the validator (VAL-01), the CSV import (XCH-03) and viewpoint ghosting (RND-15) all ask here.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. The matrix test reports 62 sources with 62 targets each: the 61 element types and "Relationship".
3. The viewpoint test reports 25 viewpoints plus None, with None first.
4. Run `cmp com.archimatetool.model/model/relationships.xml native/Packages/ArchimateKit/Sources/ArchimateModel/Resources/relationships.xml`. It prints nothing. The same for `relationships-keys.xml` and `viewpoints.xml`.

## 3. Data model

In the `ArchimateModel` target.

- Resources: `relationships.xml`, `relationships-keys.xml` and `viewpoints.xml`, byte for byte the Java app's files, in `Sources/ArchimateModel/Resources/`.
- `RelationshipsMatrix`: loaded once from the two files. Answers for types and for concepts.
- `Viewpoint`: `id`, `name`, and whether it allows a type of concept.
- `Viewpoints`: the 25 viewpoints and the None viewpoint.

## 4. Java reference

- `com.archimatetool.model/model/relationships.xml`, `relationships-keys.xml`, `viewpoints.xml`.
- In `com.archimatetool.model/src/com/archimatetool/model/`:
  - `util/RelationshipsMatrix.java`: the loader and the answers per type.
  - `util/ArchimateModelUtils.java`: `isValidRelationshipStart`, `isValidRelationship`, `getValidRelationships`, `hasDirectRelationship`: the answers per concept.
  - `viewpoints/ViewpointManager.java`, `viewpoints/Viewpoint.java`, `viewpoints/messages.properties` ("None").

What must match, for the matrix:

- **Key letters:** a access, c composition, f flow, g aggregation, i assignment, n influence, o association, r realization, s specialization, t triggering, v serving.
- **The file** has one `source` per concept and under it one `target` per concept, each with a string of letters: 62 × 62 = 3,844 entries. The concept "Relationship" stands for every relationship type, as source and as target. Three entries are empty: Junction to Relationship, Relationship to Junction, Relationship to Relationship.
- **Per type.** A relationship type is valid from one type to another when its letter is in that entry. It is a valid start for a type when any of that type's entries has the letter. The valid relationships between two types come in the order of MDL-02's relationship types.
- **Spot checks from the Java tests:** BusinessActor to BusinessActor is `cfgostv`; BusinessActor to Grouping is `acfginorstv`; association starts at every relationship type and influence at none.
- **Per concept.** `isValidRelationship(source, target, type)` is false when:
  - one of the two is a relationship that the other already has as one of its relationships (`hasDirectRelationship`);
  - the source is a junction and a relationship ending at the junction comes from a type that may not have this relationship to the target's type;
  - the source is a junction that already has a relationship of another type;
  - the target is a junction and a relationship starting at the junction goes to a type that may not get this relationship from the source's type;
  - the target is a junction that already has a relationship of another type.

  Otherwise it is the answer per type.
- **The exception for groupings and locations.** In the checks for "another type", an aggregation or composition whose source is a grouping or a location does not count. And when the new relationship is itself an aggregation or composition from a grouping or location to a junction, the two checks on the target are skipped.
- **Valid start per concept:** for a junction, false when it already has a relationship of another type, with the same exception; then the answer per type.

For viewpoints:

- **The file** has 25 viewpoints, each with an id (`organization`, `layered`, …), an English name and a list of concepts. A concept is a type name or one of the lists `$BusinessElements$`, `$ApplicationElements$`, `$TechnologyElements$`, `$PhysicalElements$`, `$StrategyElements$`, `$MotivationElements$`, `$ImplementationMigrationElements$`, which stand for the types of that layer (MDL-01). Four more lists exist for the relationship categories; the file does not use them.
- **Allowed.** A viewpoint allows an element type when the type is in its list, or is Junction or Grouping, which every viewpoint allows. A viewpoint whose list names no element allows every element, and the same holds for relationships. The file names no relationship anywhere, so every viewpoint allows every relationship.
- **None.** The viewpoint with id "" and the name None allows everything. A view whose viewpoint id is empty or not known has None.
- **All viewpoints:** None first, then the 25 sorted by name.
- **A component on a view.** On an ArchiMate view an ArchiMate object is allowed when its element's type is. An ArchiMate connection is allowed when its relationship's type is and both its ends are. On any other kind of view everything is allowed.

Different on purpose:

- A letter is read whatever its case. The Java loader also records a lower-case letter as "derived" and an upper-case one as "direct", for functions its own source calls a placeholder; the file has lower-case letters only. Not built.
- The Java app can load a translated `viewpoints.xml` from a language pack. Assumed: the names come from the bundled file, which is English, and only "None" is in the String Catalog; a translation later adds the 25 names to the catalog by id.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

A model file stores a view's viewpoint as its id (`viewpoint="layered"`). An id this spec does not know stays in the model and is written back. The three data files are read-only resources.

## 8. Localization

One string in the target's String Catalog: None.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/`:
  - `util/RelationshipsMatrixTests.java`: `getRelationKeys`, `isValidRelationshipStart_Element`, `isValidRelationshipStart_Relationship`, `isValidRelationship_ElementToElement`, `isValidRelationship_RelationshipToAnother`. Not the three tests of derived and direct.
  - `util/ArchimateModelUtilsTests.java`: `testHasDirectRelationship`, `testGetValidRelationships`, and the six `testIsValidRelationship_…` methods about groupings, locations and junctions.
  - `viewpoints/ViewpointManagerTests.java` and `viewpoints/ViewpointTests.java`: all methods.
- New:
  - The three bundled files are byte for byte the Java app's, so a change upstream fails a test instead of going unnoticed.
  - The matrix has 62 sources with 62 targets each, and every letter in it is one of the eleven.
  - Each `$…$` list gives the types of its layer.
- No L2: the reference output holds no dump of the matrix. The equal files stand in for it.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
