# CNV-01 Canvas: selection, marquee, handles, keyboard

Milestone: M4 · Depends on: EDT-01, RND-15, FND-04 · Introduces: Canvas view; hit-testing; selection; context menu

## 1. Goal

The view in the document window becomes a canvas one can work on. A click finds the object or connection under the pointer, a selection is built with the pointer, a marquee or the keyboard, what is selected shows handles, and a context menu opens on it. Nothing changes the model yet: CNV-02 to CNV-18 hang their edits on this selection. The selection also tells the inspector what to show.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate` and its view "Actor Cooperation view". Open the same view in the Java app beside it.
2. Click an actor. It gets an outline and eight handles, and the inspector shows it. Click a connection: its line is marked, with a handle at each end, and the inspector shows the relationship.
3. Shift-click a second object: both are selected. Command-click the first: it leaves the selection. Click empty space: nothing is selected and the inspector shows the view.
4. Drag from empty space across three objects. A marquee follows the pointer; on release everything it touched is selected.
5. Press ⌘A: all 47 objects and connections are selected. Press Esc: none.
6. Click the canvas, then press Tab four times: the selection steps through four objects in drawing order, a parent before its children. Shift-Tab steps back.
7. Right-click an actor: it becomes the selection and a menu opens. Choose Select Objects of Same Type: every actor on the view is selected.
8. Open "Layered View". Click an object that lies inside another: the inner one is selected, not its parent.
9. Zoom to 400% and to 25%: the handles keep their size on screen. Switch to the dark appearance and turn on Increase Contrast: outline and handles stay clearly visible.
10. Hold Space and drag, then drag with the middle mouse button: the view pans and the selection does not change.

## 3. Data model

Nothing in the model or the file. New in `ArchimateCanvas`:

- `DiagramCanvasView`: the AppKit view that draws one view with the RND drawing code and takes the pointer and the keyboard. **Assumed:** one AppKit view drawing with Core Graphics and Core Text, hosted in SwiftUI (P6); FND-04 has not decided yet. It replaces the read-only display of APP-01.
- `CanvasSelection`: the selected diagram objects and connections of one view, in the order they were selected. The last one is the primary selection. Kept per open view; not saved, not on the undo.
- `CanvasHit`: what lies at a point: a handle, a connection, an object, or the view itself.
- `CanvasTool`: the active tool. This spec has one, `select`; CNV-03 and CNV-05 add the others.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`.

- `D/AbstractDiagramEditor.java`: the root part with its marquee tracker, the selection listener, `selectObjects`, the registered actions.
- `D/ArchimateDiagramEditor.java`: `selectObjects` for a concept.
- `D/AbstractDiagramEditorContextMenuProvider.java`, `D/ArchimateDiagramEditorContextMenuProvider.java`: the context menu.
- `D/AbstractPaletteRoot.java`: the selection tool and the six marquee tools.
- `D/tools/PanningSelectionExtendedTool.java`: panning with the middle button.
- `D/actions/SelectAllAction.java`, `D/actions/SelectSameObjectTypeAction.java`.
- `D/policies/SelectedEditPartPolicy.java`, `D/figures/connections/AbstractDiagramConnectionFigure.java`: how a selected connection is marked.
- `D/figures/MarqueeSelectionFigure.java`: the marquee rectangle.
- `D/editparts/AbstractDiagramPart.java`: the view itself cannot be selected.

Behaviour that must match:

