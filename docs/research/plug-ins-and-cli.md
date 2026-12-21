# Feature plug-ins and the command line

Research of 2026-12-21 on the Java source at upstream commit `04778f21a`. Scope: every plug-in outside the editor and model bundles, about 278 Java files and 37.5k lines. Everything is *Verified* by reading unless marked *Inferred*. Paths are relative to the repo root.

**One finding across all of them:** no plug-in here uses the `importHandler`, `exportHandler`, `compatibilityHandler` or `labelProvider` extension points. Import, export and report features hook in through ordinary Eclipse commands and menus. The only editor extension points in use are `diagramEditorFactory` and `objectUIProvider` (canvas) and `imageExportProvider` (`export.svg`).

## 1. Verdict per plug-in

| Plug-in | Size (files / lines) | What the user gets | Verdict |
|---|---|---|---|
| `com.archimatetool.canvas` | 76 / 10.3k | A second diagram editor for business canvases | Model classes now, editor later |
| `com.archimatetool.csv` | 14 / 2.1k | CSV import and export | Port |
| `com.archimatetool.export.svg` | 11 / 2.9k | SVG and PDF image export | Replace natively |
| `com.archimatetool.hammer` | 35 / 2.5k | The Validator | Port |
| `com.archimatetool.help` | 9 / 845 | Help pages and the Hints view | Reuse content, new viewer |
| `com.archimatetool.jasperreports` | 21 / 2.5k | Jasper reports in six formats | Drop |
| `com.archimatetool.modelimporter` | 18 / 2.4k | Merge another model into this one | Port |
| `com.archimatetool.reports` | 6 / 851 | HTML report and preview | Port generator, reuse web assets |
| `com.archimatetool.templates` | 31 / 4.0k | Model templates | Port |
| `com.archimatetool.zest` | 13 / 2.2k | The Visualiser graph view | Replace natively, later |
| `org.opengroup.archimate.xmlexchange` | 17 / 4.0k | Open Exchange Format import and export | Port |
| `com.archimatetool.commandline` and five `*.commandline` | 21 / 2.0k | The command line | Rewrite |
| `com.archimatetool.jdom`, `com.archimatetool.markdown` | 2 / 415 | XML and Markdown wrappers | Replace with Swift libraries |
| `other/…importexportexample`, `other/…nls` | 4 / 466 | A developer sample; a language-pack script | Drop |

## 2. Details

**Canvas**

- A second diagram editor with a palette of Block, Image, four connection styles and 11 sticky colours; New Canvas (blank or from a template), Save As Template, a preference page, Hint and Notes property tabs.
- Its own model, `model/canvas.ecore` (namespace `http://www.archimatetool.com/archimate/canvas`, with an old `bolton.ac.uk` alias): `CanvasModel` (a diagram), `CanvasModelBlock` (a container with icon, border, lock, hints), `CanvasModelSticky`, `CanvasModelImage`, `CanvasModelConnection`. Instances are saved inside the normal model file as `xsi:type="canvas:…"`.
- `.archicanvas` is a zip: `manifest.xml` (type, timestamp, name, description, key thumbnail), `model.archimate`, `Thumbnails/N.png`. Four built-in templates in `templates/`; the user's list is `canvasses.xml`.
- Key classes: `CanvasEditor`, `CanvasEditorPalette`, `figures/CanvasBlockFigure`, `figures/CanvasStickyFigure`, `templates/model/CanvasTemplateManager`.
- **Verdict:** the five model classes belong in the core model from the start, or a file with a canvas view cannot be opened and saved. The editing UI can wait and reuse the native canvas.

**CSV**

- Three files: `<prefix>elements.csv` (ID, Type, Name, Documentation, Specialization), `relations.csv` (plus Source, Target), `properties.csv` (ID, Key, Value).
- Libraries: commons-csv for reading; the writer is hand-rolled.
- Import rules (`importer/CSVImporter.java`):
  - It copies the target model, removes the diagrams, applies the CSV, then runs the model importer with "update all".
  - The sibling files are found by file-name suffix; `,` `;` and tab are tried in turn; `#` starts a comment.
  - Rows match by ID and class; a class mismatch is an error; a blank ID gets a new one; IDs must match `[a-zA-Z0-9._-]+`.
  - A relation whose source or target changed is recreated; relations are checked against the ArchiMate matrix.
  - Pseudo-properties `Influence_Strength`, `Access_Type`, `Directed` and `Junction_Type` set attributes. Quirk: the Directed test is `"Directed".endsWith(key)`.
  - A specialization creates or assigns a profile; a row of type `ArchimateModel` sets the model's name and purpose.
