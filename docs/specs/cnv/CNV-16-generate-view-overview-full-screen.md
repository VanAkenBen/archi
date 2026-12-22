# CNV-16 Generate View, overview, full screen

Milestone: M4 · Depends on: CNV-07, CNV-19 · Introduces: Generate View; overview

## 1. Goal

Generate View makes a view for chosen elements: the elements themselves, the elements they have relationships with, and the connections between them, laid out in columns exactly as the Java app lays them out. It is one command on the document's undo (EDT-01), and the new view is shown at once. Two aids for working in a large view come with it: an overview that shows the whole view small with the visible part marked, and the system's full screen for the window. An empty new view and a copy of a view are made in the tree (TRE-01, TRE-03).

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate`. Open the same copy in the Java app.
2. Select two business actors in the tree and choose Tools > Generate View For…. The sheet names both, offers None and only the viewpoints that allow business actors, and proposes the name "Generated View for" and the first actor's name. Choose None and Generate.
3. A new view is in the top Views folder and is shown. The two actors stand in a column at the left, the elements they have relationships with in columns to the right, nine to a column, with the connections between selected and other elements.
4. Do the same in the Java app with the same choices: the same objects at the same positions, with the same connections.
5. Edit > Undo: the view is gone from the tree and the window shows what it showed before. Redo brings the same view back.
6. Repeat with "Add all available connections" on: there are more connections, also between elements that were not selected. Open the sheet a third time: it opens with that choice and the viewpoint used last.
7. Select one business object and open the sheet: viewpoints that do not allow a business object, such as Organization, are not offered. Choose Information Structure: connected elements of types that viewpoint does not allow are left out of the view.
8. Select an element on a view's canvas and choose Generate View For… from the context menu: the same sheet. Select only a note: the command is disabled.
9. Choose View > Show Overview. A small picture of the whole view shows in the sidebar under the tree, with a rectangle for the visible part. Scroll and zoom the view: the rectangle follows. Drag the rectangle: the view scrolls. Show another view: the overview changes to it.
10. Choose View > Enter Full Screen (⌃⌘F). The window fills the screen; hide the sidebar and the inspector with their usual commands; editing, the palette and every shortcut work as before. ⌃⌘F leaves full screen.
11. Save, and open the file in the Java app: the generated views are there with the same content.

## 3. Data model

No new model field. New:

- `GenerateViewCommand` (`ArchimateModel`): builds a view for a list of elements, a viewpoint, a name and the all-connections choice, and adds it to the model's Views folder; undo removes it, redo adds the same view again.
- `OverviewView` (app): the small picture with the rectangle.
- Three app settings, kept in the app's own settings and not in the model file: the viewpoint and the all-connections choice used last in Generate View, and whether the overview is shown.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- Generate View: `tools/GenerateViewCommand.java` (`createDiagramModel`, `getElementsToAdd`, `addElement`), `tools/GenerateViewDialog.java`, `diagram/actions/GenerateViewAction.java` (from a canvas), `views/tree/actions/GenerateViewAction.java` (from the tree), `diagram/ArchimateDiagramModelFactory.java` (`createDiagramModelArchimateObject`, `createDiagramModelArchimateConnection`: what a generated object and connection get).
- Overview: `diagram/OverviewOutlinePage.java`. Its picture is Draw2D's `ScrollableThumbnail`, which is not in this repo.
- Full screen: `diagram/actions/FullScreenAction.java`.
- Menus and keys: `actions/ArchiActionBarAdvisor.java`, `diagram/ArchimateDiagramEditorContextMenuProvider.java`, `com.archimatetool.editor/plugin.xml`.

Generate View, behaviour that must match:

- **Enabled** when the selection holds at least one element: in the tree, or on a canvas through its diagram objects. Relationships and other things in the selection are ignored; an element counts once, in selection order.
- **The sheet.**
  - A line that names the selected elements, separated by commas.
  - Viewpoint: None, and every viewpoint that allows the type of every selected element, in the order of MDL-04's list. It opens with the viewpoint used last when that is offered, else None.
  - View Name: "Generated View for", a space and the first element's name.
  - "Add all available connections": off the first time, then as left the last time.
- **The view** is an ArchiMate view with that name and viewpoint, added at the end of the model's top Views folder.
- **Objects.** Each is made as CNV-07 makes the object of an element dropped from the tree: default size, figure, colours, text alignment and position.
  - The selected elements, in selection order, at x 20 and y 20, 120, 220, … (steps of 100).
  - Then the connected elements. For each selected element in turn: the targets of its outgoing relationships, then the sources of its incoming ones; when such an end is itself a relationship, the elements at that relationship's two ends. Only types the viewpoint allows; each element once; selected elements are skipped.
  - They start at x 170, y 20 and go down in steps of 80. After y 660 the next one is at y 20 with x 150 further: nine to a column.
  - All objects are children of the view; nothing is nested.
- **Connections,** each made as CNV-07 makes the connection of an existing relationship:
  - for every ordered pair of objects on the view, also an object with itself, one connection per relationship that runs from the first's element to the second's, when all-connections is on or at least one of the two elements was selected;
  - then, for every connection on the view and every object, one connection per relationship that runs from that connection's relationship to the object's element, and one per relationship that runs from the object's element to it.
- **Undo.** One step named "Generate View". After it the view is shown. Undo stops showing it and removes it from its folder; redo adds the same view and shows it. Nothing in the rest of the model changes: no element or relationship is created.

Overview, behaviour that must match:

- It shows the view that is in front, whole, scaled to fit the panel with a margin of 3, with what the view shows but without grid, handles and selection.
- A rectangle marks the part visible in the view. Dragging it scrolls the view; scrolling or zooming the view moves and resizes it. It changes when the view changes.
- With no view shown it is empty.

Different on purpose:

- **Full screen.** The Java app moves the canvas alone into a full-screen window with a floating palette and a short list of keys of its own, closed with Esc. Here full screen is the system's full screen of the document window (DESIGN §6: what the system gives, the app takes), so the palette, the menus and every shortcut are simply there. Assumed: nothing of the Java app's own full screen is built.
- **Generate View's key.** The Java app uses ⌘G, which on a Mac is Find Next. Assumed: no shortcut.
- **A sheet, not a dialog.** The choices are a sheet on the model's window with standard controls (D-2, D-12).
- **Where the view shows.** In the model's window (D-7), as APP-01 shows a view; the Java app opens an editor tab.
- **The overview's place.** The Java app has an Outline panel under its tree. Assumed: a panel at the bottom of the sidebar, shown and hidden by View > Show Overview.
- A generated view's labels are laid out by the system (D-12); positions and sizes are the Java app's.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the sheet and the overview, and `ios-localization` for the strings.

- **Tools > Generate View For…**, also in the tree's and the canvas's context menus (CNV-19) when enabled. A sheet on the window: a line naming the elements, a Viewpoint pop-up, a View Name field, a checkbox "Add all available connections", Cancel and Generate (the default button).
- **View > Show Overview / Hide Overview** (⌥⌘3, the Java app's key for its Outline on a Mac). `OverviewView` is a panel at the bottom of the sidebar; its height is changed with the standard divider. It is drawn by the whole-view drawing of EXP-01 and drawn again after a change of the view, at most once per frame.
- **View > Enter Full Screen** is the system's item; nothing is added.
- **Pointer path:** the menus above; drag the rectangle in the overview. **Keyboard path:** Generate View For… is a menu command, and the sheet works with Tab, Space and Return, Esc cancels. Show Overview is ⌥⌘3. The overview itself is a pointer aid: with the keyboard the view is scrolled (CNV-19), and the rectangle follows.
- VoiceOver reads the overview as an image, "Overview of" and the view's name, and passes over it otherwise. After Generate View it announces the new view's name.

## 6. Automation

None.

## 7. File compatibility

Writes one new view through FMT-02: an `element` of type `archimate:ArchimateDiagramModel` in the Views folder, with `child` and connection elements that point to elements and relationships the model already has. Ids are new and have the usual form (MDL-01). The overview and the remembered choices write nothing to the model file. The Java app reads the view as its own.

## 8. Localization

New strings in the String Catalog: "Generate View For…", "Generate View", "Generate", the sheet's labels, the name pattern "Generated View for %@", "Show Overview", "Hide Overview", "Overview of %@", and the announcement of the new view. The name pattern goes into model files, so it is the Java app's exact wording.

## 9. Tests

- **L1 Unit** (`ArchimateModelTests`, `GenerateViewTests`, on `Archisurance`):
  - the offered viewpoints for a business actor, for a node, and for the two together;
  - positions for one, two and twelve connected elements (the column break after nine);
  - the order of the connected elements: outgoing before incoming, per selected element;
  - a viewpoint that leaves connected elements out;
  - connections with and without all-connections; a relationship whose end is a relationship; a relationship from an element to itself;
  - undo and redo keep the same view and ids; the rest of the model is unchanged.
  - No Java test exists for Generate View.
- **L2 Parity:** for three selections in `Archisurance` the generated view is compared with the view the Java app generates for the same selection and choices: the same elements, bounds and connections, ids aside. The Java app's three views are made by hand once and kept as a new corpus model.
- **L3 UI:** with `Archisurance`: the Generate View sheet opens from the tree, is filled with the keyboard, and the new view is shown and listed in the tree; Show Overview shows the panel and Hide Overview removes it. The accessibility audit runs with the sheet open and with the overview shown, in the light and in the dark appearance.
- **L4 Performance:** generating a view for an element of `large` with all connections, and drawing the overview of a view of `large` (100 objects), each stay under 100 ms; the overview does not slow a drag on the view below 60 frames per second.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
