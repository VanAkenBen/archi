# FMT-02 Write `.archimate`, byte-exact

Milestone: M1 · Depends on: FMT-01, FND-02 · Introduces: Writer; tables generated from `archimate.ecore` and `canvas.ecore`; the first parity tests (L2)

## 1. Goal

The `ArchimateIO` target writes a model as XML, and the bytes are the ones the Java app writes for the same model (P3). A model that is read and saved without a change gives the file the Java app would give, so a file that moves between the two apps shows no difference in a diff. The order of attributes and elements, their names and their defaults come from tables that a script generates from the two ecore files, so nobody types them. This spec covers a plain file of version 5.0.0; FMT-03, FMT-04 and FMT-05 extend it to the rest of the corpus.

## 2. Click-through test

1. Run `python3 scripts/generate-format-tables.py`. `git status` shows no change: the tables in the repository are what the script makes of the ecore files.
2. Run `scripts/reference.sh --model format-coverage`, then `git status`: no change under `native/Reference/`.
3. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateIOTests`. It passes.
4. The parity test read and saved twelve models, and each result is byte for byte its `saved.archimate`: the eleven plain models of FMT-01, among them `Archisurance` and `large`, and `format-coverage`.

## 3. Data model

- `ModelWriter` in `ArchimateIO`: takes a model and gives the bytes of the XML document.
- `scripts/generate-format-tables.py`: reads `com.archimatetool.model/model/archimate.ecore` and `com.archimatetool.canvas/model/canvas.ecore`, writes `native/Packages/ArchimateKit/Sources/ArchimateIO/FormatTables.swift`. For every class that can be in a file the table has its name in a file and its namespace, its attributes in order with the default of each, and its child elements in order. The file says at its top that it is generated.
- Written by hand, per class: how to get the value of each field. A test checks that reader, writer and tables know the same attributes and elements.
- `native/Reference/corpus/format-coverage.archimate`: a new corpus model, written by hand, with what the corpus lacks (section 4). Its reference output comes from `scripts/reference.sh`.

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore`, `com.archimatetool.canvas/model/canvas.ecore`: field order, names in a file (the `ExtendedMetaData` annotations), defaults.
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateResourceFactory.java`: the save options, which are UTF-8 and the annotations and nothing else.
- The `eIsSet` method of each class in `com.archimatetool.model/src/com/archimatetool/model/impl/` decides what is left out. `DiagramModelConnection.java` in that folder sets the default of `textPosition` to 1 by hand; the ecore file does not say so.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/EditorModelManager.java` (`saveModel`) and `ArchiveManager.java` (`saveResource`): the version is set, then the file is written.
- The writing itself is EMF's and not in this repo. Every rule below was checked against all 37 `saved.archimate` files of the reference output, 37,113 objects, unless it says "not in the corpus".

The rules:

- **Document.** First line `<?xml version="1.0" encoding="UTF-8"?>`. UTF-8 without a byte order mark. Every line ends with a line feed, the last one too.
- **Layout.** One element per line, indented two spaces per level. Attributes follow the name on the same line, one space apart. No line is wrapped; the longest in the reference output has 488 characters. An element without children ends with `/>`, no space before it. An element with children has its end tag on a line of its own. A text element is written on one line as `<documentation>…</documentation>`, with the text's own line feeds inside it.
- **Root.** `<archimate:model`, then the namespaces, then the model's attributes. `xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"` is there only when some object in the file writes an `xsi:type`; `xmlns:archimate="http://www.archimatetool.com/archimate"` always; `xmlns:canvas="http://www.archimatetool.com/archimate/canvas"` only when the file holds an object of a canvas class. In that order.
- **`xsi:type`** is an object's first attribute. It is written when the place does not already say the class: always on `element` and `child`; on `sourceConnection` for an ArchiMate connection (`archimate:Connection`) and a canvas connection, not for a plain one; never on `folder`, `property`, `feature`, `bounds`, `bendpoint`, `profile`, `metadata` and `entry`.
- **Attribute order** is the order of the fields in the ecore file: the supertypes of a class in the order the file lists them, each field where it first appears, then the class's own. That puts `name` before `id` on the model, a folder, a concept, a profile and a view, and `id` before `name` on everything on a view. For an ArchiMate object: `id`, `name`, `targetConnections`, `font`, `fontColor`, `lineWidth`, `lineColor`, `textAlignment`, `fillColor`, `alpha`, `textPosition`, `imagePath`, `imagePosition`, `archimateElement`, `type`. For a relationship: `name`, `id`, `profiles`, `source`, `target`, then `accessType`, `directed` or `strength`.
- **Element order.** First the contained objects whose field has no element annotation in the ecore file, which are `bounds` and `metadata`; then the fields that have one; both in field order. So:
  - model: `metadata`, `folder`, `feature`, `property`, `purpose`, `profile`
  - folder: `feature`, `folder`, `documentation`, `property`, `element`
  - concept: `feature`, `documentation`, `property`
  - view: `feature`, `child`, `documentation`, `property`, and `hintContent` last on a canvas
  - ArchiMate object: `bounds`, `feature`, `sourceConnection`, `child`
  - group: `bounds`, `feature`, `sourceConnection`, `child`, `documentation`, `property`
  - note: `bounds`, `feature`, `sourceConnection`, `content`, `property`
  - connection: `feature`, `sourceConnection`, `property`, `documentation`, `bendpoint`
