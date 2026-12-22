# XCH-05 Open Exchange Format import

Milestone: M5 · Depends on: XCH-04, CNV-13 · Introduces: exchange reader

## 1. Goal

An ArchiMate Model Exchange File from any tool becomes a new, unsaved model in its own window: elements, relationships, properties, folders and views. The rules are the Java app's, so a file exported by either app comes back as the model it was, as far as the format carries it. Checking the file against The Open Group's schemas before reading it comes with XCH-06.

## 2. Click-through test

1. File > Import > Open Exchange File… and choose `native/Reference/5.12.1/Archisurance/exchange.xml`.
2. A new untitled window opens with the model Archisurance: 120 elements, 176 relationships, 17 views. Open Layered View and compare it with the same view of `native/Reference/corpus/Archisurance.archimate` in a second window: same objects, places, colours and bendpoints.
3. Import the same file in the Java app (File > Import > Model From Open Exchange File…) and save in both apps. Apart from the ids of the top-level folders the two files are the same.
4. Import `tests/org.opengroup.archimate.xmlexchange.tests/testdata/Sample1.xml`: a model with two business elements and one assignment. Import `bendpoint.test.xml` from the same folder: one view named View whose connection has one bendpoint.
5. Copy `Sample1.xml`, change `BusinessRole` to `BusinessRoll` in a text editor and import the copy: an alert says "Element for type: BusinessRoll not found." and no window opens.
6. Export `Archisurance` from our app (XCH-04) with folders on and import that file again: the tree has the same folders and the views look the same.
7. Close the imported window without saving: it asks, as for any new model with content.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `XMLModelImporter`: reads one file and returns a new model.
- `XMLModelParserError`: a message from the importer.
- It uses `XMLTypeMapper` of XCH-04 in the other direction.

## 4. Java reference

Checked against the baseline `04778f21a`. In `org.opengroup.archimate.xmlexchange/src/org/opengroup/archimate/xmlexchange/`: `XMLModelImporter.java`, `XMLTypeMapper.java`, `IXMLExchangeGlobals.java`, `XMLExchangeImportHandler.java`, `messages.properties`. In the editor bundle `com.archimatetool.editor/src/com/archimatetool/editor/model/DiagramModelUtils.java` (`getRelativeBounds`, `createBendPointFromAbsolutePosition`, `hasDiagramModelArchimateConnection`) and `com.archimatetool.editor/src/com/archimatetool/editor/diagram/ArchimateDiagramModelFactory.java` (how a new diagram object is set up).

Behaviour that must match:

- **Start.** A new model with the nine default folders.
- **Text and language.** Where an element repeats with `xml:lang`, the one in the system's language is taken, else the first. Names, group labels and property values are normalised: trimmed, and each run of white space becomes one space. Documentation and note text are taken as they are.
- **Root.** `identifier` becomes the model's id, name the name, documentation the purpose, plus its properties.
- **Property definitions** are read first: identifier to name. A property whose definition is unknown is skipped. A property that refers to `specialization` is not a property: it finds the specialization with that name (case ignored) and concept type, or creates it, and adds it to the concept.
- **Elements.** A file without `<elements>` is refused ("No Elements found"). An element without `xsi:type` is skipped; an unknown type is an error ("Element for type: … not found."). The id is kept as written. The element goes to the default folder for its type. `AndJunction` and `OrJunction` become a junction of type and, or.
- **Relationships.** Types as in XCH-04's table; unknown is an error. `accessType`: `Access` is unspecified, `Read` read, `ReadWrite` read-write, anything else write. `modifier` is the strength. `isDirected="true"` sets directed. Ends are resolved after all are read, so a relationship can end on a relationship; a missing end is an error.
- **Views.** Each `<view>` under `<views><diagrams>` becomes an ArchiMate view in the Views folder, with id, viewpoint (by its exchange name; unknown gives none), name, documentation and properties.
- **Nodes.**
  - With `elementRef`: an ArchiMate object for that element. A reference that is not an element is an error.
  - Else of type `Container`, or with child nodes: a group, with label as name and its documentation. A group without a label keeps the name a new group gets.
  - Else of type `Label` with a `viewRef`: a view reference. The view is looked up after all views are read; none is an error ("View not found for reference: ").
  - Else: a note, with the label as its text.
  - `x`, `y`, `w` and `h` are required ("Co-ordinate value not found"). They are absolute; inside a parent the position is made relative to it.
  - Style, when present: fill colour and its `a` as opacity (round(a × 255 / 100), 255 when absent), line colour and line opacity the same way, font.