- **What is on top.** Handles first, then connections, then objects. Among objects a child lies above its parent and a later sibling above an earlier one. This is GEF's layer order, inferred in [diagram-engine.md](../../research/diagram-engine.md).
- **Hit area.** An object is hit anywhere inside its bounds rectangle, whatever its shape: no Archi figure overrides Draw2D's `containsPoint`. What RND-15 hides (a connection implied by nesting, an object the viewpoint hides) cannot be hit or selected. A ghosted object can.
- **The view is never in the selection.** With nothing selected the inspector shows the view (GEF hands the properties the contents part).
- **Primary selection.** The last selected item (`hookSelectionListener`). CNV-10 aligns and sizes to it.
- **Select All** (`SelectAllAction`): every object at every depth of nesting, plus each connection that starts or ends at one of them. On "Actor Cooperation view" (id `4165`) of Archisurance that is 47.
- **Select Objects of Same Type** (`SelectSameObjectTypeAction`): take the type of each selected item: for an ArchiMate object or connection the type of its concept, for anything else its own class. Select every object and connection on the view with one of those types. Do nothing when that gives one item or none.
- **Selecting from outside** (`selectObjects`): given a concept, select all its objects or connections on this view; given a view, select the view references to it. Select them, scroll the first one into sight. If none is on the view, clear the selection. CNV-14 calls this.
- **Double-click** on an object or connection, away from its name: show the inspector (Java: the Properties view). A view reference is the exception: CNV-13. On the name: CNV-03.
- **Panning:** dragging with the middle button pans. So does holding Space while dragging (GEF's panning selection tool, not in this repository).
- **Context menu:** the commands of the Java menu, each added by the spec that builds it. The table gives the groups, top to bottom.

| Group | Commands | Spec |
|---|---|---|
| Clipboard | Cut, Copy, Paste, Paste Special | CNV-08 |
| Delete | Delete from View, Delete from Model, Delete from View (keep children); Delete Bendpoints | CNV-09; CNV-06 |
| Object | Rename | CNV-03 |
| Select | Select in Model Tree; Select Objects of Same Type; Generate View For | CNV-14; this spec; CNV-16 |
| Export | Export ▸ View As Image… | this spec, calling EXP-01 |
| Arrange | Order ▸, Position ▸ | CNV-10 |
| View | Connection Router ▸; Viewpoint ▸ | CNV-06; CNV-14 |
| Inspector | Show Inspector (Java: Properties) | this spec |

  A command that does not apply to the selection is left out, as the Java menu leaves out its optional items. A right-click on an item outside the selection selects it first; on empty space the menu is the view's.

Different on purpose:

- **One marquee instead of six tools (D-12).** The Java palette has six marquee tools: objects or connections, touched or fully inside, with or without the connections between them. **Assumed:** one marquee, started by dragging from empty space, that selects every object and connection it touches, as Finder and Keynote do. Shift or Command adds to the selection.
- **Modifiers (D-12).** Shift-click and Command-click both add or remove one item, as on a Mac.
- **Handles and marks (D-12, DESIGN §6).** A selected object gets a one-point outline in the accent colour and eight round handles of 8 points; an object that cannot be resized (a junction) gets the outline only. A selected connection gets a handle at each end and a translucent halo in the accent colour along its line. Sizes are in screen points and do not scale with zoom. GEF's handles, the Java app's blue line for a selected connection (a setting, off by default) and its marching-ants marquee are not copied. None of this is part of an export or a print.
- **Hit tolerance.** A connection is hit within 4 screen points of its line. Draw2D's own tolerance is not in this repository.
- **Undo and Redo are not in the context menu,** as on a Mac; they are in the Edit menu (EDT-01).
- **No status line.** The Java app shows the primary selection's name in the status bar; the inspector does that here (D-2).
- **Arrow keys.** In the Java app they move the selection to a neighbouring object (GEF's key handler). Here they move the selected objects (CNV-02), as in Mac drawing apps, and Tab steps through the objects.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the keyboard path, and `ios-localization` for the menu titles (CLAUDE.md).

- The canvas takes keyboard focus on a click and through full keyboard access, and shows the system focus ring.
- Pointer: click, Shift-click, Command-click, drag a marquee, right-click or Control-click for the menu, double-click for the inspector.
- Keyboard: ⌘A selects all. Esc clears the selection or cancels a marquee in progress. Tab and Shift-Tab step the selection through the objects of the view in drawing order, a parent before its children, and after the last object through the connections. **Assumed:** Tab, because the arrow keys move objects. Every command of the context menu is also in the menu bar, so it can be reached without the pointer: Select All and Select Objects of Same Type in Edit, Show Inspector in View.
- The context menu is a standard `NSMenu`. The marquee is a rectangle filled with the accent colour at low opacity.
- After an undo or a redo, items that no longer exist leave the selection.
- What VoiceOver hears on the canvas is CNV-18.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

None: selecting changes no model, so the document does not become edited and saving writes the same bytes.

## 8. Localization

New strings in the String Catalog: Select Objects of Same Type, Show Inspector, Export, View As Image…. Select All is the system's.

## 9. Tests

- L1 Unit: hit-testing (child above parent, later sibling above earlier, connection above object, hidden items skipped, the 4-point tolerance at several zoom levels); the selection (add, remove, primary, pruning after an undo); the marquee; Select All; Select Objects of Same Type. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/actions/SelectAllActionTests.java` (47 items).
- L2 Parity: open and save Archisurance after selecting: the bytes equal `saved.archimate`.
- L3 UI: steps 2 to 7 of the click-through on Archisurance; the accessibility audit on the window with a selection, light and dark.
- L4 Performance, on a view of `large`: Select All and a marquee across the whole view stay under 16 ms per frame; a click is answered within one frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
