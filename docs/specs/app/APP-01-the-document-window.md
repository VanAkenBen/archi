# APP-01 The document window

Milestone: M2 · Depends on: EXP-01, FMT-03, FMT-04, FMT-05 · Introduces: the document type; the window with the tree, the views and room for the inspector; zoom and scroll; the background of a sketch view on screen; read-only

## 1. Goal

The app becomes a real Mac document app. A `.archimate` file opens in its own window (D-7): the model tree in a sidebar, and in the middle the view that is selected, drawn by the code of EXP-01, with zoom and scroll. A sketch view is shown on its paper or cork. Nothing can be changed or saved yet; that starts with EDT-01. This replaces the placeholder window of FND-01, and it is the first build in which the owner can open any model and look at every view next to the Java app.

## 2. Click-through test

1. In Xcode run the scheme Archimate. The system's open panel appears. Choose `native/Reference/corpus/Archisurance.archimate`.
2. A window opens with the file's name as its title. The sidebar lists nine folders in this order: Strategy, Business, Application, Technology & Physical, Motivation, Implementation & Migration, Other, Relations, Views. The middle says that no view is selected.
3. Open Business. Its five folders come first, in alphabetical order (Actors, Functions, Information, Processes, Products). Open Relations: one row reads "call (phone - Customer)", the relationship's name and its two ends; a relationship without a name shows its type there. Each row has the icon of its type.
4. Open Views and select "Layered View". The view is drawn in the middle and the window's subtitle shows its name. Open the same view in the Java app beside it: same boxes, lines and colours; the text is in the system font (D-12).
5. Pinch to zoom in and out. Choose View → Zoom In until it stops at 800 %, View → Actual Size (Command-0), View → Zoom to Fit. Text and lines stay sharp at every size. Scroll with two fingers.
6. Select an element in Business. The view stays; only the selection moves.
7. Choose File → Open and open `native/Reference/corpus/large.archimate`. It gets its own window. Select "View 01": it is there at once and scrolls smoothly.
8. Open `native/Reference/corpus/sketch-backgrounds.archimate` and select "Brown paper": the objects lie on brown paper that fills the whole middle and grows with the zoom. "Cork" lies on cork, "No background" on white. The Java app shows the same three.
9. Open `native/Reference/corpus/compatibility_test2.archimate`. An alert says the model cannot be opened; no window opens.
10. Try to type, drag or delete: nothing changes, and File → Save is not offered.
11. Switch the Mac to the dark appearance: sidebar and toolbar follow, the view keeps its white ground. Turn on VoiceOver: it reads the rows of the sidebar with name and type, and the view by its name.

## 3. Data model

- `ArchimateDocument` (app): the open model and its images, read by FMT-01, FMT-03, FMT-04 and FMT-05. Opened for viewing only.
- `TreeNode` (package, no UI): a row of the sidebar: a folder, a concept or a view, with its label, its type and its sorted children.
- `ZoomLevels` (package, no UI): the ten steps, the next and the previous step, and the scale that fits a view in a given size.
- The type of the document: identifier `io.github.vanakenben.archimate.model`, extension `archimate`. *Assumed:* this spec declares only what the document scene needs to open a file; APP-03 finishes the declaration.
- Two pictures in the app's asset catalog: the brown paper and the cork, copied from `com.archimatetool.editor/img/br_paper.jpg` (512 by 512) and `cork.jpg` (400 by 400).

Nothing is added to the model. The background of a sketch view is its `background` attribute (MDL-06): 0 none, 1 brown paper, 2 cork; 1 when the file does not say.

## 4. Java reference

What is carried over is how one gets around (D-12), not the look. Under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `perspectives/MainPerspective.java`: one window for all open models; the Models tree at the left, the open views as tabs in the middle, Properties below.
- `actions/OpenModelAction.java`, `OpenDocumentHandler.java`, `model/impl/EditorModelManager.java` (`loadModel`): opening.
- `views/tree/TreeModelViewer.java`, `TreeModelView.java`, `ui/ArchiLabelProvider.java`: the tree.
- `diagram/AbstractDiagramEditor.java`, `diagram/actions/ZoomNormalAction.java`, `diagram/tools/PinchZoomGestureHandler.java`: zoom.
- `diagram/sketch/SketchEditor.java`, `diagram/sketch/BackgroundImageLayer.java`, `ui/IArchiImages.java`: the background of a sketch view.
- `com.archimatetool.editor/plugin.xml`: the shortcuts.