- **What a new object starts with** (`ArchimateDiagramModelFactory`), before bounds and style from the file are applied. An ArchiMate object: the user's default figure for the element's type, the type's default text position and alignment, the default colours and gradient, as an object made from the palette (CNV-03). A group and a note: default colours, gradient, alignment and position, as CNV-13 makes them. An ArchiMate connection: the default text alignment and colours. A view reference and a plain connection start bare.
- **Connections,** in two passes. With `relationshipRef`: an ArchiMate connection, and both ends must be ArchiMate objects or connections ("Source is not an ArchiMate component for id: "). Without: a plain connection, which is dropped when both ends are ArchiMate objects or either end is a connection. Ends are found among all nodes and connections read so far.
  - Bendpoints, not for a connection that ends on a connection: each `<bendpoint>` is an absolute point, turned into the stored offsets (RND-10). With `sourceAttachment` and `targetAttachment` and no bendpoint, one bendpoint is made halfway between them. With bendpoints, a `sourceAttachment` adds one halfway between it and the first bendpoint, before them, and a `targetAttachment` one halfway to the last, after them. Halves are whole-number division.
  - Style: `lineWidth` below 0 becomes 1 and above 3 becomes 3; line colour; font.
- **Connections implied by nesting.** After the connections of each view: for every ArchiMate object directly inside another, each relationship between their two elements, in either direction, gets a connection if it has none there. This undoes what the export leaves out.
- **Organizations,** read last. An item with `identifierRef` and no child items moves that concept or view into a sub-folder path made of its parent items, created under the default folder for the object. An item on the top level whose label is the name of one of the model's top-level folders stands for that folder: it makes no sub-folder and only sets the folder's documentation. An item without a reference makes its sub-folder only when its top-level item is such a folder.
- **Font.** The Java app starts from its default font and replaces name, size (the whole part) and style (`bold`, `italic`) by what the element has, then always stores a font string and the colour, black when the file gives none.
- **Errors.** A file that is not XML, or any error above, ends the import with the message "Error Importing" and the error's text. Nothing is opened.
- **Result.** The model opens as a new model without a file. Ids from the file are kept, also an `id-` that an export put in front.

Different on purpose:

- **Open point: fonts on import.** Proposed, pending the owner: a `<font>` with a `name` is stored as a font string with that name, size and style, as the Java app does; a `<font>` without a `name`, which is what XCH-04 writes under its recommendation, stores no font, so the label uses the system font (D-12). The colour is stored in both cases. A file exported by the Java app names `Lucida Grande` 12 on every object, so after import every label is fixed to that font, in both apps.
- The font string we store has the form the Java app writes on a Mac. SWT's source is not in this repository; the exact string is taken from the reference step in section 9.
- The Java app checks the file against the schemas before it imports. Until XCH-06 is built, a file that breaks the schema but that the rules above can read is imported.
- Assumed: the import is one command of the app, not of a model window, so it also works with no window open.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Import > Open Exchange File…. No shortcut. The open panel accepts `.xml`.
- A file that fails gives a standard alert, "Error Importing" with the message. No window opens.
- On success a new untitled document window opens (D-7). It is marked as changed, so closing it asks to save, and saving asks for a name.

## 6. Automation

None here. CLI-02 adds `--xmlexchange.import` on `XMLModelImporter`.

## 7. File compatibility

- Reads exchange files in the namespace `http://www.opengroup.org/xsd/archimate/3.0/`, with Foundation's XML parser. Nothing else is read from the file's folder and nothing from the network; DTDs and outside entities are not loaded.
- Writes nothing itself. Saved, the new model is a normal model file of version 5.0.0 that the Java app opens.

## 8. Localization

The menu item, the alert's title "Error Importing" and the importer's sixteen messages in `messages.properties`.

## 9. Tests

- **L1 Unit.** Carry over `tests/org.opengroup.archimate.xmlexchange.tests/src/org/opengroup/archimate/xmlexchange/XMLModelImporterTests.java` (4 tests, with `Sample1.xml` and `bendpoint.test.xml`: counts, types, ends, the integrity check after export and import, one bendpoint). Add tests for: the language choice, normalised text, the specialization property, a group by child nodes and its default name, a view reference, relative bounds, what a new object starts with, the three attachment cases, line width limits, implied connections, organizations, and each error message.
- **L2 Parity.** On this spec's branch `scripts/reference.sh` gets one more step in which the Java app imports each `exchange.xml` that has no `exportErrors` in its `result.json` and saves it; our import saved is the same bytes, with the made-up folder ids replaced as the script already does.
- A round trip without the Java app: export (XCH-04) then import gives a model with the same elements, relationships, ArchiMate views, bounds and bendpoints as the original, for `Archisurance` and `large`.
- **L3 UI.** Import of `Sample1.xml` opens a window with the tree filled; the file of step 5 shows the alert and no window. The accessibility audit of the new window is APP-01's; the alert is the system's.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
