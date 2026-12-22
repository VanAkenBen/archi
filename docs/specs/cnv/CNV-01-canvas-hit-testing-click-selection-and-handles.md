# CNV-01 Canvas: hit-testing, click selection and handles

Milestone: M4 · Depends on: EDT-01, RND-15, FND-04 · Introduces: Canvas view; hit-testing; click selection; handles

## 1. Goal

The view in the document window becomes a canvas one can work on. A click finds the object or connection under the pointer, a selection is built by clicking, and what is selected shows handles. The selection tells the inspector what to show. Nothing changes the model yet: the specs from CNV-02 on hang their edits on this selection. The marquee, selecting with the keyboard, the context menu and tooltips are CNV-19.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate` and its view "Actor Cooperation view". Open the same view in the Java app beside it.
2. Click an actor. It gets an outline and eight handles, and the inspector shows it. Click a connection: its line is marked, with a handle at each end, and the inspector shows the relationship.
3. Shift-click a second object: both are selected. Command-click the first: it leaves the selection. Click empty space: nothing is selected and the inspector shows the view.
4. Open "Layered View". Click an object that lies inside another: the inner one is selected, not its parent. Click a spot where a connection crosses an object: the connection is selected.
5. Hide the inspector and double-click an object away from its name: the inspector opens and shows it.
6. Select two objects and press Esc: nothing is selected.
7. Zoom to 400% and to 25%: the handles keep their size on screen. Switch to the dark appearance and turn on Increase Contrast: outline and handles stay clearly visible.
8. Hold Space and drag, then drag with the middle mouse button: the view pans and the selection does not change.
9. The window never shows the model as edited: selecting is not an edit.

## 3. Data model

Nothing in the model or the file. New in `ArchimateCanvas`:

- `DiagramCanvasView`: the AppKit view that draws one view with the RND drawing code and takes the pointer and the keyboard. **Assumed:** one AppKit view drawing with Core Graphics and Core Text, hosted in SwiftUI (P6), as FND-04's report recommends; the owner has not confirmed yet. It replaces the read-only display of APP-01.
- `CanvasSelection`: the selected diagram objects and connections of one view, in the order they were selected. The last one is the primary selection. Kept per open view; not saved, not on the undo.
- `CanvasHit`: what lies at a point: a handle, a connection, an object, or the view itself.
- `CanvasTool`: the active tool. This spec has one, `select`; CNV-03 and CNV-05 add the others.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`.

- `D/AbstractDiagramEditor.java`: the selection listener (`hookSelectionListener`) and `selectObjects`.
- `D/ArchimateDiagramEditor.java`: `selectObjects` for a concept.
- `D/AbstractPaletteRoot.java`: the selection tool is the default tool.
- `D/tools/PanningSelectionExtendedTool.java`: panning with the middle button.
- `D/policies/SelectedEditPartPolicy.java`, `D/figures/connections/AbstractDiagramConnectionFigure.java`: how a selected connection is marked.
- `D/editparts/AbstractDiagramPart.java`: the view itself cannot be selected.
- `D/editparts/ArchimateElementEditPart.java`, `D/editparts/DiagramConnectionEditPart.java`, `D/editparts/LeafEditPart.java` (`performRequest`): what a double-click does.

Behaviour that must match:

- **What is on top.** Handles first, then connections, then objects. Among objects a child lies above its parent and a later sibling above an earlier one. This is GEF's layer order, inferred in [diagram-engine.md](../../research/diagram-engine.md).
- **Hit area.** An object is hit anywhere inside its bounds rectangle, whatever its shape: no Archi figure overrides Draw2D's `containsPoint`. What RND-15 hides (a connection implied by nesting, an object the viewpoint hides) cannot be hit or selected. A ghosted object can.
- **The view is never in the selection.** With nothing selected the inspector shows the view (GEF hands the properties the contents part).
- **Primary selection.** The last selected item (`hookSelectionListener`). CNV-10 aligns and sizes to it.
- **Selecting from outside** (`selectObjects`): given a concept, select all its objects or connections on this view; given a view, select the view references to it. Select them, scroll the first one into sight. If none is on the view, clear the selection. CNV-14 and CNV-20 call this.
- **Double-click** on an object or connection, away from its name: show the inspector (Java: the Properties view). A view reference is the exception: CNV-13. On the name: CNV-20.
- **Panning:** dragging with the middle button pans. So does holding Space while dragging (GEF's panning selection tool, not in this repository).

Different on purpose:

- **Modifiers (D-12).** Shift-click and Command-click both add or remove one item, as on a Mac.
- **Handles and marks (D-12, DESIGN §6).** A selected object gets a one-point outline in the accent colour and eight round handles of 8 points; an object that cannot be resized (a junction) gets the outline only. A selected connection gets a handle at each end and a translucent halo in the accent colour along its line. Sizes are in screen points and do not scale with zoom. GEF's handles and the Java app's blue line for a selected connection (a setting, off by default) are not copied. None of this is part of an export or a print.
- **Hit tolerance.** A connection is hit within 4 screen points of its line. Draw2D's own tolerance is not in this repository.
- **No status line.** The Java app shows the primary selection's name in the status bar; the inspector does that here (D-2).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, and `ios-accessibility` for focus and contrast (CLAUDE.md).

- The canvas takes keyboard focus on a click and through full keyboard access, and shows the system focus ring.
- Pointer: click, Shift-click, Command-click; click empty space to clear; double-click for the inspector; Space-drag or middle-button drag to pan.
- Keyboard: Esc clears the selection. Selecting with the keyboard (Tab, ⌘A) is CNV-19, so that this spec stays small; until then the keyboard reaches the objects of a view through the tree and the inspector only. The one table of canvas keys is in CNV-23.
- After an undo or a redo, items that no longer exist leave the selection.
- What VoiceOver hears on the canvas is CNV-18.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

None: selecting changes no model, so the document does not become edited and saving writes the same bytes.

## 8. Localization

None: this spec adds no text.

## 9. Tests

- L1 Unit: hit-testing (child above parent, later sibling above earlier, connection above object, a handle above both, hidden items skipped, the 4-point tolerance at several zoom levels); the selection (add, remove, primary, pruning after an undo); an object that cannot be resized has no handles; `selectObjects` for a concept with two objects on the view, for a view with a reference, and for one that is not on the view. No Java test covers these classes.
- L2 Parity: open Archisurance, select and deselect, save a copy: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2, 3, 5 and 6 of the click-through on Archisurance; the accessibility audit on the window with a selection, light and dark.
- L4 Performance, on a view of `large`: a click is answered within one frame; with every object of the view selected through `selectObjects`, scrolling and zooming stay under 16 ms per frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