- Export options: delimiter, prefix, strip newlines, Excel leading-character fixes, encoding (UTF-8, UTF-8 with BOM, ANSI).
- **Verdict:** a logic port with a small CSV parser. 52 Java tests cover it, with exact expected strings.

**SVG and PDF export**

- Adds SVG and PDF to Export As Image, with options for text as shapes, embedded fonts and the SVG viewBox.
- 1.9k of its 2.9k lines is a copied bridge from Draw2D drawing calls to Java2D. Batik writes the SVG; FOP turns that SVG into PDF.
- **Verdict:** nothing to port. The native renderer draws through one drawing interface with two back ends: Core Graphics (screen, PNG, PDF) and a small SVG writer of our own (Apple has none).

**Validator ("hammer")**

- A Validator view, Tools > Validate, eight toggles in the preferences.
- Checks (`validation/checkers/`):
  - Errors: a relationship the matrix forbids; a junction with mixed relationship types.
  - Warnings: an element or relationship on no view; a concept the view's viewpoint does not allow; duplicate name and type.
  - Advice: an empty view; nesting on a diagram without a composition, aggregation, assignment, realization, access or specialization relationship.
- **Verdict:** a port of about 700 lines of logic; also useful in the command line.

**Jasper reports**

- Reports to PDF, HTML, RTF, PPTX, ODT and DOCX from `.jrxml` templates, with JasperReports 6.12.2 and seven supporting libraries.
- **Verdict:** drop. It is a Java report engine with no native counterpart. A native PDF report could replace it later; the office formats would be lost.

**Model importer (merge)**

- Import > "another model into selected model".
- Rules (`ModelImporter`, `ConceptImporter`, `FolderImporter`, `ViewImporter`, `ProfileImporter`):
  - Match by ID; profiles by concept type and lower-case name; the same ID with another class is an error.
  - Missing objects are copied with their ID.
  - Existing objects change only with "update": all attributes except image path, file and version; properties and features are replaced whole; views are rebuilt.
  - "Update all" also overwrites the model root and the top-level folders.
  - Relationship ends are imported recursively; the folder structure is followed; a last pass reconnects diagram connections.
  - Everything is one undoable command.
- **Verdict:** a logic port; it depends on the native undo design. CSV import depends on it.

**Templates**

- New > Model From Template, Save As Template, a template manager.
- `.architemplate` zip (`manifest.xml`, `model.archimate`, `Thumbnails/N.png`); the user's list is `templates.xml`.
- **Verdict:** a logic port (zip and a small XML file) with a new chooser.

**Visualiser ("zest")**

- A graph around the selection: drill-down, pin, depth 1 to 6, direction in, out or both, viewpoint filter, element and relationship type filters, zoom, export and copy as image.
- Uses Eclipse Zest; only the spring layout is used. The portable part is the traversal (`ZestViewerContentProvider`, 208 lines).
- **Verdict:** a native replacement with our own force-directed layout; a candidate for a later stage.

**Open Exchange Format**

- Import and export of The Open Group's `.xml`, with a wizard for organizations, language code and Dublin Core metadata.
- Schemas in `xsd/`: `archimate3_Model.xsd`, `archimate3_View.xsd`, `archimate3_Diagram.xsd`, `dc.xsd`, `xml.xsd`. Namespace `http://www.opengroup.org/xsd/archimate/3.0/`.
- Mapping decisions:
  - Type names through `XMLTypeMapper`; And/Or junctions map to Junction plus type.
  - Property definitions are generated as `propid-N`, all strings; a specialization travels as a pseudo-property named `specialization`.
  - Coordinates become absolute and are shifted to be non-negative.
  - Connections implied by nesting are left out on export and re-created on import.
  - Import takes the `xml:lang` that matches the system language, else the first; organizations map onto Archi's top-level folders by name; an ID that starts with a digit gets a prefix.
- What is lost:
  - Only ArchiMate views are exported; sketch and canvas views are dropped.
  - Only element nodes, groups, notes and view references are written; diagram images are dropped.
  - Style is limited to fill and line colour with alpha, font, and line width. *Inferred from the absence of writers:* figure variants, gradients, icons, text alignment, label expressions, features and profile images are not written.
  - Bendpoints on connection-to-connection links are skipped.