**Opening**

- File → Open Model (Command-O), Open Recent, a file dropped on the tree, a file opened from Finder.
- A file that is already open is not opened twice.
- A file that cannot be read gives "Cannot open '<file>'. This model is unsupported." or "…is incompatible", with the reason.
- A model of a later version asks: "'<file>' is a later version model (<version>). Are you sure you want to continue opening it?" A model with unknown but harmless content asks the same kind of question and lists what is unknown.
- No view is opened by itself (`OPEN_DIAGRAMS_ON_LOAD` is false).

**The tree**

- Under a model come its top-level folders, in the order of the file. They are not sorted.
- In a folder the folders come first, then the concepts or views. Each group is sorted by label with the system's rules for the current language.
- A label is the name, with line breaks turned into spaces. A blank name shows the type's display name. A relationship reads `name (source - target)`.
- Every row has the icon of its type.
- Double-click or Return on a view opens it; on anything else it brings up Properties.

**Views.** Open views are tabs; several can be open; Close View and Close All Views close them. Open View (Shift-Command-O) opens the view selected in the tree.

**Zoom and scroll**

- Ten levels: 25, 50, 75, 100, 150, 200, 300, 400, 600 and 800 %. Zoom In and Zoom Out go one level.
- The toolbar's zoom menu adds fit all, fit width and fit height.
- Actual Size is Command-0. Command with the scroll wheel zooms, a pinch zooms, and the point under the pointer stays where it is.
- A view can have negative coordinates and scrolls in every direction.

**Background of a sketch view**

- The sketch editor puts a layer behind everything else and fills it with one picture, repeated: `img/br_paper.jpg` for 1, `img/cork.jpg` for 2, nothing for 0.
- The layer is among the layers that zoom, so the paper grows and shrinks with the view, and it covers the whole editor, not only the part with objects.
- Each tile is drawn at its own size, one picture pixel per unit.
- The layer is not among those a picture is made from: the Java app's exported pictures and its report show a sketch view on white (EXP-01, APP-05).

**Different on purpose**

- One window per model (D-7), not one window with every model in one tree. The model itself is not a row; the window stands for it.
- The Java app remembers which views were open and which folders were expanded. That is APP-04.
- *Assumed:* the middle shows one view at a time, the one selected in the sidebar, and selecting it is enough to show it. That is how a Mac sidebar works, and it keeps Return free for renaming in EDT-01. The Java app's tabs of open views, Open View, Close View and Close All Views have no counterpart yet.
- *Assumed:* a view keeps a white ground in the dark appearance, because the colours inside a view follow the Java app (D-9).
- *Assumed:* the tiles of a sketch background start at the view's origin. In the Java app they start at the corner of the scrolled area, which moves as the view grows.
- Export As Image and Copy As Image are APP-05; the view's context menu is CNV-19. Search, filters and decorations of the tree are TRE-02, its sorting options and Go Into TRE-04; the inspector is APP-02; changing a sketch view's background is SKT-01; nothing is edited before EDT-01.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, `ios-localization` for the String Catalog, and `building-document-based-swiftui-applications` for the document scene.

