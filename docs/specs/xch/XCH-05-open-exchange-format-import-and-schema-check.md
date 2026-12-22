# XCH-05 Open Exchange Format import and schema check

Milestone: M5 · Depends on: XCH-04 · Introduces: exchange reader; validation against the schemas

## 1. Goal

An ArchiMate Model Exchange File from any tool becomes a new, unsaved model in its own window: elements, relationships, properties, folders and views. Before it is read, the file is checked against The Open Group's schemas, which are bundled, without using the network. The same check runs after an export (XCH-04).

## 2. Click-through test

1. File > Import > Open Exchange File… and choose `native/Reference/5.12.1/Archisurance/exchange.xml`.
2. A new untitled window opens with the model Archisurance: 120 elements, 176 relationships, 17 views. Open Layered View and compare it with the same view of `native/Reference/corpus/Archisurance.archimate` in a second window: same objects, places, colours and bendpoints.
3. Import the same file in the Java app (File > Import > Model From Open Exchange File…) and save in both apps. Apart from the ids of the top-level folders the two files are the same.
4. Import `tests/org.opengroup.archimate.xmlexchange.tests/testdata/Sample1.xml`: a model with two business elements and one assignment. Import `bendpoint.test.xml` from the same folder: one view named View whose connection has one bendpoint.
5. Copy `exchange.xml`, delete the `x="…"` of one node in a text editor and import the copy: an alert names the schema error with its line, and no window opens.
6. Open `native/Reference/corpus/canvas-swot.archimate` and export it as an exchange file with "Validate after export" on: the file is written and an alert says it does not pass the schema, as the Java app reports for this model (`native/Reference/5.12.1/canvas-swot/result.json`).
7. Export `Archisurance` from our app (XCH-04) with folders on and import that file again: the tree has the same folders and the views look the same.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `XMLModelImporter`: reads one file and returns a new model.
- `XMLValidator`: checks one file against the bundled schemas; it throws an error with the message and the line.
- `XMLModelParserError`: a message from the importer.
- Resources of the target: `archimate3_Model.xsd`, `archimate3_View.xsd`, `archimate3_Diagram.xsd`, `dc.xsd` and `xml.xsd`, copied unchanged from `org.opengroup.archimate.xmlexchange/xsd/`.

## 4. Java reference

Checked against the baseline `04778f21a`. In `org.opengroup.archimate.xmlexchange/src/org/opengroup/archimate/xmlexchange/`: `XMLModelImporter.java`, `XMLValidator.java`, `XMLTypeMapper.java`, `IXMLExchangeGlobals.java`, `XMLExchangeImportHandler.java`, `messages.properties`. In the editor bundle `…/editor/model/DiagramModelUtils.java` (`getRelativeBounds`, `createBendPointFromAbsolutePosition`, `hasDiagramModelArchimateConnection`) and `…/editor/diagram/ArchimateDiagramModelFactory.java` (how a new diagram object is set up).

The schema check:

- The file is validated against `archimate3_Diagram.xsd`, which includes the view and model schemas, and against `dc.xsd`. The import of `http://www.w3.org/2001/xml.xsd` inside the schema is answered from the bundled `xml.xsd`. DTDs and other outside schemas are not loaded.
- One error is ignored: an element of a namespace for which there is no bundled schema, where the schema demands one (other metadata schemas).
- It runs before every import and, when asked, after an export. On export the file stays where it was written.

The import, behaviour that must match:

- **Start.** A new model with the nine default folders. The file is read without validation at this point.
- **Text and language.** Where an element repeats with `xml:lang`, the one in the system's language is taken, else the first. Names, group labels and property values are normalised: trimmed, and each run of white space becomes one space. Documentation and note text are taken as they are.
- **Root.** `identifier` becomes the model's id, name the name, documentation the purpose, plus its properties.
- **Property definitions** are read first: identifier to name. A property whose definition is unknown is skipped. A property that refers to `specialization` is not a property: it finds the specialization with that name (case ignored) and concept type, or creates it, and adds it to the concept.
- **Elements.** A file without `<elements>` is refused ("No Elements found"). An element without `xsi:type` is skipped; an unknown type is an error ("Element for type: … not found."). The id is kept as written. The element goes to the default folder for its type. `AndJunction` and `OrJunction` become a junction of type and, or.
- **Relationships.** Types as in XCH-04's table; unknown is an error. `accessType`: `Access` is unspecified, `Read` read, `ReadWrite` read-write, anything else write. `modifier` is the strength. `isDirected="true"` sets directed. Ends are resolved after all are read, so a relationship can end on a relationship; a missing end is an error.
- **Views.** Each `<view>` under `<views><diagrams>` becomes an ArchiMate view in the Views folder, with id, viewpoint (by its exchange name; unknown gives none), name, documentation and properties.
- **Nodes.**
  - With `elementRef`: an ArchiMate object for that element, set up as a newly created one (CNV-03). A reference that is not an element is an error.
  - Else of type `Container`, or with child nodes: a group, set up as a new one (CNV-13), with label as name and its documentation.
  - Else of type `Label` with a `viewRef`: a view reference. The view is looked up after all views are read; none is an error ("View not found for reference: ").
  - Else: a note, set up as a new one, with the label as its text.
  - `x`, `y`, `w` and `h` are required ("Co-ordinate value not found"). They are absolute; inside a parent the position is made relative to it.
  - Style, when present: fill colour and its `a` as opacity (round(a × 255 / 100), 255 when absent), line colour and line opacity the same way, font.
