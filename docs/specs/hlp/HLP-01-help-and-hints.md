# HLP-01 Help and hints

Milestone: M5 · Depends on: APP-01 · Introduces: help window; Hints panel; the bundled help pages

## 1. Goal

The app carries Archi's own documentation. The user guide opens in a help window with its table of contents. The Hints panel shows a short page about whatever is selected: what a Business Actor is, what a viewpoint is for. Both are the Java app's HTML pages, bundled unchanged and shown in the system's web view. Nothing is fetched from the network.

## 2. Click-through test

1. Help > Archimate Help, or ⌘?. A window opens with the table of contents on the left, "Introduction" selected and its page on the right.
2. Open "The Model Tree" in the contents and choose "Searching and Filtering": the page appears with its pictures. Click a link in the page to another help page: it opens, and the contents follow. Back returns.
3. Click a link to a web address in a page: it opens in the default browser, not in the help window.
4. Open `native/Reference/corpus/Archisurance.archimate`. Window > Hints, or ⌥⌘7.
5. Select a business actor in the tree: the panel's title is "Business Actor" and the page describes it. Select a relationship, a folder, the model: the hint follows each time.
6. Open Layered View and click its background: the hint is "Layered Viewpoint". Select a note, then a group.
7. Point at entries in the palette: the hint follows the entry under the pointer.
8. Turn Pin on and select something else: the hint stays.
9. Switch the Mac to the dark appearance: the help window and the Hints panel are dark and readable.
10. With the Java app beside it (Window > Hints), select a business actor there: same title, same page.

## 3. Data model

In the app, except the hint pages and their index, which RPT-01 also needs and which therefore live in `ArchimateFeatures`.

- `HintIndex`: from a key to a hint's title and file. The key is a type name, for an ArchiMate view followed by its viewpoint id.
- `HelpContents`: the tree of topics, each a label and a page, read from the bundled `toc.xml`.
- Resources, copied unchanged from the Java project: `com.archimatetool.help/help/` (96 pages in `Text/`, 159 pictures in `Images/`, `Styles/style.css`; 4.2 MB), `com.archimatetool.help/toc.xml`, `com.archimatetool.help/hints/` (109 pages and `style.css`) and `com.archimatetool.canvas/help/hints/` (5 pages and `style.css`). Whichever of RPT-01 and this spec is built first adds the hint pages; the other reuses them.

## 4. Java reference

Checked against the baseline `04778f21a`. Hints: `com.archimatetool.help/src/com/archimatetool/help/hints/HintsView.java`; the list of hints in `com.archimatetool.help/plugin.xml` (109 `<hint>` entries) with their titles in `com.archimatetool.help/plugin.properties`, and five more in `com.archimatetool.canvas/plugin.xml`; the key binding in the same `plugin.xml`. Help: `com.archimatetool.help/toc.xml`; the menu in `com.archimatetool.editor/src/com/archimatetool/editor/actions/ArchiActionBarAdvisor.java`. The Java app shows help in Eclipse's help system, which is not in this repository.

Hints, behaviour that must match:

- **Which hint.** The key is the Java class name of the selected object: `BusinessActor`, `AccessRelationship`, `Junction`, `Folder`, `ArchimateModel`, `DiagramModelGroup`, `DiagramModelNote`, `DiagramModelReference`, `DiagramModelImage`, `DiagramModelConnection`, `SketchModel`, `SketchModelActor`, `SketchModelSticky`, and the five canvas classes.
  - A diagram object or connection that shows an element or relationship gives that concept's hint.
  - An ArchiMate view gives `ArchimateDiagramModel` followed by its viewpoint id: 25 viewpoint hints, and `hints/view.html` for a view without one.
  - A note that is a legend gives `DiagramModelLegend`.
  - A palette entry gives the hint of the type it makes.
