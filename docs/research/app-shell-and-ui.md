# Application shell and non-diagram UI

Research of 2026-12-21 on the Java source at upstream commit `04778f21a`. `E/` means `com.archimatetool.editor/src/com/archimatetool/editor/`. Everything is *Verified* by reading code unless marked *Inferred*. The contents of preference pages and dialogs come from class lists and their `messages.properties`, not from reading every layout method.

This is the feature checklist for everything around the diagram canvas.

## 1. Window and workflow

- **Windows:** one workbench window with one perspective (`E/perspectives/MainPerspective.java`): Models tree top left, Outline and Navigator bottom left, Properties at the bottom, editor tabs in the centre, an optional detached palette on the right. There is no New Window; on Windows and Linux a second launch exits (`E/Application.java`).
- **Several models at once:** `E/model/impl/EditorModelManager.java` keeps the list. Each model has its own undo stack and its own image store. It announces created, opened, loaded, removed, saved, undo-stack changes and model changes, with batch start and end markers.
- **Open:** a file dialog (`*.archimate`, `*.xml`), Open Recent, dropping a file on empty tree space, or from the OS. Loading asks first for a newer-version file or one with tolerated errors, and can open up to N views automatically.
- **Save:** the integrity check, an optional `.bak`; Save As refuses a path another open model uses. Close and Quit ask Yes/No/Cancel per unsaved model. Unsaved shows as `*` in the tree.
- **Diagram tabs:** `E/ui/services/EditorManager.java` opens ArchiMate and Sketch editors; other kinds come through the `diagramEditorFactory` extension point (canvas). Editors can be split.
- **Kept between launches:**
  - `models.xml`: the paths of the open models.
  - The workbench file: layout, open editor tabs, expanded tree nodes (`E/views/tree/TreeStateHelper.java`).
  - The preference store: about 100 keys in `E/preferences/IPreferenceConstants.java`, plus recent files, folder filters and search filters.
  - Dialog sizes.
  - On macOS the settings live in `~/Library/Application Support/Archi`, user data in `~/Documents/Archi` (`com.archimatetool.editor.product/archi.product`).
- **Opening from the OS:** files are queued and opened when the event loop is idle (`E/OpenDocumentHandler.java`).
- **Reset:** "Reset Archi to Defaults" deletes the layout or all settings on restart (`E/WorkbenchCleaner.java`).

## 2. Model tree (`E/views/tree/`)

- **Structure:** models; then the fixed top-level folders (Strategy, Business, Application, Technology, Motivation, Implementation & Migration, Other, Relations, Views); then user sub-folders; then concepts and views. A relationship reads "name (source - target)".
- **Sorting:** folders first, top-level order fixed, locale collation, optional alphanumeric sort.
- **Decorations:** italic for concepts on no view, bold for search hits, grey for concepts the active view's viewpoint does not allow, specialization icons, labels from a parent folder's label expression.
- **Search bar** (`search/SearchWidget.java`, `SearchFilter.java`): name, documentation, property values, chosen property keys, concept types per layer, specializations, views only; show all folders, match case, regular expression, live or on Return.
- **View menu:** hide or show each top-level folder; drill-down (Go Into, Back, Home); expand and collapse.
- **Commands:** New per folder type (folder, concepts, specializations, ArchiMate view, Sketch view); delete, which cascades to relationships and diagram references and warns; duplicate (elements and views); rename in place; cut and paste as move only; Generate View; Set Concept Type; Properties.
- **Drag and drop** (`TreeModelViewerDragDropHandler.java`): move inside one model and the same top-level folder; not models or system folders; not a folder into its own descendant. `.archimate` files dropped on empty space open. The tree is also the drag source for diagrams.
- **Sync:** "Link to View" keeps the selection in step with all open diagrams (`TreeSelectionSynchroniser.java`). The status bar shows the selection path; the window title shows the model file.
- **Navigator view** (`E/views/navigator/`): the relationships of the selected element as a tree, outgoing or incoming, with pin and drill-down.

## 3. Properties view

Eight tabs and 42 sections (`plugin.xml`, `E/propertysections/`). Each section says which types it applies to; multi-selection is supported.

