# XCH-04 Open Exchange Format export

Milestone: M5 · Depends on: RND-03, APP-04 · Introduces: exchange writer

## 1. Goal

A model is written as an ArchiMate Model Exchange File, the XML format of The Open Group that other ArchiMate tools read: elements, relationships, properties, optionally the folder structure, and the ArchiMate views with their nodes, connections and basic style. The file is what the Java app writes, with one open point: the font of objects that have none of their own (section 4).

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate`.
2. File > Export > Open Exchange File…. Turn "Include folder organization" off, set the language to none, leave the metadata empty, and save as `Archisurance.xml` in a scratch folder.
3. In Terminal, `diff Archisurance.xml native/Reference/5.12.1/Archisurance/exchange.xml`. The only lines that differ are `<font …>` lines (see the open point).
4. In the Java app choose File > Import > Model From Open Exchange File… and pick `Archisurance.xml`. It imports without a message: 120 elements, 176 relationships and 17 views. Open Layered View in both apps: same objects, same places, same colours.
5. Export again with the folder organization on, language `en` and a title in the metadata. The file now has `xml:lang="en"` on names, an `<organizations>` block and a `<metadata>` block. The Java app still imports it, and its tree has the same sub-folders.
6. Open `native/Reference/corpus/Archisurance-exchange.archimate` and export it: its sketch view and canvas view are not in the file, and 18 views are.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `XMLModelExporter`: the model and the options `saveOrganisation` (default off in code, on in the screen), `languageCode` (default none) and `metadata` (Dublin Core name to value, default empty). It writes one file.
- `XMLTypeMapper`: the two tables shared with XCH-05, concept type to exchange name and viewpoint id to exchange name.

## 4. Java reference

Checked against the baseline `04778f21a`. In `org.opengroup.archimate.xmlexchange/src/org/opengroup/archimate/xmlexchange/`: `XMLModelExporter.java`, `XMLTypeMapper.java`, `XMLExchangeUtils.java`, `IXMLExchangeGlobals.java`, and for the screen `XMLExchangeExportHandler.java`, `wizard/ExportToXMLWizard.java`, `wizard/ExportToXMLPage.java`, `wizard/ExportToXMLPageMetadata.java`. Also `com.archimatetool.jdom/src/com/archimatetool/jdom/JDOMUtils.java` (how the file is laid out), and in the editor bundle `…/editor/model/DiagramModelUtils.java` (`getAbsoluteBounds`, `getAbsoluteBendpointPositions`), `…/editor/ui/ColorFactory.java` and `…/editor/ui/FontFactory.java`.

Behaviour that must match:

- **Layout of the file** (JDOM's pretty format, as seen in the reference output): UTF-8, the XML declaration, CR LF line ends, two spaces of indent, an empty element as `<x … />`, text trimmed at both ends. Inside text a CR is written `&#xD;` and an LF as CR LF. Attributes keep the order in which the Java code sets them, which differs per kind of node.
- **Root.** `<model>` in the namespace `http://www.opengroup.org/xsd/archimate/3.0/`, with `xmlns:xsi`, `xsi:schemaLocation` naming `http://www.opengroup.org/xsd/archimate/3.1/archimate3_Diagram.xsd`, and `identifier`. With metadata also `xmlns:dc` and the `dc.xsd` location.
- **Ids.** An id whose first character is a digit gets `id-` in front, everywhere it is written. Other ids are written as they are.
- **Order of the content:** name (always), documentation from the purpose, properties, metadata, elements, relationships, organizations, property definitions, views. A block with no content is left out, except `<views><diagrams />` for a model that has views but no ArchiMate view.
- **Text.** A name is always written, also empty; documentation and labels only when not empty. With a language code each of them and each property value gets `xml:lang`.
- **Elements:** from the folders Strategy, Business, Application, Technology & Physical, Motivation, Implementation & Migration, Other, each folder's own content first and then its sub-folders, in stored order. `xsi:type` is the class name; a junction is `AndJunction` or `OrJunction`.
- **Relationships:** `identifier`, `source`, `target`, `xsi:type` without the word Relationship. An influence with a strength has `modifier`. An access has `accessType`: `Write`, `Read`, `Access` or `ReadWrite`. A directed association has `isDirected="true"`. The name is written only when not empty.
- **Properties.** Each key used anywhere in the model gets a definition `propid-N`, numbered in the order the keys are first met in the model file, type `string`; the definitions are written sorted by key, by code unit. A property with an empty key is not written on its object, but the empty key still takes a number and a definition. Properties are written for the model, elements, relationships and views. A concept with a specialization gets one more property, `propertyDefinitionRef="specialization"`, with the name of its first specialization, and the definitions then include `Specialization` with identifier `specialization`.
- **Organizations** (optional): one item per top-level folder that is not empty, with its name as label and its documentation; sub-folders as nested items; then one item with `identifierRef` per element, relationship and ArchiMate view. Sketch and canvas views are skipped.
- **Metadata** (when any value is set): `<schema>Dublin Core</schema>`, `<schemaversion>1.1</schemaversion>`, then `dc:` elements for the values that are set, in the order title, creator, subject, description, publisher, contributor, date, type, format, identifier, source, language, relation, coverage, rights.
- **Views.** Only ArchiMate views, in the order of the model. `xsi:type="Diagram"`; `viewpoint` by its exchange name from `XMLTypeMapper` (a viewpoint without a name there is left out); name, documentation, properties, nodes, then connections.
- **Nodes.** An ArchiMate object is `xsi:type="Element"` with `elementRef`; a group is `Container` with a label and documentation; a note is `Label` with its text as label; a view reference is `Label` with its name as label and, only when it points to an ArchiMate view, a `viewRef`. Children are nested. An image, or any other kind of object, is not written, and neither is what it contains.
- **Bounds.** `x` and `y` are absolute in the view, and moved so that nothing is negative: the offset is the smallest x and y over the view's top-level objects and all bendpoints, never above zero. `w` and `h` are written as stored, also -1.
- **Node style.** `fillColor` with `r`, `g`, `b` and `a` (opacity as round(alpha × 100 / 255)); `lineColor` with the line opacity as `a`; the font. A colour that is not set is the default for the type (RND-03, with the user's defaults from APP-04).
- **Connections.** Every connection in the view in the order of the model file. `xsi:type="Relationship"` with `relationshipRef`, or `Line`. An ArchiMate connection between an object and its direct child is left out. Style: `lineWidth` only when not 1, `lineColor` without `a`, the font. Bendpoints as absolute positions (`getAbsoluteBendpointPositions`; the stored offsets are RND-10's) with the same offset; none when either end is a connection.
- **Font.** `name`, `size` (the height as a whole number), `style` (`bold`, `italic` or `bold italic`, left out when plain) and a `<color>` child, black when no font colour is set. A font string that cannot be read gives a `<font>` with only the `<color>`.
- **Screen.** File (default `<model name>.xml`), "Include Folder Organization" (default on), "Validate after export" (default on), "Copy XSD schema files to target location" (default off), a language code (default the system's), and a second page for the fifteen metadata values. All are remembered.

Different on purpose:

- **Open point: the font of an object without one.** The Java app writes its own default there, `<font name="Lucida Grande" size="12">` on a Mac: 14,756 times in the reference output. Our default is the system font at the system's size (D-12, D-14), which other tools do not have under that name. Not settled here. Recommended: write `<font>` with only its `<color>`, which the schema allows (`name` and `size` are optional) and which the Java app itself writes for a font it cannot read. A tool that imports the file then uses its own default. The other choices: write `Lucida Grande` 12 as the Java app does, or write the system font's name and size.
- "Validate after export" comes with XCH-06, which brings the schema check and adds the checkbox to this spec's sheet.
- Assumed: "Copy XSD schema files" is left out. A save panel gives the app one file, not the folder around it (D-11), and the schemas are published by The Open Group.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Export > Open Exchange File…. No shortcut.
- A sheet on the document window with a form in two sections. Options: a checkbox "Include folder organization" and a pop-up Language with None and the two-letter ISO 639 codes, default the system's language. Metadata: fifteen text fields labelled Title, Creator, Subject, Description, Publisher, Contributor, Date, Type, Format, Identifier, Source, Language, Relation, Coverage, Rights, and a button Clear All. Buttons Cancel and Export….
- Export… opens the save panel for an `.xml` file, named after the model, or `exported.xml` for a model without a name. The save panel asks before replacing a file.
- A write error gives a standard alert. Success shows nothing.
- The options and the metadata values are remembered in the app's settings.

## 6. Automation

None here. CLI-02 adds `--xmlexchange.export`, `--xmlexchange.exportFolders` and `--xmlexchange.exportLang` on `XMLModelExporter`.

## 7. File compatibility

- Reads only the open model and does not change it.
- Writes one exchange file. The Java app imports it, and so does any tool that reads the ArchiMate 3 exchange format.
- Not in the file, as in the Java app: sketch and canvas views, images on views, figure variants, gradients, icons, text alignment, label expressions, features, the images of specializations, and bendpoints of connections that end on a connection.

## 8. Localization

The menu item, the sheet's labels, the fifteen metadata names and the alerts. Element names, attribute names, type names and viewpoint names in the file are file content.

## 9. Tests

- **L1 Unit.** Carry over `tests/org.opengroup.archimate.xmlexchange.tests/src/org/opengroup/archimate/xmlexchange/XMLExchangeUtilsTests.java` (the offset for negative coordinates). The one test of `XMLModelExporterTests.java` validates the exported file and looks for the copied schema files; its validation is carried over by XCH-06. Add tests for: the `id-` prefix, the numbering and sorting of property definitions, the specialization property, a hidden nested connection, a view reference to a sketch, the font style, organizations, metadata and `xml:lang`.
- **L2 Parity.** For every corpus model the Java app loaded, our file written without folders, language and metadata (the options `scripts/reference.sh` used) is the same as `native/Reference/5.12.1/<model>/exchange.xml`, byte for byte once the open point on fonts is settled; until then the default `name` and `size` are taken out of the reference's `<font>` lines for objects without a font of their own. The models with only canvas views give the file with `<diagrams />`.
- The corpus has no specialization, no bold or italic font, no line width above 1 and no half font size. On this spec's branch one small model with those cases, a junction of type or, negative coordinates and a connection on a connection is added to the corpus, and the script is rerun.
- **L3 UI.** The sheet opens, Clear All empties the fields, an export writes a file in the test's container. The accessibility audit of the sheet in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
