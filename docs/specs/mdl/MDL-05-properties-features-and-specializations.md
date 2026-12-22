# MDL-05 Properties, features and specializations

Milestone: M1 · Depends on: MDL-03 · Introduces: Property; Feature and the 12 feature keys; Profile; Metadata

## 1. Goal

The model gets the four small things that hang on its objects. Properties are the user's own key and value pairs. Features are named values the Java app uses for the newer visual settings, so that it could add them without changing the file's schema; twelve names are in use. A profile is what the user sees as a specialization: a named variant of a concept type, optionally with its own picture. Metadata is a list of entries on the model. With these the model classes are complete for ArchiMate views.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. The tests of the features list passed: setting a feature to its default removes it, and a second feature with a name already in the list is not added.
3. The test over the feature keys ran with 12 cases.

## 3. Data model

In the `ArchimateModel` target.

- `Property`: `key` (""), `value` (""). A value.
- `Feature`: `name` (""), `value` (""). A value.
- `properties`, an ordered list, on: the model, a folder, a concept, a view, a group, a note, an image and a connection.
- `features`, a list with the rules of section 4, on every `ModelObject`: the model, folders, concepts, profiles, views and everything on a view.
- `Profile`, a `ModelObject`: `conceptType` (the name of an element or relationship type, or nothing), `isSpecialization` (true), `imagePath` (nothing), `features`.
- `Model` gains `profiles` (it owns them) and `metadata` (nothing by default). `Concept` gains `profiles`, a list of references.
- `Metadata`: `entries`, a list of `Property`.
- Typed fields on top of the features list, each reading and writing one key: on `DiagramModelObject` `lineAlpha`, `gradient`, `iconVisibleState`, `iconColor`, `deriveElementLineColor`, `lineStyle`; on `DiagramModelConnection` `isNameVisible`, `relativePosition`; on `DiagramModelArchimateObject` `imageSource`, `hideJunctionArrows`; on `DiagramModelNote` `isLegend`.
- A change to a property or a feature is a `ModelChange` (MDL-03) of the object that owns the list. For a feature it names the key.

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore`: `Property`, `Feature`, `Profile`, `Metadata` and the classes that have them.
- In `com.archimatetool.model/src/com/archimatetool/model/`:
  - `impl/FeaturesEList.java`, `impl/Feature.java`, `IFeatures.java`: the features list.
  - `IDiagramModelObject.java`, `IDiagramModelConnection.java`, `IDiagramModelArchimateObject.java`, `IDiagramModelNote.java`: eleven of the keys, with their defaults.
  - `impl/Profile.java`, `impl/ArchimateConcept.java` (`getProfiles`, `getPrimaryProfile`), `impl/Metadata.java`.
  - `util/ArchimateModelUtils.java`, from `hasProfileByNameAndType` to `sortProfiles`.
- `com.archimatetool.editor/src/com/archimatetool/editor/ui/textrender/TextRenderer.java`: the key `labelExpression`.
- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/FigureUtils.java`: the gradient directions.

What must match:

- **Properties.** An ordered list. Two properties may have the same key. Key and value are never nil.
- **Features list.**
  - A name occurs once. Adding a feature whose name is already there does nothing.
  - Put (name, value, default): no value counts as "" and no default as "". When the value equals the default, the feature is removed, or not added. Otherwise the value of the existing feature is changed, or a new feature is added at the end.
  - Put without a default uses "" as the default, so putting "" removes the feature.
  - Whole numbers are stored as decimal text, booleans as `true` and `false`.
  - Get a string: the default when the feature is missing. Get a whole number: the default when it is missing or not a number. Get a boolean: the default when it is missing; otherwise true only for the text `true` in any case, false for anything else.
  - Remove by name; ask whether a name is there.
- **The twelve keys.**

| Key | On | Default | Values |
|---|---|---|---|
| `lineAlpha` | diagram object | 255 | 0 to 255 |
| `gradient` | diagram object | -1 | none -1, top 0, left 1, right 2, bottom 3 |
| `iconVisible` | diagram object | 0 | when no image is set 0, always 1, never 2 |
| `iconColor` | diagram object | "" | `#rrggbb` |
| `deriveElementLineColor` | diagram object | true | |
| `lineStyle` | diagram object | -1 | default -1, solid 0, dashed 1, dotted 2, none 3 |
| `nameVisible` | connection | true | |
| `textRelativePosition` | connection | 2 | north 1, centre 2, south 4, west 8, east 16; a corner is the sum, north-east 17 |
| `hideJunctionArrows` | ArchiMate object | false | |
| `imageSource` | ArchiMate object | 0 | the profile's image 0, its own image 1 |
| `legend` | note | absent | a note is a legend when the feature is there; its text is for RND-14 |
| `labelExpression` | diagram object, connection | absent | the expression; its language is for RND-12 |

- **Profile.** A new profile is a specialization. Its concept type is text and is matched against a type's name in a file (`BusinessActor`). A concept refers to its profiles; the first is its primary profile. The Java code treats a concept as having one profile at most, and MDL-07 reports more than one.
- **Profile helpers.** Find a profile by name and concept type: the name without regard to case, the type exactly. The profiles for one concept type. The concepts that use a profile, for one profile and for all at once. Two profiles match when name (without regard to case) and concept type are equal. Sorting: profiles of elements first, then those of relationships, then by name.
- **Copy** (MDL-03). A copy of a concept has copies of its properties and features and refers to the same profiles. A copy of a profile has a new id.
- **Metadata.** Add an entry: when the key is there its value is replaced, otherwise the entry is added at the end. Get an entry by key: the first with that key.

Different on purpose:

- In Java a property and a feature are objects that are changed in place. Here they are values in a list, and a change replaces the value at its position. Nothing in the file depends on it.
- `impl/FeatureOptions.java` and `impl/LegendOptions.java`, which pack several options into one feature's text, belong to the legend (RND-14).

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

None read or written yet. Two things FMT-02 relies on: a feature at its default is not in the list, so it is not in the file; and a feature with a name this app does not know stays in the list and is written back, which is how a setting of a later Java app survives (P10).

## 8. Localization

None.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/`:
  - `impl/PropertyTests.java`, `impl/FeaturesEListTests.java` (41 methods), `impl/ProfileTests.java`, `impl/MetadataTests.java`.
  - `impl/ArchimateConceptTests.java`: `testGetProperties`, `testGetProfiles`, `testGetPrimaryProfile`.
  - `impl/DiagramModelObjectTests.java`: `testGetLineAlpha`, `testGradient`, `testIconVisible`, `testIconColor`, `testGetLineStyle`. `impl/DiagramModelConnectionTests.java`: `testNameVisible`, `testRelativePosition`. `impl/DiagramModelArchimateObjectTests.java`: `testSetImageSource`, `testUseProfileImage`.
  - The `getProperties` test of `impl/ArchimateModelTests.java`, `impl/FolderTests.java`, `impl/DiagramModelTests.java` and `impl/DiagramModelConnectionTests.java`.
  - `util/ArchimateModelUtilsTests.java`: `hasProfileByNameAndType_Model`, `findProfilesForConceptType`, `findProfileUsage`, `findProfilesUsage`, `isMatchingProfile`.
  - Not here: `impl/FeatureOptionsTests.java` and `impl/LegendOptionsTests.java` (RND-14).
- New: each of the twelve keys has the default in the table and leaves the list when set back to it; a feature with an unknown name is kept; a feature change reaches a listener with its key.
- No L2.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