- **Left out.** A field at its default is not written.
  - Text with the default "": `name`, `documentation`, `purpose`, `key`, `value`, `content`, `viewpoint`, `strength`, a junction's `type`, the hint and notes fields.
  - Text with no default value: `id`, `font`, the colours, `imagePath`, `conceptType`. Absent is not written; an empty string is, as `fillColor=""`.
  - Numbers: `alpha` 255, `lineWidth` 1, `textAlignment` 2, `imagePosition` 2, the `width` and `height` of bounds -1, a sketch's `background` 1, a connection's `textPosition` 1, every other number 0.
  - `false`, and a folder's type `user`. A profile's `specialization` is written only when false.
  - An empty list and a reference to nothing.
  - `name` on an ArchiMate object, an ArchiMate connection and a view reference, always: their name is their concept's or view's (MDL-08).
  - `bounds` is written whenever an object has bounds (MDL-08), as `<bounds/>` when all four are at their default.
- **References** are written as the id. A list (`targetConnections`, `profiles`) is the ids in list order, one space between them.
- **Escapes.** In an attribute: `&` → `&amp;`, `<` → `&lt;`, `"` → `&quot;`, tab → `&#x9;`, line feed → `&#xA;`, carriage return → `&#xD;`. In text: `&` → `&amp;`, `<` → `&lt;`, `"` → `&quot;`, carriage return → `&#xD;`; a line feed and a tab stay as they are. `>` and `'` are never escaped. A character outside ASCII is written as itself.
- **Version.** A save sets the model's version to `5.0.0` and writes it.
- **Not in the corpus,** so `format-coverage` holds them and the Java app's save of it decides: `metadata`, `profile` and the `profiles` attribute; a `feature` on the model, a folder, a concept and a view; `connectionRouterType`; `<bounds/>`; a diagram object without bounds; an empty string in a colour; `<`, `"`, a tab, a line feed and a carriage return in an attribute; an emoji; a property with an empty value; every attribute of every class away from its default. The model also has a relationship that ends at a relationship and a connection that ends at a connection.
- **A character XML 1.0 forbids,** a control character other than tab, line feed and carriage return, makes the save fail with an error that names it. The Java app's save fails too. Not verified: no file can hold such a character, so it only gets into a model by editing.

Different on purpose: nothing in the bytes. The tables are generated because no test in the Java project pins the format ([tests-and-fixtures.md §4](../../research/tests-and-fixtures.md)).

## 5. UI on macOS

None.

## 6. Automation

`scripts/generate-format-tables.py`, with no options. CLI-01 adds `--saveModel`.

## 7. File compatibility

Writes plain `.archimate` XML of model version 5.0.0, the same bytes as the Java app. Nothing the Java app does not know is in it. The Java app opens the result, and saving it there changes no byte: that is what `resaved.archimate` equal to `saved.archimate` proves in the reference output. Not yet written: an archive (FMT-03), and the cases of FMT-04 and FMT-05.

## 8. Localization

One string in the `ArchimateIO` catalog: the error for a character that cannot be saved.

## 9. Tests

- L1 Unit, in `ArchimateIOTests`: each rule of section 4 on a small model built in the test; the consistency of reader, writer and tables. No Java test carries over: none looks at the content of a saved file.
- L2 Parity, the first byte comparison in the project. For each model: read `native/Reference/corpus/<model>.archimate`, save, compare with `native/Reference/5.12.1/<model>/saved.archimate`.
  - The models: `Archisurance`, `Archisurance-exchange`, `canvas-swot`, `large`, `modelimporter-test`, `reports-test`, `template-customizable-report`, `testCopySnapshot`, `testDeleteHandler`, `testFindReplace`, `testmodel1`, `format-coverage`.
  - A folder the app adds gets a random id. `scripts/reference.py` replaced each id that is not in the corpus file by `id-` and a running number in 32 digits; the test does the same to our bytes before comparing. Only `canvas-swot` needs it here.
  - Saving the saved file again gives the same bytes.
- A failure prints the first line that differs, with both versions.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
