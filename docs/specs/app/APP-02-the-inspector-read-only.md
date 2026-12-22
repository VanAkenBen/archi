# APP-02 The inspector, read-only

Milestone: M2 · Depends on: APP-01 · Introduces: the inspector; Markdown documentation

## 1. Goal

The document window gets its inspector: the Mac counterpart of the Java app's Properties view. It shows what is selected in the sidebar: its name and type, the fields that belong to its kind, its documentation and its properties. Documentation is written in Markdown, and the inspector shows it formatted. Everything is read-only: this spec fixes where things are, and INS-01 to INS-04 and CNV-11 make them editable and add the remaining tabs.

## 2. Click-through test

1. Run the app and open `native/Reference/corpus/Archisurance-exchange.archimate`. The inspector is at the right of the window. With nothing selected it shows the model: its name, its file, its purpose ("An example of a fictional Insurance company.").
2. Choose Properties at the top of the inspector: two rows, Property1 and Property2, with their values.
3. In the sidebar select Business → Actors → "Archisurance". The inspector's header shows the actor's icon, "Archisurance" and "Business Actor". Main shows the name, an empty documentation and the specialization "(none)"; Properties shows three rows.
4. Select a relationship under Relations, for example "call (phone - Customer)". The header shows "call", "Serving relation" and "phone → Customer".
5. Select Views → "Organisation Structure View". Main shows the name and the viewpoint "Organization".
6. Open the same model in the Java app, select the same things in its Models tree and compare with its Properties view, tabs Main and Properties: the same fields in the same order with the same values.
7. Open `native/Reference/corpus/markdown.archimate` and select the element "Formatted". Its documentation shows a heading, bold and italic words, a struck-out word, a bulleted and a numbered list, a table, a code block and a link. Click the link: it opens in the browser. In the Java app the same documentation looks the same in structure when its Markdown button is set to View.
8. Hide and show the inspector with its toolbar button and with View → Hide Inspector. Try to type in a field: nothing changes.
9. Turn on VoiceOver and move through the inspector: every field is read with its label, the documentation as text.

## 3. Data model

- `InspectorSubject` (package, no UI): what the inspector shows for a selection: icon, title, type name, the list of main fields (label and value) and the list of properties. One function builds it from a model object.
- `MarkdownDocument` (package, no UI): documentation parsed into blocks (heading, paragraph, list, quote, code, table, rule) with their inline styles.

Nothing is added to the model.

## 4. Java reference

What is carried over is where things are (D-12). Under `com.archimatetool.editor/`:

- `plugin.xml`: the tabs of the Properties view and which section sits on which tab.
- `src/com/archimatetool/editor/propertysections/PropertiesLabelProvider.java`: the title.
- `…/propertysections/ArchimateModelSection.java`, `ArchimateConceptSection.java`, `DiagramModelSection.java`, `FolderSection.java`, `ViewpointSection.java`, `SpecializationSection.java`, `AccessRelationshipSection.java`, `AssociationRelationshipSection.java`, `InfluenceRelationshipSection.java`, `JunctionTypeSection.java`: the Main tab.
- `…/propertysections/UserPropertiesSection.java`: the Properties tab.
- `…/propertysections/MarkdownControl.java` and `com.archimatetool.markdown/src/com/archimatetool/markdown/MarkdownConverter.java`: documentation.

**The view.** Properties follows the selection, in the tree and on a view. It shows one object; with more than one selected the title is "(Multiple Selection)". Its shortcut on a Mac is Option-Command-2.

**Title.** The object's icon and a text. For a concept: `name (Type)`, or only the type when the name is blank. A relationship adds ` (source - target)`. For anything else: its label.

**Tabs,** each shown only when it has something for the selection, in two groups: Main, Properties and Analysis, with Legend for a legend; then Appearance, Label, Figure and Image. *Not verified:* the order where `plugin.xml` puts two tabs after the same tab (Legend and Properties after Main; Label and Image after Appearance).

**Main,** from top to bottom:

- Model: Name; File (the path, or "(not saved)"); Purpose.
- Concept: Name; Documentation; then by kind: Access Type (Access, Read, Write, Read/Write) for an access relationship; Directed for an association; Strength for an influence; Type (And, Or) for a junction; and last Specialization ("(none)" or its name). This is the order of the sections in `plugin.xml`.
- View: Name; Documentation; Viewpoint, for an ArchiMate view.
- Folder: Name; Documentation.

**Properties.** A table with the columns Name and Value, one row per property, in the object's order. A model, a folder, a concept and a view have properties.