- **Main:**
  - Model: name, file, purpose.
  - Concept: name, documentation with Markdown edit and preview.
  - Specialization.
  - Access type, association directed, influence strength, junction type.
  - View: name, documentation, viewpoint.
  - Plain connection, group, note text, folder, sketch actor and sticky.
  - Locked.
  - Image object: its image.
- **Properties:** a key/value table with suggestions from the model, New, New Multiple, Remove, Manage, sort, drag to reorder, open a URL.
- **Analysis:** Used in Views; Model Relations.
- **Legend** (for legend notes): concepts shown, colour scheme, rows per column, offset, sort.
- **Appearance:**
  - Fill colour, gradient and opacity.
  - Line colour and width (or derived from the fill), line opacity and style, border colour.
  - Icon colour, font and font colour, text alignment and position.
  - Group and note border type.
  - The view's connection router; the sketch background.
  - Connection: show label, label position, line style and arrowheads (plain connections).
  - Junction: hide arrowheads.
- **Label:** the label expression.
- **Figure:** choose the alternate figure.
- **Image:** a custom image at nine positions or as fill; show the icon (if no image, always, never); image source (specialization or custom).

## 4. Preferences (13 pages, `E/preferences/`)

- **Appearance:** theme (with automatic light or dark), status bar, unsaved-tab marker.
  - Colours: default fill per element, folder and line colours, import and export of a colour scheme, derived line colours, save defaults in the model.
  - Fonts: six UI font roles, the diagram default, Mac scaling.
- **Diagram:** grid size, margin, palette state, tooltips, edit the name on create, specializations in the palette, resize behaviour, Paste Special behaviour, four viewpoint options.
  - Appearance: default size, word wrap, text alignment and position, gradient, sketch background.
  - Default figures.
  - Legend: labels and defaults.
- **Connections:** antialias, orthogonal anchors, curves, line jumps, label background, highlight when selected, reconnect warning, the magic connector's order.
  - Nested elements: which relationships nesting creates.
- **General:** open views on load, backup on save, recent-files size, tree options, delete warning, label expressions in Analysis, animation, image export scale, browser options.
- **System:** network proxy, key bindings, help browser, secure storage.
- The canvas, validator and Jasper plug-ins add one page each.

## 5. Menus and dialogs (`E/actions/ArchiActionBarAdvisor.java`, `plugin.xml`)

- **File:** New (Empty Model, plus what plug-ins add), Open, Open Recent, Open View, Close Model, Close View, Close All Views, Save, Save As, Print, Import, Export, Report (the last three filled by plug-ins), Properties, Quit.
- **Edit:** Undo, Redo, Cut, Copy, Paste, Paste Special, Delete, Duplicate, Rename, Select All, Find/Replace, Preferences.
- **View:** only while a diagram is active.
- **Tools:** Generate View For, Properties Manager, Specializations Manager.
- **Window:** Models, Properties, Outline, Navigator, Palette, split editor, Reset Window Layout, toolbar, Full Screen, navigation between views and panes.
- **Help:** Welcome, Help Contents and Search, Manage Plug-ins, Open User Data Folder, Donate, Check for Updates, Reset to Defaults, ArchiMate Relationships, About.
- **Toolbar:** New, Open, Save, Undo, Redo, Cut, Copy, Paste, Delete, view toggles.
- **Keys:** an own scheme with about 20 bindings, a diagram-only context, editable by the user.
- **Dialogs:**
  - Relationships matrix: `E/ui/dialog/RelationshipsMatrixDialog.java`.
  - User Properties Manager (rename and delete keys across the model, with usage counts): `E/propertysections/UserPropertiesManagerDialog.java`.
  - Specializations Manager (name, restricted type, image, number of uses): `E/tools/ProfilesManagerDialog.java`.
  - Image Manager (a gallery of the images in all loaded models, or from a file): `E/propertysections/ImageManagerDialog.java`.
  - Find/Replace (scope, direction, case, whole word, folders, relations): `E/ui/findreplace/`.
  - Generate View (name, viewpoint, add connections).
  - About; the Welcome page (`com.archimatetool.editor/intro/`).

## 6. Per-type presentation data (`E/ui/factory/`)