- It parses the SWT font strings and uses the default-colour table, so the native core needs both.
- **Verdict:** a logic port. *Inferred:* libxml2, which ships with macOS, can validate against the XSDs.

**XML and Markdown wrappers**

- `com.archimatetool.jdom`: JDOM with read and write helpers. No XPath use found. Replace with Foundation XML.
- `com.archimatetool.markdown`: commonmark-java with autolink, tables, strikethrough and `ins`. It offers text, a `div`, or an HTML body, with soft breaks as `<br/>` and URL cleaning. Used by the editor, the HTML report and Jasper. Replace with swift-markdown; *Inferred:* the `ins` extension needs custom handling.

## 3. The command line

- **Entry:** `com.archimatetool.commandline.CentralScrutinizer`, started as `Archi -application com.archimatetool.commandline.app -consoleLog -nosplash [options]`.
- **How it works:** it collects every provider's options, ignores arguments it does not know, and runs the providers in priority order: create 8, load 10, import 20, script 30 (reserved for jArchi), report and export 40, save 50. There is one current model.
- **It is not headless:** it creates an SWT display, so on Linux it needs a display server. *Verified* at `CentralScrutinizer.java:153`.
- **27 options from 10 providers:**
  - Core: `-h/--help`, `-a/--abortOnException`, `-p/--pause`, `--createEmptyModel [template]`, `--loadModel <file>`, `--saveModel <file>`.
  - CSV: `--csv.import <file>`, `--csv.export <folder>`, `--csv.exportDelimiter`, `--csv.exportFilenamePrefix`, `--csv.exportEncoding`, `--csv.exportStripNewLines`, `--csv.exportExcelCompatible`.
  - Jasper: `--jasper.createReport <folder>`, `--jasper.filename`, `--jasper.title`, `--jasper.template`, `--jasper.locale`, `--jasper.format`.
  - Model importer: `--importModel <file>`, `--importModel.update`, `--importModel.updateAll`.
  - HTML report: `--html.createReport <folder>`.
  - Exchange format: `--xmlexchange.import <file>`, `--xmlexchange.export <file>`, `--xmlexchange.exportFolders`, `--xmlexchange.exportLang <code>`.
- There is no option to export an image. The HTML report writes one PNG per view, which is the scriptable way to get Java's rendering.
- **Verdict:** rewrite on swift-argument-parser, with the same option names where the feature exists, truly headless.

## 4. The HTML report

- **Output:** `index.html` (a three-pane shell: model tree, an element frame, a view frame), then `<modelId>/elements/<id>.html`, `<modelId>/objects/<id>.html`, `<modelId>/views/<id>.html`, `<modelId>/images/<id>.png`, and a copied `hints/` folder.
- A view page has an image map computed from the element bounds, tables of elements and relationships, and an SQL console over inline JavaScript arrays.
- A model property `hide_from_export` becomes a CSS class.
- **Static, reusable as it is:** `com.archimatetool.reports/templates/html/`, 20 files and 1.42 MB. Twelve are vendored libraries (jQuery, jQuery UI, jquery-layout, Bootstrap 3.4.1, alasql); eight are Archi's own (41 KB), with the UI words in a CSS file.
- **Generated:** three StringTemplate files (552 lines). They walk the Java model by getter name, so they need rewriting in Swift, not a template-engine swap.
- Documentation and purpose are converted from Markdown first.

## 5. Help

- `com.archimatetool.help/help/`: 96 HTML pages, 159 PNGs, one CSS file (4.2 MB); a table of contents with 99 topics; 48 context-help entries; two Eclipse cheat sheets.
- Hints: `hints/` holds 109 HTML files (440 KB), one per element, relation, diagram object and viewpoint. `hints/HintsView.java` is an embedded browser that follows the selection and the palette.
- **Port:** ship the HTML and show it in a help window; drop the cheat sheets.

## 6. Where these plug-ins depend on Java-side rendering

- **SVG and PDF export:** paints the Draw2D figures into Java2D in a hidden window.
- **HTML and Jasper reports:** one PNG per diagram through `DiagramImageFactory`. The report's image-map arithmetic is pure model geometry.
- **Templates and canvas:** thumbnails through the same factory.
- **Visualiser:** the whole view is a Draw2D widget.
- **Model importer and command line:** GEF's command stack for undo.
- **Hints and report preview:** an embedded browser.

One native renderer that also runs from the command line replaces all of these and removes the need for a display.
