# RPT-01 HTML report: the generator

Milestone: M5 · Depends on: EXP-01, APP-02 · Introduces: report generator; the bundled web files and hint pages; Markdown as HTML

## 1. Goal

A model is written as a set of web pages that anyone can read in a browser without the app: a tree of the model, a page per element, relationship and view, and a picture of every view on which the objects can be clicked. The pages are the Java app's report: its web files are reused unchanged and its generated pages are produced by our own code. This spec builds the generator in the package, with no screen. RPT-02 puts it in the app's menus and CLI-02 on the command line.

## 2. Click-through test

1. In Terminal: `swift test --package-path native/Packages/ArchimateKit --filter HTMLReportExporterTests`. The tests pass, and one of them leaves the report of `native/Reference/corpus/Archisurance.archimate` in `.derived/report/Archisurance/` and prints that path.
2. Open `.derived/report/Archisurance/index.html` in Safari. The model tree is on the left, the model's purpose in the middle.
3. In the tree open Views and click Layered View: its picture appears. Click an object in the picture: its page opens in the lower left with documentation and properties. Open the Elements tab under the picture: every object of the view is listed.
4. Click the information symbol beside an element's type: the hint for that type opens.
5. Click the model's name above the tree and open the Query tab: `SELECT * FROM Elements` lists 120 rows.
6. Make the same report with the Java app (File > Report > HTML…) in another folder. Both folders have the same files in `<model id>/elements`, `objects`, `views` and `images`. Open the same view page in both: same tables, and the same clickable areas on the picture.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `HTMLReportExporter`: a model, a target folder and the name of the index file. It does not change the model. It reports each step as a value (copying files, copying hints, creating files, view n of m with its name, finalising) and stops between two steps when asked to.
- An HTML writer for APP-02's `MarkdownDocument`.
- A table from every model type to its Java class name, for the pages.
- Resources of the target, copied unchanged from the Java project: the 20 files of `com.archimatetool.reports/templates/html/` and the hint pages of `com.archimatetool.help/hints/` and `com.archimatetool.canvas/help/hints/`. HLP-01 uses the same hint pages; whichever spec is built first adds them.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.reports/`: `src/com/archimatetool/reports/html/HTMLReportExporter.java` (`createReport` and what it calls) and `BoundsWithAbsolutePosition.java`; the templates `templates/st/modelreport.stg` (the index page), `templates/st/frame.stg` (every other page) and `templates/st/main.stg`; the web files in `templates/html/`. Markdown is `com.archimatetool.markdown/src/com/archimatetool/markdown/MarkdownConverter.java`.

Behaviour that must match:

- **The folder.**
  - `css/`, `js/`, `lib/`, `elements/empty-element.html`: the web files, copied.
  - `hints/`: the hint pages of both bundles, in one folder.
  - `<model id>/elements/model.html` and `<id>.html` for every element and relationship in every folder.
  - `<model id>/objects/<id>.html` for every diagram object that is neither an ArchiMate object nor a view reference: notes, groups, images, sketch and canvas objects.
  - `<model id>/views/<id>.html` and `<model id>/images/<id>.png` for every view: ArchiMate, sketch and canvas.
  - The index file, under the name it is given: `index.html` for an export.
  - All pages are UTF-8. Folders that are missing are made; files that are there are overwritten.
- **The index page** (`modelreport.stg`): the model's name; a tree with "Model content" holding the folders Strategy, Business, Application, Technology, Motivation, Implementation, Other and Relations, and then Views. A folder lists its sub-folders first, then its content in stored order; the page's own script sorts what is shown. A relationship reads "name (source - target)", with its type in place of an empty name. An entry links to its page in the element frame or the view frame.
- **`hide_from_export`.** A folder or an entry with a property of that key gets the CSS class `hide-` plus the value in lower case. The style sheet does the hiding.
- **Every other page** (`frame.stg`): a heading with the name, or the type when the name is empty; the type or the viewpoint with a link to its hint; then tabs.
  - Documentation (Purpose for the model, Content for a note), with the specialization and, for a relationship, source and target.
  - Properties: key and value.
  - Analysis, for a concept: the views it is used in with their viewpoints, and its relationships with type, source and target.
  - For a view: the picture with its image map, a tab Elements (each object with its type, nested ones included) and a tab Relationships (each ArchiMate connection with type, source and target).
  - For the model: a tab Query, with a console over tables filled from the model: Elements, Properties, Relationships, Views, ViewsContent, Folders, FoldersContent.
- **Names of types** in the pages are the Java class names (`BusinessActor`, `AccessRelationship`, `DiagramModelNote`, `DiagramModelGroup`, `SketchModelSticky`, `CanvasModelBlock`, `ArchimateDiagramModel`, `Folder`), and viewpoints go by their ids. The web files turn them into words (`css/i18n/en.css`) and hint pages (`js/frame.js`), so they must be exact.
- **Escaping.** Names, keys and values are XML-escaped in the page. Strings in the Query tables are URL-encoded and decoded by the page.
- **Markdown.** Purpose and documentation are converted to HTML and put in the page unescaped. Note text is not converted; it is escaped and the page's script turns addresses in it into links. The conversion:
  - The result stands inside `<div class="markdown-body">`. A text that is empty or only white space is put in as it is, without the `div`.
  - A single line break in a paragraph is `<br/>`.
  - A link gets `rel="nofollow"` and `target="_blank"`.
  - Raw HTML in the text is kept as HTML.
  - The four extensions of APP-02 apply: bare addresses, inserted text, struck-out text, tables.
  - The original text stays what a label expression in a view's picture shows.
- **Pictures.** Each view at scale 1 with a margin of 10, written at the screen's pixel scale.
- **Image map.** One rectangle per diagram object: its bounds times the pixel scale, cut to whole numbers, plus the offsets of its parents, minus the top left of the drawn area. Children come before their parent, so the innermost object gets the click. An ArchiMate object links to its element's page, a view reference to the view's page, anything else to its object page.
- **Steps and stopping.** The steps are announced in this order: copying files, copying hints, creating files, each view as "n of m" with its name, finalising. A request to stop is honoured at each step and after each element page; what was written so far stays.

Different on purpose:

- The three StringTemplate files are not used. The pages are built in Swift and must be the same as the Java app's apart from white space between tags.
- The text inside the pictures is drawn in our font and wrapped by the system (D-12), as in every view.
- Assumed: pictures are always written at 2 pixels per unit, the scale of the reference output, because the package has no screen to take a scale from.
- The Java exporter works on a copy of the model and puts the converted Markdown into it for a moment. Ours reads the model and changes nothing.

## 5. UI on macOS

None: the generator has no screen. RPT-02 adds the menu commands, the progress sheet and the preview window.

## 6. Automation

None here. CLI-02 adds `--html.createReport` on `HTMLReportExporter`. The generator and its resources live in the package for that reason.

## 7. File compatibility

- Reads a model and does not change it.
- Writes a folder of web pages and pictures. No model file is written.
- Bundled web files, as the Java app ships them: jQuery 3.7.1 (MIT), jQuery UI 1.13.2 (MIT), jQuery UI Layout 1.4.4 (MIT or GPL), Bootstrap 3.4.1 with the Bootswatch Yeti theme (MIT), AlaSQL 0.4.5 (MIT), imageMapResizer 1.0.3 (MIT), url-polyfill (its file names no licence; to check before a release), and eight files of Archi's own. No Swift package is added: Markdown is parsed by APP-02's `MarkdownDocument`.

## 8. Localization

The five step texts ("Copying files…", "Copying hints…", "Creating files…", "Generating View %d of %d: %@", "Finalising…"), in the package's String Catalog, because both the app (RPT-02) and the command line (CLI-02) show them. The words inside the report are in the bundled `css/i18n/en.css` and are not ours to translate.

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.reports.tests/src/com/archimatetool/reports/html/HTMLReportExporterTests.java` on the corpus model `reports-test`: 5 files in `elements`, 3 in `images`, 3 in `views`, 10 in `objects`, the folders `css`, `elements`, `hints`, `js` and `lib`, and a page for every concept, view and other diagram object. From `tests/com.archimatetool.markdown.tests/src/com/archimatetool/markdown/MarkdownConverterTests.java` carry over the seven tests on HTML: `toDiv_Blank`, `toDiv_Rendered`, `toHtml_Blank`, `toHtml_Rendered`, `toHtml_Softbreak`, `toHtml_NotEscapeHtml` and `toHtml_LinkExternal`, with their exact strings. Add tests for the image map arithmetic, the `hide_from_export` class, escaping, the relationship label, the type names, the order of the steps and stopping halfway.
- **L2 Parity.** For every corpus model, our image map of each view equals `native/Reference/5.12.1/<model>/views/<view id>.json`: the same ids, kinds and rectangles. The pictures are compared as EXP-01 compares them. For the pages: on this spec's branch `scripts/reference.sh` keeps the generated pages of `reports-test` (the index and the model's folder, without the pictures); ours are the same once white space between tags is ignored.
- **L3 UI.** None: no screen. The report's pages are web content and are checked by hand in the click-through.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
