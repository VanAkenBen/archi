# CNV-16 New view, Generate View, duplicate, overview, full screen

Milestone: M4 · Depends on: CNV-07 · Introduces: view creation; overview

## 1. Goal

A modeller makes new views in three ways: an empty ArchiMate view, a copy of an existing view, and a view generated for chosen elements with the elements around them. Each is a command on the document's undo (EDT-01), and the new view is shown at once. Two aids for working in a large view come with it: an overview that shows the whole view small with the visible part marked, and the system's full screen for the window.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate`. Open the same copy in the Java app.
2. Select the Views folder in the tree and choose New > ArchiMate View. A view "New ArchiMate View" appears in that folder, is selected, shows empty in the window, and its name is being edited in the tree. Type a name. Undo removes the view and the window shows what it showed before; Redo brings it back.
3. Select "Layered View" in the tree and press ⌘D. "Layered View (copy)" appears in the same folder and is shown. It looks the same. Move an object in the copy: the original does not change. Rename an element in the copy: the original shows the new name, because both views show the same element.
4. Select two business actors in the tree and choose Tools > Generate View For…. The sheet names both, offers only the viewpoints that allow business actors, and proposes "Generated View for" and the first name. Choose None and OK.
5. The new view shows the two actors in a column at the left, the elements they have relationships with in columns to the right, and the connections between them. Do the same in the Java app with the same choices: the same objects at the same positions, with the same connections.
6. Repeat with "Add all available connections" on: more connections, also between elements that were not selected. Open the sheet a third time: it remembers that choice and the viewpoint.
7. Select an element on a view's canvas and choose Generate View For… from the context menu: the same sheet.
8. Choose View > Show Overview. A small picture of the view shows in the sidebar under the tree with a rectangle for the visible part. Scroll and zoom the view: the rectangle follows. Drag the rectangle: the view scrolls. Show another view: the overview changes to it.
9. Choose View > Enter Full Screen (⌃⌘F). The window fills the screen; hide the sidebar and the inspector with their usual commands; editing, the palette and every shortcut work as before. ⌃⌘F leaves full screen.
10. Save, and open the file in the Java app: the three new views are there with the same content.

## 3. Data model

No new model field. New commands in `ArchimateModel`:

- `NewViewCommand`: adds an empty ArchiMate view to a folder; undo removes it.
- `DuplicateViewCommand`: adds a copy of a view to the folder of the original; undo removes it.
- `GenerateViewCommand`: builds a view for a list of elements, a viewpoint, a name and the all-connections choice, and adds it to the model's Views folder; undo removes it.

New in the app: `OverviewView`, and two app settings that remember the last viewpoint and the all-connections choice of Generate View (kept in the app's own settings, not in the model file).

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- New view: `views/tree/actions/TreeModelViewActionFactory.java` (`getNewObjectActions`, `createNewArchimateDiagramAction`), `views/tree/commands/NewDiagramCommand.java`.
- Duplicate: `views/tree/commands/DuplicateCommandHandler.java` (`DuplicateDiagramModelCommand`), `views/tree/actions/DuplicateAction.java`.
- Generate View: `tools/GenerateViewCommand.java`, `tools/GenerateViewDialog.java`, `diagram/actions/GenerateViewAction.java`, `views/tree/actions/GenerateViewAction.java`, `diagram/ArchimateDiagramModelFactory.java` (what a generated object and connection get).
- Overview: `diagram/OverviewOutlinePage.java`. Its picture is Draw2D's `ScrollableThumbnail`, not in this repo.
- Full screen: `diagram/actions/FullScreenAction.java`.
- Menus and keys: `actions/ArchiActionBarAdvisor.java`, `com.archimatetool.editor/plugin.xml`.

New view, behaviour that must match:

- Offered in the New menu when the tree selection is the Views folder, one of its subfolders, or a view (then the view's folder is used).
- The view is an ArchiMate view named "New ArchiMate View", with no viewpoint and the manual router, added at the end of the folder.
- After the command the view is selected in the tree, shown, and its name is edited in the tree. Undo stops showing it and removes it; redo adds the same view and shows it.

Duplicate, behaviour that must match:

- For any view in the tree: ArchiMate, sketch or canvas. TRE-01 has the same command for elements.
- The copy has everything of the original: objects with their nesting, bounds and appearance, connections with bendpoints, connections on connections, properties, documentation, viewpoint and router. Every object in the copy, and the copy itself, gets a new id. Concepts are not copied: the copy's objects show the same elements and relationships. A view reference in the copy points to the same view as before.
- The name is the original's name, a space and "(copy)". The copy is added at the end of the same folder, selected in the tree and shown.
- Several selected views and elements give one undo step named "Duplicate".

Generate View, behaviour that must match:

- Enabled when the selection holds at least one element: in the tree, or on a canvas through its diagram objects. Relationships and other things in the selection are ignored; an element counts once.
- The sheet offers None and every viewpoint that allows all the selected elements' types; the name "Generated View for" + the first element's name; and "Add all available connections". It opens with the viewpoint used last, if it is offered, else None, and with the last all-connections choice.
- The view goes into the model's top Views folder, with that name and viewpoint.
- Objects, each made as CNV-03 makes a new one (default size, figure, colours):
  - the selected elements in selection order, at x 20 and y 20, 120, 220, … (steps of 100);
  - then the connected elements: for each selected element in turn, the targets of its outgoing and then the sources of its incoming relationships; when such an end is itself a relationship, the elements at that relationship's two ends. Only types the viewpoint allows, each element once, selected ones skipped. They start at x 170, y 20, go down in steps of 80, and after y 660 continue at y 20 with x 150 further: nine to a column.
- Connections:
  - for every pair of objects on the view, one connection per relationship from the first's element to the second's, when all-connections is on or at least one of the two elements was selected;
  - then, for every connection on the view and every object, one connection per relationship that runs from that connection's relationship to the object's element, or from the object's element to it.
- One undo step named "Generate View". After it the view is shown.

Overview, behaviour that must match:

- It shows the view that is in front, whole, scaled to fit the panel with a margin of 3, drawn with the same content as the view without grid and selection.
- A rectangle marks the part visible in the view. Dragging it scrolls the view; scrolling or zooming the view moves and resizes it.

Different on purpose:

- **Full screen.** The Java app moves the canvas alone into a full-screen window with a floating palette and a short list of keys of its own, closed with Esc. Here full screen is the system's full screen of the document window (DESIGN §6: what the system gives, the app takes), so the palette, the menus and every shortcut are simply there. Assumed: nothing of the Java app's own full screen is built.
- **Generate View's key.** The Java app uses ⌘G, which on a Mac is Find Next. Assumed: no shortcut.
- **Where a new view shows.** In the model's window (D-7), as APP-01 shows a view; the Java app opens an editor tab.
- **The overview's place.** The Java app has an Outline panel under its tree. Assumed: a panel at the bottom of the sidebar, shown and hidden by View > Show Overview.
- A generated or duplicated view's labels are laid out by the system (D-12); positions and sizes are the Java app's.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the sheet and the overview, and `ios-localization` for the strings.

- **New > ArchiMate View** in the New menu of TRE-01 (menu bar and tree context menu).
- **Edit > Duplicate, ⌘D**, the command of TRE-01, now also for views.
- **Tools > Generate View For…**, also in the tree's and the canvas's context menus when enabled. A sheet on the window: a line naming the elements, a Viewpoint pop-up, a View Name field, a checkbox "Add all available connections", Cancel and Generate (the default button).
- **View > Show Overview / Hide Overview** (⌥⌘3, the Java app's key for its Outline on a Mac). `OverviewView` is a panel at the bottom of the sidebar; its height can be changed with the standard divider.
- **View > Enter Full Screen** is the system's item; nothing is added.
- **Pointer path:** the menus above; drag in the overview. **Keyboard path:** every command is a menu command; the sheet works with Tab, Space and Return, Esc cancels. The overview is a pointer aid only: with the keyboard the view itself is scrolled (CNV-01), and the overview follows.
- VoiceOver reads the overview as an image, "Overview of" and the view's name, and skips it otherwise. After New, Duplicate and Generate it announces the new view's name.

## 6. Automation

None.

## 7. File compatibility

Writes new views through FMT-02: an `element` of type `archimate:ArchimateDiagramModel` (or the original's type for a copy) in its folder, with `child` and connection elements. Ids are new and have the usual form (MDL-01). The overview and the remembered sheet choices write nothing to the model file. The Java app reads the new views as its own.

## 8. Localization

New strings in the String Catalog: "ArchiMate View", "New ArchiMate View", "(copy)", "Generate View For…", "Generate View", the sheet's labels and its "Generated View for" name pattern, "Show Overview", "Hide Overview", "Overview of %@", and the announcement of a new view. The name pattern and "(copy)" go into model files, so they are the Java app's exact words.

## 9. Tests

- **L1 Unit** (`ArchimateModelTests`):
  - New view: where it goes for a folder and for a view selection; undo and redo keep the same view.
  - Duplicate: carry over `testDuplicateDiagramModel`, `testDuplicateDiagramModel_AddsConnectionsToConnections` and `testCorrectDiagramReferencesAfterDuplicateDiagram` from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/views/tree/commands/DuplicateCommandHandlerTests.java`, with `testCanDuplicateSelection` and `testCanDuplicateObject` if TRE-01 has not.
  - Generate View, on `Archisurance`: the offered viewpoints for a business actor and for a node; positions of one, two and twelve connected elements (the column break); a viewpoint that leaves elements out; connections with and without all-connections; a relationship on a relationship; a relationship from an element to itself; undo. No Java test exists for it.
- **L2 Parity:** for three selections in `Archisurance` the generated view is saved and compared with the view the Java app generates for the same selection and choices: the same objects, bounds and connections, ids aside. The Java app's views are made by hand once and kept as a new corpus model.
- **L3 UI:** with `Archisurance`: New > ArchiMate View makes a row in the tree; ⌘D on a view makes "… (copy)"; the Generate View sheet opens, is filled with the keyboard, and the new view is shown; Show Overview shows the panel. The accessibility audit runs with the sheet open and with the overview shown, in the light and in the dark appearance.
- **L4 Performance:** duplicating a view of `large` (100 objects) and drawing its overview each stay under 100 ms; the overview does not slow a drag on the view below 60 frames per second.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