**Documentation and purpose** are Markdown. The control has two states, Edit and View, switched by a button; the state is one setting for the whole app and starts as Edit. View converts the text with commonmark and four extensions: bare web addresses become links, `++text++` is inserted text, `~~text~~` is struck out, and tables. A single line break in the text is a line break on screen. The result is shown in an embedded browser, whose menu has Reload, Back and Forward.

**Different on purpose**

- A standard Mac inspector at the right of the window, not a view below it (DESIGN.md §6). The Java shortcut is not carried over; the Mac has its own command for an inspector.
- Read-only, and only the tabs Main and Properties. Analysis is INS-04; Appearance, Label, Figure and Image need a selection on a view and come with CNV-11 and CNV-12; Legend with CNV-13.
- The selection comes from the sidebar only; a view has no selection before CNV-01. *Assumed:* with nothing selected the inspector shows the model, since the model is not a row of the sidebar (APP-01).
- Documentation is always shown formatted, with standard text views and no embedded browser. So raw HTML in the text is shown as it is written and not interpreted, and pictures are not loaded. The Edit state comes with INS-01.
- *Assumed:* swift-markdown (Apple, Apache 2.0) parses the text, the package RND-12 added.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog.

- **Where.** The standard inspector, attached to the content of the document window. It is shown when a window opens. A toolbar button at the trailing end and the system's Show Inspector and Hide Inspector command in the View menu toggle it. Its width is the system's, and the user can drag it.
- **Header.** The icon, the name (or the type when the name is blank) and under it the type in the secondary colour. For a relationship a third line, "source → target".
- **Tabs.** A standard segmented picker under the header with Main and Properties. Later specs add their tabs in the Java order. The chosen tab stays when the selection changes.
- **Main.** A standard form. Each field is a label and its value as selectable text; a blank value shows nothing. Directed shows Yes or No. The fields and their order are those of section 4.
- **Documentation.** Under the fields, the full width of the inspector: headings, paragraphs, bold, italic, struck-out and underlined (inserted) text, inline code, code blocks in the monospaced system font, block quotes, bulleted and numbered lists with nesting, tables as a grid, rules, and links in the accent colour that open in the default browser. The text can be selected. Empty documentation shows "No Documentation" in the secondary colour.
- **Properties.** A standard table with the columns Name and Value. No rows: the standard empty state, "No Properties".
- **Appearance.** System colours and fonts throughout; light and dark follow the system.
- **Accessibility.** Every field is one element with its label and value. Headings in the documentation are headings for VoiceOver, links are links, a table is read row by row. Tab and the arrow keys reach the tab picker, the table and the links.

## 6. Automation

None.

## 7. File compatibility

Reads; writes nothing. Markdown is only interpreted for showing it: the documentation in the file is not touched. This spec adds the corpus model `markdown.archimate`, written by hand, and its reference output from `scripts/reference.sh --model markdown`: one element, "Formatted", whose documentation uses every construct above, raw HTML and an image included; one element with plain documentation of several lines; a model purpose with a list; two properties on the model.

## 8. Localization

Into the app's String Catalog: the two tab names; the field labels Name, File, Purpose, Documentation, Specialization, Access Type, Directed, Strength, Type, Viewpoint; the values "(not saved)", "(none)", Yes, No, And, Or and the four access types (shared with RND-12); "No Documentation", "No Properties"; the column titles Name and Value; Show Inspector and Hide Inspector if the system does not supply them; the spoken descriptions. The type names come from earlier specs.

## 9. Tests

- L1 Unit, carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/propertysections/PropertiesLabelProviderTests.java`, the tests on the title's text (`testGetTextElement`, `testGetTextRelation`, `testGetTextDiagramModel`, `testGetArchimateConceptText`, `testGetTextEmpty`), adapted to the header's three lines. The tests on images and on notes wait for the specs that need them.
- L1 Unit, new: `InspectorSubject` for the model, a folder, an element with a specialization, each of the four special relationships, a junction, an ArchiMate view and a sketch view: the fields, their order and their values. `MarkdownDocument`: one test per construct, the four extensions, a single line break, raw HTML kept as text.
- L2 Parity: none. Nothing is laid out or drawn inside a view.
- L3 UI, on `Archisurance-exchange` and `markdown`: the steps 1 to 5 and 7 of the click-through, checked by the texts on screen; hiding and showing the inspector. Apple's accessibility audit runs on the inspector with Main, with Properties and with the formatted documentation, each in the light and in the dark appearance (CLAUDE.md).

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
