# CNV-02 Move and resize; grid and snapping

Milestone: M4 · Depends on: CNV-01 · Introduces: Move, resize; grid; snap to grid and to geometry

## 1. Goal

Selected objects can be moved and resized with the pointer and with the keyboard, each drag one step on the document's undo. A grid can be shown, and while dragging an object snaps to the grid and to the edges and centres of its neighbours. An object stays in the parent it has; moving it into another object is CNV-04.

## 2. Click-through test

1. Copy `native/Reference/corpus/Archisurance.archimate` to the Desktop and open the copy at "Organisation Structure View".
2. Choose View ▸ Show Grid: a grid of 12 by 12 appears. Snap to Grid and Snap to Alignment Guides are already ticked.
3. Drag one of the objects inside "Archisurance". It moves in steps of 12, and a guide line shows when an edge or centre lines up with a neighbour. Drag it so that its left edge is left of "Archisurance" while the pointer is still inside, and let go: it returns to where it was.
4. Hold Command while dragging: it moves freely, without snapping.
5. Select two of those objects and drag one: both move. Press ⌘Z once: both are back.
6. Drag the bottom right handle of "Archisurance": only it changes. Drag its top left handle: the objects inside keep their place on the view.
7. Select one of them and press → three times, then ⇧↓ once: it is 3 to the right and 10 down. Press ⌥→: it is 1 wider. Keep pressing ← until its left edge is at that of "Archisurance": the next press does nothing and the system beeps. Press Esc and then →: with nothing selected the view scrolls.
8. Open "Application Cooperation View" and drag a group by its body: its children move with it.
9. Save. Open the file in the Java app: every object is where you left it and has the size you gave it.

## 3. Data model