- **Scene.** A document scene that opens `.archimate` files for viewing. The system gives File → Open, Open Recent, the title with the file's name and icon, window tabs, full screen and one window per file. The placeholder window and its strings go.
- **Sandbox** (D-11): the app reads the file the user chose and nothing else. A model with images is one file, so no second permission is needed.
- **Window.** A standard split view: the sidebar, and the content. The content is laid out so that APP-02 can attach the standard inspector at its right; this spec shows none.
- **Sidebar.** A standard outline with disclosure triangles, single selection, type-to-select and arrow keys. A row is an icon and the label. Concepts get their ArchiMate icon, drawn by the icon code of RND-04 to RND-07 and RND-14 (DESIGN.md §6); folders and views get system symbols. Selecting a view shows it; selecting anything else leaves the content as it is.
- **Content.** *Assumed (P6; FND-04 recommends it, the owner has not confirmed):* one AppKit view that draws the view with `ViewRenderer` (EXP-01) through Core Graphics, inside a standard scroll view that magnifies from 25 % to 800 %. Pinch, two-finger scroll and smart zoom are the scroll view's own. The scrollable area is the view's extent. The ground fills the whole content area: white, or for a sketch view its paper or cork, repeated and scaled with the zoom. With no view selected the content shows the standard empty state, "No View Selected".
- **Menus.** View gets Zoom In (Command-Plus), Zoom Out (Command-Minus), Actual Size (Command-0) and Zoom to Fit (Command-9, as in Preview; the Java app has no shortcut for it). They are disabled while no view is shown. Show and Hide Sidebar is the system's.
- **Toolbar.** The sidebar button, and a zoom menu that shows the current percentage and offers the ten levels, Zoom to Fit, Zoom to Width and Zoom to Height. The subtitle of the window is the name of the view shown.
- **Alerts.** Standard alerts with the Java app's wording: a model that cannot be opened (one button); a later version and unknown content (Open and Cancel, Cancel as default).
- **Accessibility.** Sidebar rows speak their label and their type. The drawn view is one element: its name, and as value the number of objects and connections; its objects become elements in CNV-18. Every command is in a menu and reachable with the keyboard; with the focus on the view, the arrow keys, Page Up and Page Down scroll it. The paper and the cork are decoration and are not announced.

## 6. Automation

None.

## 7. File compatibility

Reads `.archimate` files, plain and archive, old and new, through FMT-01, FMT-03, FMT-04 and FMT-05. Writes nothing to a model file: the file on disk keeps its bytes and its date. The Java app can have the same file open at the same time.

This spec adds the corpus model `sketch-backgrounds.archimate`, written by hand, and its reference output from `scripts/reference.sh --model sketch-backgrounds`: three sketch views, "No background" (`background="0"`), "Brown paper" (no attribute) and "Cork" (`background="2"`), each with one sticky and one actor. The corpus has three sketch views and all are on brown paper.

## 8. Localization

Into the app's String Catalog: the four zoom menu items, the zoom menu's three fit items and its percentage format; "No View Selected" and its one line of help; the three alerts on opening with their buttons; and the spoken descriptions of a sidebar row and of a view, the last with plural forms for objects and connections. The two placeholder strings of FND-01 are removed.

## 9. Tests

- L1 Unit, carried over: `testGetLabel` and `testGetDefaultName` of `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/ArchiLabelProviderTests.java`. The Java tests have none for the tree's order.
- L1 Unit, new: the rows of `Archisurance`: nine top-level folders in file order; Business's folders before its elements, both sorted; the 17 views sorted by name; a relationship's label; a label with a line break; a blank name. `ZoomLevels`: next and previous at every level and at both ends; the three fits. The tile rectangles of a background for a visible area, at 100 % and at 200 %.
- L2 Parity: none new. The window draws with the code EXP-01 checks.
- L3 UI, on `Archisurance`, opened through a launch argument that only the UI test uses: nine rows; open Views; select "Layered View"; the content is no longer empty and the subtitle is the view's name; Zoom In shows 150 %, Actual Size 100 %; selecting an element keeps the view. A second test opens `compatibility_test2` and expects the alert. A third opens `sketch-backgrounds` and compares the colour of one pixel of empty ground in each of its three views with the paper, the cork and white.
- Apple's accessibility audit runs on the empty window, on the window with a view, on a sketch view on its paper and on the alert, each in the light and in the dark appearance (CLAUDE.md).
- L3: after opening and closing `Archisurance` the file has the same bytes and the same modification date.
- L4 Performance, on `large`: the window with its sidebar is there in under 1 s; selecting "View 01" draws it in under 200 ms; scrolling and zooming stay under 16 ms per frame (the targets of FND-04), also on a sketch view with its paper.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