- **Connections,** in two passes. With `relationshipRef`: an ArchiMate connection, and both ends must be ArchiMate objects or connections ("Source is not an ArchiMate component for id: "). Without: a plain connection, which is dropped when both ends are ArchiMate objects or either end is a connection. Ends are found among all nodes and connections read so far.
  - Bendpoints, not for a connection that ends on a connection: each `<bendpoint>` is an absolute point, turned into the stored offsets. With `sourceAttachment` and `targetAttachment` and no bendpoint, one bendpoint is made halfway between them. With bendpoints, a `sourceAttachment` adds one halfway between it and the first bendpoint, before them, and a `targetAttachment` one halfway to the last, after them. Halves are whole-number division.
  - Style: `lineWidth` below 0 becomes 1 and above 3 becomes 3; line colour; font.
- **Connections implied by nesting.** After the connections of each view: for every ArchiMate object directly inside another, each relationship between their two elements, in either direction, gets a connection if it has none there. This undoes what the export leaves out.
- **Organizations,** read last. An item with `identifierRef` and no child items moves that concept or view into a sub-folder path made of its parent items, created under the default folder for the object. An item on the top level whose label is the name of one of the model's top-level folders stands for that folder: it makes no sub-folder and only sets the folder's documentation. An item without a reference makes its sub-folder only when its top-level item is such a folder.
- **Font.** The Java app starts from its default font and replaces name, size (the whole part) and style (`bold`, `italic`) by what the element has, then always stores a font string and the colour, black when the file gives none.
- **Result.** The model opens as a new model without a file. Ids from the file are kept, also an `id-` that an export put in front.

Different on purpose:

- **Open point: fonts on import.** Proposed, pending the owner: a `<font>` with a `name` is stored as a font string with that name, size and style, as the Java app does; a `<font>` without a `name`, which is what XCH-04 writes under its recommendation, stores no font, so the label uses the system font (D-12). The colour is stored in both cases. A file exported by the Java app names `Lucida Grande` 12 on every object, so after import every label is fixed to that font, in both apps.
- The font string we store has the form the Java app writes on a Mac. SWT's source is not in this repository; the exact string is taken from the reference step in section 9.
- Messages of the schema check come from libxml2 and read differently from the Java app's. Whether a file passes is what must agree.
- Assumed: the import is one command of the app, not of a model window, so it also works with no window open.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Import > Open Exchange File…. No shortcut. The open panel accepts `.xml`.
- A file that fails the schema check or the import gives a standard alert, "Error Importing" with the message. No window opens.
- On success a new untitled document window opens (D-7). It is marked as changed, so closing it asks to save, and saving asks for a name.
- XCH-04's sheet gets a checkbox "Validate after export", default on. A file that fails gives a standard alert with the message after it is written.

## 6. Automation

None here. CLI-02 adds `--xmlexchange.import` on `XMLValidator` and `XMLModelImporter`, and the check after `--xmlexchange.export`.

## 7. File compatibility

- Reads exchange files in the namespace `http://www.opengroup.org/xsd/archimate/3.0/`. Nothing else is read from the file's folder and nothing from the network.
- Writes nothing itself. Saved, the new model is a normal model file of version 5.0.0 that the Java app opens.
- Schema validation uses libxml2, which is part of macOS (MIT licence); no package is added. Foundation's own `XMLDocument.validate()` is not used: it fetches the schema named in the file from the network.

## 8. Localization

The menu item, the checkbox, the alerts' titles ("Import Model", "Error Importing", "Error Exporting") and the importer's sixteen messages in `messages.properties`. The schema check's messages come from libxml2 and are shown as they are.

## 9. Tests

- **L1 Unit.** Carry over `tests/org.opengroup.archimate.xmlexchange.tests/src/org/opengroup/archimate/xmlexchange/XMLModelImporterTests.java` (4 tests, with `Sample1.xml` and `bendpoint.test.xml`: counts, types, ends, the integrity check after export and import, one bendpoint). Add tests for: the language choice, normalised text, the specialization property, a group by child nodes, a view reference, relative bounds, the three attachment cases, line width limits, implied connections, organizations, and each error message.
- **L2 Parity.** Validation: for every corpus model the Java app loaded, `XMLValidator` on `native/Reference/5.12.1/<model>/exchange.xml` fails exactly where `result.json` has `exportErrors` (six models) and passes elsewhere. Import: on this spec's branch `scripts/reference.sh` gets one more step in which the Java app imports each valid `exchange.xml` and saves it; our import saved is the same bytes, with the made-up folder ids replaced as the script already does.
- A round trip without the Java app: export (XCH-04) then import gives a model with the same elements, relationships, ArchiMate views, bounds and bendpoints as the original, for `Archisurance` and `large`.
- **L3 UI.** Import of `Sample1.xml` opens a window with the tree filled; a broken file shows the alert and no window. The accessibility audit of XCH-04's sheet is run again with the new checkbox.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