- `SetBoundsCommand` in `ArchimateModel`: sets the bounds (x, y, width, height) of one diagram object and can set them back. Undo name: "Move/Resize".
- `CanvasSettings` in the app, stored in the user defaults, the same for every document: grid size (12; 5 to 100), grid visible (off), snap to grid (on), snap to alignment guides (on).
- `SnapToGrid` and `SnapToGeometry` in `ArchimateCanvas`: pure functions from a dragged rectangle to a corrected one, and the guide lines to show.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/policies/DiagramLayoutPolicy.java`: which child can be moved and resized, and the command a drag gives.
- `D/commands/SetConstraintObjectCommand.java`: the command, and what a resize does to children.
- `D/editparts/SnapEditPartAdapter.java`: which snapping is active, and in which order.
- `D/AbstractDiagramEditor.java` (`applyUserGridPreferences`), `D/actions/ToggleGridEnabledAction.java`, `D/actions/ToggleGridVisibleAction.java`, `D/actions/ToggleSnapToAlignmentGuidesAction.java`: the grid settings and their menu items.
- `D/editparts/LeafEditPart.java`, `D/editparts/INonResizableEditPart.java`: a junction cannot be resized.
- `E/preferences/PreferenceInitializer.java`, `E/preferences/DiagramPreferencePage.java`: the defaults and limits.
- `D/policies/snaptogrid/ExtendedConnectionBendpointTracker.java`: the key that suspends snapping.

Behaviour that must match:

- **The command.** One `SetConstraintObjectCommand` per object, with the new x, y, width and height as whole numbers in the parent's coordinates. Undo puts the old bounds back. A drag of several objects is one undo step.
- **Inside a parent.** In an object or group the new x and y may not be below 0: the command refuses, and the whole drag then does nothing. There is no limit to the right or below, so a child may stick out. Directly on the view any position is allowed, negative ones too.
- **Parent and child both selected.** Only the parent is moved; the child follows because its bounds are relative. GEF leaves selected descendants out of a drag; that code is not in this repository, so check it in the Java app.
- **A move keeps the size as stored,** also a width and height of -1 (default size). A resize stores the real numbers. Both come from GEF's `XYLayoutEditPolicy`, which is not in this repository: confirm with step 9 on an object of default size.
- **A junction** has no resize handles and is only moved.
- **Resizing a parent from the top or left.** With the Java default ("Child object positions are fixed", `resizeBehaviour` 0) the direct children are shifted so they keep their place on the view. For the top edge: `d = old y − new y`; `offset = min(0, smallest of child.y + d)`; each child's y becomes `y + d − offset`. The left edge does the same with x. So children keep their place unless one would get a negative position; then all shift together until the first one is at 0. Each child gets its own bounds command inside the same undo step. Resizing from the right or bottom, or moving, changes no child.
- **Grid.** Square, 12 by default, between 5 and 100, hidden by default. The settings belong to the app, not to a model, and apply to every open view at once.
- **Snapping.** Snap to alignment guides is tried first, then snap to grid (`SnapEditPartAdapter`); both are on by default. Rulers and ruler guides are dead code and are left out.
- **Snap rules.** `SnapToGrid` and `SnapToGeometry` are GEF classes and not in this repository. Read them in the GEF 3.29 fork before building and copy: which edges snap to the grid on a move and on a resize; that the grid starts at 0, 0 of the parent; the distance within which an edge or centre snaps to a neighbour's edge or centre (remembered as 5 pixels, to be checked); that only siblings in the same parent count.
- **Smallest size.** A resize stops at GEF's minimum (`XYLayoutEditPolicy.getMinimumSizeFor`, remembered as 8 by 8). Read it in the same source.
- **Menu.** View has Snap to Grid, Grid Visible and Snap to Alignment Guides, each with a tick.

Different on purpose:

- **Feedback (D-12).** The objects themselves follow the pointer, with their connections; the Java app drags a grey rectangle. Guide lines are one point wide in the accent colour.
- **Suspending snap.** Command, where the Java app uses Control on a Mac: Control-click opens the context menu here. **Assumed.**
- **Shift** keeps a move horizontal or vertical and a resize in proportion, as in Mac drawing apps. GEF does the same, but that code is not in this repository.
- **Arrow keys (D-12).** They move and resize the selection; see §5. In the Java app they move the selection to a neighbour.
- **No setting for the resize behaviour.** The Java preference "Resize behaviour (top/left)" stays at its default. **Assumed.**
- **Menu wording.** Show Grid, as on a Mac, for "Grid Visible".
- Locked objects exist only on canvas views (CAN-01).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: drag a selected object to move the whole selection; drag one of the eight handles to resize that object. Esc during a drag cancels it. A drag shorter than 3 points is a click.
- Keyboard: the arrow keys move the selected objects by 1, with Shift by 10. Option with an arrow key changes their size by 1 from the bottom right corner (→ and ↓ grow, ← and ↑ shrink), with Shift by 10. Connections and locked objects in the selection are not moved or resized, and a junction is not resized. A move or a size that the rules of §4 refuse does nothing, and the system beeps. With nothing selected the arrow keys scroll the view. Presses within a second of each other are one undo step. Keyboard moves do not snap. **Assumed:** these keys; the Java app has none. The one table of canvas keys is in CNV-23.
- View menu: Snap to Grid, Show Grid, Snap to Alignment Guides, in the place the Java app has them.
- Settings window (APP-04), Diagram page: Grid Size, a field with a stepper, 5 to 100.
- The grid is drawn by the canvas behind the objects, in a system separator colour, and is not exported or printed.
- Distances on screen are divided by the zoom before they reach the model.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Writes only the `bounds` of the objects that moved or changed size, as whole numbers. The grid and snap settings are not in the file. A file moved and resized here opens in the Java app with the same layout (P3).

## 8. Localization

New strings: Snap to Grid, Show Grid, Snap to Alignment Guides, Grid Size, Move/Resize.

## 9. Tests

- L1 Unit: a keyboard move of a selection that holds objects and a connection (only the objects move), one that the rules refuse (nothing moves), and the arrow keys with nothing selected (no command); `SetBoundsCommand` with undo and redo; refusal of a negative position inside a parent and its acceptance on the view; the child shift for a resize from the top, the left and the top left corner, including the case where a child would go below 0; no shift from the right or bottom; snap to grid for sizes 5, 12 and 100; snap to geometry for edges and centres; guides before grid. No Java test covers these classes.
- L2 Parity: move one object and resize one parent in Archisurance, save, and pass the file through the Java app's load and save (the call FND-02's script makes): it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output. The part that starts the Java app runs in the milestone's full session.
- L3 UI: steps 3 to 7 of the click-through; the accessibility audit on the window with the grid shown, light and dark.
- L4 Performance, on a view of `large`: dragging 50 selected objects with snapping on stays under 16 ms per frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