- **Title.** Above the page stands the hint's title from `plugin.properties`: "Business Actor", "Composition relationship", "Layered Viewpoint".
- **A hint of its own.** A canvas view and a canvas block can carry a hint title and a hint content (CAN-01). A title that is set replaces the standard title. A content that is set replaces the page: it is HTML, shown inside a page that carries the hints' style sheet.
- **No hint:** an empty title and an empty page.
- **Following.** Each new selection in the tree or in a view, and the palette entry under the pointer, sets the hint. The first selected object counts. With Pin on nothing changes.
- **Safety.** Scripts in a page are off, and a page can only load local files; both are settings in the Java app that are off at first.
- **Shortcut:** Window > Hints, ⌥⌘7 on a Mac.

Help, behaviour that must match:

- **Contents.** `toc.xml` is a tree of `<topic label href>` under the title "Archi User Guide": 99 topics, 96 of them with a page, the others only headings for their children. The order and nesting are the file's.
- **Pages** are shown as they are, with their own style sheet and pictures. Links between pages work.

Different on purpose:

- **Dark appearance.** The hints' style sheet has a `dark-mode` class that the Java app switches on by script, and so only when scripts are allowed. We switch it on from the app whenever the appearance is dark. The help pages have no dark style; they get a small style sheet of ours, added by the web view, that sets the background and text to the system's colours. The bundled files stay unchanged.
- A link to a web address opens in the default browser. The app has no network access (D-11), and the Java settings for scripts and outside hosts are not offered.
- Assumed: the pages are shipped as they are. They describe the Java app: its menus, its Preferences and pictures of its windows. Rewriting them for this app is not part of this spec.
- Assumed: the help is a window of ours with the system's web view, not an Apple Help Book. The Hints panel needs the web view anyway, and the pages stay plain files.
- Left out: the help system's full-text search (the Help menu's own search field still finds menu commands), help that opens for the control one is on (the 48 entries of `contexts.xml`), the hint for an entry of the magic connector's menu, and the two cheat sheets (DESIGN.md §3).
- The Hints panel is a floating panel that shows the front model window's selection, like the Navigator (NAV-01), where the Java app docks a tab.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- **Help.** The Help menu's standard first item, "Archimate Help" with ⌘?, opens one window for the app: a sidebar with the contents as a standard outline, the page in the system's web view, and Back and Forward in the toolbar. The window's title is the topic's label. Selecting a topic shows its page; following a link in a page selects its topic when it has one.
- **Hints.** Window > Hints with ⌥⌘7. A utility panel: the title as a headline, under it the web view, and Pin in the toolbar. With no model window open, or no hint, it is empty.
- Both web views get read access to their bundled folder only. If the web view cannot show local pages without the network client entitlement, stop and ask the owner, as in RPT-01.
- The web content is reachable with VoiceOver and the keyboard as web content always is. The pages' own text size follows the web view's zoom (⌘+ and ⌘−) in both windows.

## 6. Automation

None: the Java app has no command-line option for help.

## 7. File compatibility

- No model file is read or written.
- A canvas hint (title and content) is read from the model as MDL-06 holds it. It is HTML from a file that may come from someone else: it is shown with scripts off and without network access.
- The bundled pages are part of the Java project, under its licence (`License.txt` at the repository root). No package is added: the web view is part of macOS.

## 8. Localization

The menu items, the window and panel titles, Back, Forward and Pin, and the 114 hint titles. The help pages, the hint pages and the labels of `toc.xml` are English content from Archi and are not translated here.

## 9. Tests

- **L1 Unit.** `HintIndex`: every element type, relationship type, the junction, folder, model, each kind of diagram object, the sketch and canvas types, each of the 25 viewpoints, a view without viewpoint and the legend has an entry, and every entry's file is in the bundle. `HelpContents`: 99 topics in the file's order, and every page named exists. The one Java test of the bundle, `tests/com.archimatetool.help.tests/src/com/archimatetool/help/cheatsheets/CreateMapViewCheatSheetActionTests.java`, is about cheat sheets and is not carried over.
- **L2 Parity.** None: nothing is written or drawn in a view. That the bundled files equal the Java project's is one test that compares the two folders in the repository.
- **L3 UI.** The help window opens, a topic chosen in the contents changes the window's title; the Hints panel shows the title "Business Actor" for a selected business actor and keeps it with Pin on. The accessibility audit of the help window and of the Hints panel, in the light and the dark appearance; the audit covers our controls, the pages themselves are web content.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