- 83 providers: 61 elements, 11 relationships, 8 others (model, view, folder, note, group, view reference, image, plain connection), 3 sketch. Canvas adds 10.
- Each gives the type, its edit part and figure class, default name, icon, and which features it exposes.
- Graphical ones add default fill and line colour, default size (120 by 55 or the user's preference), default text alignment and position, whether it has an icon.
- Element ones add whether an alternate figure exists.
- The layer colours are constants in `elements/AbstractArchimateElementUIProvider.java`.

In Swift this is one table keyed by type, not 83 classes.

## 7. Label expressions (`E/ui/textrender/`)

- **Form:** `$prefix{expression}`, prefix optional. The text is re-evaluated until it stops changing (at most 10 passes), so expressions nest. Escapes: `\n`, `\:`, `\\`.
- **Prefixes:** `model`, `view`, `mfolder`, `vfolder`, `parent`, `source`, `target`, and `<connection or relationship type>:source|target` for linked objects.
- **Expressions:** `name`, `documentation` or `doc`, `type`, `specialization`, `property:KEY`, `properties`, `propertiesvalues`, `properties:SEP:KEY`, `content`, `strength`, `accessType`, `viewpoint`, `if:COND:THEN[:ELSE]`, `nvl:VALUE:ALT`, `wordwrap:N:TEXT`.
- **Used on:** ArchiMate diagram objects and connections (not junctions), notes, groups, view references, plain connections, folders.
- 127 Java tests pin this language down ([tests-and-fixtures.md](tests-and-fixtures.md) §1).

## 8. Plug-in management (`E/p2/`)

- Install: choose a `.archiplugin` (a zip with the marker entry `archi-plugin`); it is unpacked into the user's dropins folder; older versions are removed on exit; the app asks to restart.
- Uninstall: deleted on exit. The list shows name, version, id, provider and location.
- Update check: read a version from a URL, compare, offer to open the download page. No automatic update.
- The `P2*` dialog and handlers are dead code.

## 9. Themes and assets

- `com.archimatetool.editor.themes`: Basic, Light, Dark, System, High Contrast; Eclipse CSS plus small Archi sheets.
- Dark mode is detected from the system; some icons are swapped in code.
- Assets: 332 PNG icons, 158 of them at 2x, no SVG.
- Font scaling is Mac only: diagram font height times 96/72 (`E/ui/FontFactory.java`), behind a preference. The default diagram font on the Mac is Lucida Grande 9 (scaled) or 12; on Windows Segoe UI 9. *Inferred:* the native client must apply the same scaling to lay text out like the Java app on a Mac.
- Custom widgets: a grid with a column selector (the matrix dialog) and a gallery (the image manager), both from Nebula; colour and font choosers; a styled text control with links and hint text; a Markdown control that is an embedded browser.

## 10. Cross-cutting

- **Undo and redo:** one stack per model; the tree and Properties use the active model's stack.
- **Clipboard:** `E/ui/LocalClipboard.java`, inside the app only; images are copied to the system clipboard.
- **Text:** 42 message classes with `messages.properties`; about 1,300 keys in the editor bundle and about 2,100 in the repo; English only. Translations are separate language packs made by `other/com.archimatetool.nls`.
- **Help:** 69 context-help ids; objects can supply their own hint text.
- **Secure storage:** proxy credentials only.
- **Extension points declared (7):** `exportHandler`, `importHandler`, `objectUIProvider`, `diagramEditorFactory`, `compatibilityHandler`, `imageExportProvider`, `labelProvider`. In this repo only canvas and `export.svg` use them.

## 11. Hard to port

- **Plug-ins:** the extension registry and OSGi. Existing Java plug-ins cannot load in a Swift app, including jArchi (scripting) and coArchi (collaboration), which live outside this repo.
- **The workbench:** dockable and detachable views, split editors, quick switch, saved layouts.
- **The document model:** many models in one window with one undo stack each, against one window per document on Apple platforms. This needs a decision (open question 3 in the README).
- **Properties:** a tabbed framework with a filter per section and multi-selection.
- **Commands:** retargetable global actions and user-editable key bindings.
- **Help and web:** Eclipse help, the Welcome page, the CSS theme engine, embedded browsers.
- **Workarounds a native app drops:** `WorkbenchPatcher`, `WorkbenchCleaner` and `-cleanConfig`, the instance lock, `MacOSReflect`, the row-height switch, the Edge switch, the Mac menu clean-up, redraw suppression, proxy preferences, Equinox secure storage.
