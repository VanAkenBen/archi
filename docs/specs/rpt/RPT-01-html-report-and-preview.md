# RPT-01 HTML report and preview

Milestone: M5 · Depends on: EXP-01, APP-01 · Introduces: report generator; the bundled web files; preview window

## 1. Goal

A model is written as a set of web pages that anyone can read in a browser without the app: a tree of the model, a page per element, relationship and view, and a picture of every view on which the objects can be clicked. The pages are the Java app's report: its web files are reused unchanged and its generated pages are produced by our own code. The report can be exported to a folder or previewed in a window.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate`.
2. Tools > Preview HTML Report. A window titled "Report Preview: Archisurance" shows the report: the model tree on the left, the model's purpose in the middle.
3. In the tree open Views and click Layered View: its picture appears. Click an object in the picture: its page opens in the lower left with documentation and properties. Open the Elements tab under the picture: every object of the view is listed.
4. Click the information symbol beside an element's type: the hint for that type opens.
5. Close the preview. File > Report > HTML…, choose an empty scratch folder. A progress sheet runs through the views and the report opens in the default browser, where steps 3 and 4 work the same.
6. Make the same report with the Java app (File > Report > HTML…) in another folder. Both folders have the same files in `<model id>/elements`, `objects`, `views` and `images`. Open the same view page in both: same tables, and the same clickable areas on the picture.
7. Export to the folder of step 5 again: the app asks whether to overwrite, because the folder is not empty.

## 3. Data model

- `HTMLReportExporter` in `ArchimateFeatures`: a model, a target folder and the name of the index file. It works on a copy of the model, reports progress per view and can be cancelled.
- Resources of the target, copied unchanged from the Java project: the 20 files of `com.archimatetool.reports/templates/html/` and the hint pages of `com.archimatetool.help/hints/` and `com.archimatetool.canvas/help/hints/`. HLP-01 uses the same hint pages.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.reports/`: `src/com/archimatetool/reports/html/HTMLReportExporter.java`, `BoundsWithAbsolutePosition.java`, `HTMLReportHandler.java`, `PreviewHTMLReportHandler.java`, `messages.properties`; the templates `templates/st/modelreport.stg` (the index page), `templates/st/frame.stg` (every other page) and `templates/st/main.stg`; the web files in `templates/html/`. Markdown is `com.archimatetool.markdown/src/com/archimatetool/markdown/MarkdownConverter.java`.

Behaviour that must match:

- **The folder.**
  - `css/`, `js/`, `lib/`, `elements/empty-element.html`: the web files, copied.
  - `hints/`: the hint pages of both bundles, in one folder.
  - `<model id>/elements/model.html` and `<id>.html` for every element and relationship in every folder.
  - `<model id>/objects/<id>.html` for every diagram object that is neither an ArchiMate object nor a view reference: notes, groups, images, sketch and canvas objects.
  - `<model id>/views/<id>.html` and `<model id>/images/<id>.png` for every view: ArchiMate, sketch and canvas.
  - `index.html`. For a preview the index is named `preview-<model id>.html`.
  - All pages are UTF-8.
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
- **Markdown.** Purpose and documentation are converted from Markdown to HTML inside `<div class="markdown-body">`, with links that open in a new tab, and put in the page unescaped. Note text is not converted; it is escaped and the page's script turns addresses in it into links.
- **Pictures.** Each view at scale 1 with a margin of 10, written at the screen's pixel scale.
- **Image map.** One rectangle per diagram object: its bounds times the pixel scale, cut to whole numbers, plus the offsets of its parents, minus the top left of the drawn area. Children come before their parent, so the innermost object gets the click. An ArchiMate object links to its element's page, a view reference to the view's page, anything else to its object page.
- **Export.** Asks for a folder and remembers it; asks "'…' is not empty. Are you sure you want to overwrite it?" when it has content; shows progress ("Copying files…", "Copying hints…", "Creating files…", "Generating View 3 of 17: …", "Finalising…") with Cancel; then opens `index.html` in the system's browser.
- **Preview.** Writes the report into a folder of the app's own, shows it in a browser inside the app under the title "Report Preview: " and the model's name, and removes the files when the app quits.

Different on purpose:

- The three StringTemplate files are not used. The pages are built in Swift and must be the same as the Java app's apart from white space between tags.
- The text inside the pictures is drawn in our font and wrapped by the system (D-12), as in every view.
- Assumed: pictures are always written at 2 pixels per unit, the scale of the reference output, also from the command line, where there is no screen.
- The export folder comes from an open panel and is not remembered (D-11).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Report > HTML… and Tools > Preview HTML Report, where the Java app has them; the preview is also in the tree's context menu. No shortcuts.
- Export: an open panel that chooses a folder; a standard alert before writing into a folder that is not empty; a sheet with a progress bar, the current step and Cancel; then the index page opens in the default browser. An error gives a standard alert, "Error exporting" and the message.
- Preview: a window of its own per model, holding the system's web view and nothing else, with a Reload button in its toolbar that makes the report again. The files go into the app's caches folder inside the sandbox and are removed when the window closes.
- The app has no network entitlement (D-11), and the report needs none: every file is local. If the web view blocks scripts between the report's frames for files on disk, the preview folder is served to it through the web view's own URL scheme handler. If it cannot show local pages at all without the network client entitlement, stop and ask the owner.
- Links to web addresses in documentation open in the default browser, not in the preview.

## 6. Automation

None here. CLI-02 adds `--html.createReport` on `HTMLReportExporter`. The generator and its resources live in the package for that reason.

## 7. File compatibility

- Reads the open model and does not change it: it works on a copy.
- Writes a folder of web pages and pictures. No model file is written.
- Bundled web files, as the Java app ships them: jQuery 3.7.1 (MIT), jQuery UI 1.13.2 (MIT), jQuery UI Layout 1.4.4 (MIT or GPL), Bootstrap 3.4.1 with the Bootswatch Yeti theme (MIT), AlaSQL 0.4.5 (MIT), imageMapResizer 1.0.3 (MIT), url-polyfill (its file names no licence; to check before a release), and eight files of Archi's own. No Swift package is added: Markdown comes from APP-02 and the web view is part of macOS.

## 8. Localization

The two menu items, the panel's message, the alerts, the progress steps and the preview's title. The words inside the report are in the bundled `css/i18n/en.css` and are not ours to translate.

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.reports.tests/src/com/archimatetool/reports/html/HTMLReportExporterTests.java` on the corpus model `reports-test`: 5 files in `elements`, 3 in `images`, 3 in `views`, 10 in `objects`, the folders `css`, `elements`, `hints`, `js` and `lib`, and a page for every concept, view and other diagram object. Add tests for the image map arithmetic, the `hide_from_export` class, escaping, the relationship label and the type names.
- **L2 Parity.** For every corpus model, our image map of each view equals `native/Reference/5.12.1/<model>/views/<view id>.json`: the same ids, kinds and rectangles. The pictures are compared as EXP-01 compares them. For the pages: on this spec's branch `scripts/reference.sh` keeps the generated pages of `reports-test` (the index and the model's folder, without the pictures); ours are the same once white space between tags is ignored.
- **L3 UI.** The preview window opens for a test model and its web view shows the model's name; the export writes `index.html` into a folder in the test's container. The accessibility audit of the progress sheet and of the preview window's own controls, in the light and the dark appearance. The report's pages are web content and are not audited here.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
