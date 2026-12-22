# FMT-01 Read `.archimate`

Milestone: M1 · Depends on: MDL-05, MDL-06 · Introduces: XML reader; load errors

## 1. Goal

The `ArchimateIO` target reads the XML of a model file into a model, with every object, every field and every reference in place. It refuses what the Java app refuses and tolerates what the Java app tolerates, and says which of the two happened. This spec reads a plain file in the current format. Archives and images come in FMT-03, old type names and repairs in FMT-04, later versions and unknown content in FMT-05.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateIOTests`. It passes.
2. The corpus test read the eleven plain models of version 5.0.0 and found the numbers in each model's `result.json`. For `Archisurance`: 120 elements, 176 relationships, 17 views. For `large`: 2,000, 3,000 and 20.
3. `compatibility_test2` was refused for its namespace and `compatibility_test3` for the type `Bogus1`, as their `result.json` says of the Java app.

## 3. Data model

In the `ArchimateIO` target, which imports Foundation and `ArchimateModel` only.

- `ModelReader`: takes the bytes of an XML document and gives a model and a `LoadReport`, or throws a `LoadError`.
- `LoadError`: not XML (with line and column); a document type declaration; a root that is not a model; an unknown type (with its name); a reference to an id nothing has (with the id).
- `LoadReport`: the version the file states, and the warnings: an attribute or element that was skipped, a value that could not be read. Each warning names the element and the line.

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore` and `com.archimatetool.canvas/model/canvas.ecore`: the names of the elements and attributes in a file.
- In `com.archimatetool.model/src/com/archimatetool/model/util/`:
  - `ArchimateResourceFactory.java`: the options a file is loaded with.
  - `ArchimateResource.java`, `ConverterExtendedMetadata.java`, `UnsupportedModelException.java`: an unknown type stops the load.
- `com.archimatetool.model/plugin.xml` and `com.archimatetool.canvas/plugin.xml`: the namespaces.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/EditorModelManager.java`, `load(File)`: the steps of a load.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/compatibility/ModelCompatibility.java`: which errors refuse a file.
- The parsing itself is EMF's and not in this repo. What EMF does was read from the corpus and the reference output.

What must match:

- **Root.** The element `model` in the namespace `http://www.archimatetool.com/archimate`, or in the old `http://www.bolton.ac.uk/archimate` that files before version 2.6.0 use. Anything else is refused.
- **The class of an object** is its `xsi:type`, a prefix and a name. The prefix is looked up in the file's own namespace declarations and must lead to the model namespace or to the canvas namespace (`http://www.archimatetool.com/archimate/canvas`, old `http://www.bolton.ac.uk/archimate/canvas`). The name is a class name, or one of four short names: `DiagramObject`, `Connection`, `Group`, `Note` for the ArchiMate object, the ArchiMate connection, the group and the note. A name that is not known is refused at once.
- **Without `xsi:type`** the place decides: `folder`, `property`, `feature`, `bounds`, `bendpoint`, `profile`, `metadata` and its `entry` each have one class, and a `sourceConnection` is a plain connection. `element` and `child` always state their type.
- **Child elements:** `folder`, `element` (a concept or a view in a folder), `child`, `sourceConnection`, `bendpoint`, `bounds`, `property`, `feature`, `profile`, `metadata`. Text is in `documentation`, `purpose`, `content`, `notes` and `hintContent`. Elements and attributes may come in any order.
- **Text** in a text element is taken as it is, with its spaces, tabs and line ends. `&#xD;` gives a carriage return that stays in the text. A file with Windows line ends reads the same as one with Mac line ends.
- **Values.** Whole numbers, `true` and `false`, and the folder type words of MDL-01. An absent attribute leaves the field at its default.
- **References** are ids in attributes: `source`, `target`, `archimateElement`, `archimateRelationship`, `model` (the view a view reference points to), and the lists `targetConnections` and `profiles`, ids separated by spaces. They are resolved after the whole file is read, so one may point ahead. An id that nothing has refuses the file.
- **Setting fields** goes through the model, so the lists of MDL-02 and MDL-08 are right afterwards. Two details:
  - A connection's `source` and `target` are set as read, and an object's `targetConnections` is filled from its own attribute, in that order. Nothing is worked out from the other side.
  - A `name` on an ArchiMate object, an ArchiMate connection or a view reference is dropped: the name of these is their concept's or view's.
- **Ids** are kept as read. An object without an `id` gets a new one.
- **Tolerated,** with a warning each:
  - An attribute or a child element the class does not have. It is skipped with everything inside it.
  - A value that cannot be read as the field's type. The field keeps its default. The old Archisurance models have a folder with `type="connectors"`; it becomes a folder of type `user`.
- **Refused:** XML that is not well formed; a document type declaration (the Java app forbids them against XML attacks) and with it external entities; a root in another namespace (`compatibility_test2`); an unknown type (`compatibility_test3`, "Type 'Bogus1' not found."); an unresolved reference.
- **After reading,** the top-level folders that are missing are added with new ids (MDL-01), as `load` does with `setDefaults`. The Java app's repairs for old models run before that step; FMT-04 puts them there.
- **The version** in the file is read into the model and left alone. FMT-02 sets it when saving.

Different on purpose:

- Foundation's `XMLParser` reads the file, in place of EMF and its parser.
- The error texts are our own. They name the cause and, where the parser gives them, the line and column. They do not copy EMF's sentences.
- The Java app loads from a file path. `ModelReader` takes bytes, so the app can hand it what the sandbox gave it (D-11) and FMT-03 what it took out of an archive.

## 5. UI on macOS

None. APP-01 shows a `LoadError` and asks about warnings.

## 6. Automation

None. CLI-01 adds `--loadModel`.

## 7. File compatibility

Reads plain `.archimate` XML of model version 5.0.0, written by the Java app on any platform. Writes nothing. A model this spec reads is not yet safe to save for three kinds of file, each closed by a later spec: one with images (FMT-03), one older than 5.0.0 (FMT-04), and one with content the app does not know (FMT-05).

## 8. Localization

The texts of `LoadError` and of the warnings go in a String Catalog of the `ArchimateIO` target: about eight strings.

## 9. Tests

A new test target, `ArchimateIOTests`.

- L1 Unit:
  - Carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/compatibility/ModelCompatibilityTests.java`: `shouldThrowIOException2` and `checkErrors_ThrowsIncompatibleModelException1` (the wrong namespace), `throwsUnsupportedModelException` (`Bogus1`), `checkErrors_NotCatastrophic` and `getAcceptableExceptions` (`compatibility_test1` loads, with two warnings).
  - From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/impl/EditorModelManagerTests.java`: `load`.
  - From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/DiagramModelUtilsTests.java`: the methods MDL-03 left because they need `Archisurance.archimate`.
  - New, on small documents written in the test: each `LoadError`; a forward reference; an object without an id; a `name` on an ArchiMate object; a folder type that is no type; `&#xD;` and a tab inside `documentation`; a file with Windows line ends; a prefix other than `archimate` bound to the model namespace.
- L2 Parity, against `native/Reference/5.12.1/<model>/result.json`:
  - The numbers of elements, relationships and views of `Archisurance`, `Archisurance-exchange`, `canvas-swot`, `large`, `modelimporter-test`, `reports-test`, `template-customizable-report`, `testCopySnapshot`, `testDeleteHandler`, `testFindReplace` and `testmodel1`.
  - `compatibility_test2` and `compatibility_test3` are refused, for the cause in their `message`.
  - `canvas-swot` and `compatibility_test1` come out with the nine default folders.
- Bytes are compared from FMT-02 on.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
