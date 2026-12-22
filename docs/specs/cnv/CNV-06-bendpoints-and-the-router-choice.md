# CNV-06 Bendpoints and the router choice

Milestone: M4 · Depends on: CNV-05, CNV-19 · Introduces: Bendpoint editing; router per view; Invert Connection Direction

## 1. Goal

A selected connection shows handles with which bendpoints are added, moved and removed, and one command removes all bendpoints of the selected connections. Per view the user chooses between the manual router, which follows the bendpoints, and the Manhattan router, which lays every line out at right angles by itself. The bendpoints are stored as the Java app stores them, so a line bends at the same places in both apps. Invert Connection Direction turns a relationship round, on every view, and keeps each line's shape.

## 2. Click-through test

1. Copy `native/Reference/corpus/Archisurance.archimate` to the Desktop and open the copy at "Business Function View". Open the same view in the Java app beside it.
2. Select a connection that has bends. Each bend has a handle, and the middle of each stretch has a smaller one.
3. Drag a small handle away from the line: a new bend follows the pointer, in steps of the grid. Let go. Hold Command while dragging another: it moves freely.
4. Drag a bend's handle to another place: the bend moves.
5. Drag a bend's handle onto the straight line between its two neighbours and let go: the bend is gone.
6. Press ⌘Z three times: the line is as in step 2.
7. Select two connections with bends and choose Edit ▸ Delete Bendpoints: both are straight. ⌘Z brings all bends back, in order.
8. Choose View ▸ Connection Router ▸ Manhattan: every line on the view runs at right angles and no connection shows bend handles. Choose Manual: the old bends are back.
9. Right-click the flow from "Intermediary" to "Customer", which has three bends, and choose Invert Connection Direction. The arrowhead is now at "Intermediary", the line has the same shape, and in the tree the relationship goes from "Customer" to "Intermediary". Press ⌘Z: it is back.
10. Open "Business Process View" and right-click an access from "Accept" to "Customer File": the menu has no Invert Connection Direction, because an access cannot run the other way.
11. Save with the router on Manual and open the file in the Java app: every line bends where it bends here.

## 3. Data model

- `CreateBendpointCommand`, `MoveBendpointCommand`, `DeleteBendpointCommand`, `DeleteBendpointsCommand`, `ConnectionRouterTypeCommand` and `InvertConnectionCommand` in `ArchimateModel`. Undo names: "Create Bendpoint", "Move Bendpoint", "Delete Bendpoint", "Delete Bendpoints", "Connection Router", "Invert Connection Direction".
- `CanvasHit` (CNV-01) gets two kinds of handle on a connection: on a bendpoint, and in the middle of a stretch.
- No new field: a bendpoint's `startX`, `startY`, `endX` and `endY` are in the model since MDL-08, the view's `connectionRouterType` since MDL-02.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/policies/ManualBendpointEditPolicy.java`: the commands a drag gives, and how the offsets are computed.
- `D/policies/snaptogrid/ExtendedBendpointEditPolicy.java`, `D/policies/snaptogrid/ExtendedBendpointCreationHandle.java`, `D/policies/snaptogrid/ExtendedBendpointMoveHandle.java`: which handles there are.
- `D/policies/snaptogrid/ExtendedConnectionBendpointTracker.java`: snapping a bendpoint to the grid.
- `D/commands/BendpointCommand.java`, `D/commands/CreateBendpointCommand.java`, `D/commands/MoveBendpointCommand.java`, `D/commands/DeleteBendpointCommand.java`, `D/commands/DeleteBendpointsCommand.java`, `D/actions/DeleteBendpointsAction.java`.
- `D/actions/ConnectionRouterAction.java`, `D/commands/ConnectionRouterTypeCommand.java`, `D/editparts/AbstractDiagramPart.java` (`setConnectionRouter`).
- `D/editparts/DiagramConnectionEditPart.java` (`refreshBendpoints`, `refreshBendpointEditPolicy`).
- `E/model/DiagramModelUtils.java` (`createBendPointFromAbsolutePosition`, `getAbsoluteBendpointPositions`): the same arithmetic on model values.
- `com.archimatetool.model/src/com/archimatetool/model/IDiagramModel.java`: the router values.
- `D/actions/InvertConnectionAction.java`, `D/commands/InvertConnectionCommand.java`: Invert Connection Direction. `D/ArchimateDiagramEditorContextMenuProvider.java`: its place in the menu.

Behaviour that must match:

- **What is stored.** For a point p on the view: `startX, startY = p − source reference point` and `endX, endY = p − target reference point`, as whole numbers. The reference point of an object is the centre of its bounds on the view, `x + width / 2, y + height / 2` with integer division. For an end that is a connection it is the reference point of RND-10's anchor. Where a stored bendpoint is drawn is RND-10's.
- **Create** (`CreateBendpointCommand`): a new bendpoint with those offsets is inserted at an index: the number of bendpoints that lie before the stretch that was grabbed. Undo removes it.
- **Move** (`MoveBendpointCommand`): the bendpoint at the index is replaced by a new one with the new offsets. Undo puts the old one back.
- **Delete one** (`DeleteBendpointCommand`): removes the bendpoint at the index; undo inserts it there again. In the Java app this happens when a bendpoint is dragged onto the straight line between its neighbours and released. The distance that counts as "on the line" is in GEF's `BendpointEditPolicy`, not in this repository (remembered as 7 pixels): read it in the GEF 3.29 fork before building.
- **Delete Bendpoints** (`DeleteBendpointsAction`): for every selected connection that has bendpoints, remove them all, as one undo step. Undo adds them back in their order. The command is offered only when the selection has such a connection.
- **Handles** (`ExtendedBendpointEditPolicy`), on a selected connection while the router is Manual: one on every bendpoint, to move it, and one in the middle of every stretch of the route, to create one. When the route has bends that are not the user's (parallel lines the fan router spread), there are only the handles in the middle.
- **Snap** (`ExtendedConnectionBendpointTracker`): with Snap to Grid on (CNV-02), the point goes to the nearest grid point, `round(v / grid) × grid` in view coordinates for x and for y. With a grid of 12 the point 101, 139 becomes 96, 144; with 21 it becomes 105, 147. A bendpoint does not snap to alignment guides. The key that suspends snapping is the one of CNV-02.
- **Router** (`ConnectionRouterTypeCommand`): sets the view's `connectionRouterType`: 0 is Manual (the bendpoints, with the fan router for parallel lines), 2 is Manhattan. Value 1 was the shortest-path router, which is dead code; any value other than 2 is shown and drawn as Manual. The command is on the undo.
- **Under Manhattan** the bendpoints are neither drawn nor editable: no bend handles. They stay in the model and in the file, and are used again when the view goes back to Manual. Delete Bendpoints still works.
- **Menu.** View ▸ Connection Router ▸ Manual, Manhattan, with a tick on the current one; the same in the context menu (CNV-19). Edit ▸ Delete Bendpoints, also in the context menu.
- **Invert Connection Direction** (`InvertConnectionAction`) is offered when the selection holds the connection of at least one relationship that is also valid from its target to its source (`isValidRelationship`, MDL-04). It handles each such relationship once, all in one undo step; relationships that cannot be turned are skipped.
- **What inverting does** (`InvertConnectionCommand`), for every connection of the relationship on every view:
  - The bendpoints are put in reverse order, and in each the start and end offsets change places: with n bendpoints, the new bendpoint i takes its start from the old end of bendpoint n − 1 − i, and its end from that one's old start. The line keeps its shape.
  - The connection is connected the other way round, target to source. That sets the relationship's source and target, so the relationship in the model is turned too.
  - The position of the label (source, middle, target) stays as it is. The Java app has a hidden preference that would swap it; it is off and is not carried over.
- **Undo of an inversion** restores each bendpoint's four values, connects each connection back, and puts it at its old place in the lists of its source and of its target.
- **In the Java app** the command is in the context menu only, in front of Set Concept Type and Rename, and has no key.

Different on purpose:

- **Handles (D-12).** Round, in the system's handle style: 8 points on a bendpoint, 6 points in the middle of a stretch, the same at every zoom. The Java app draws its own black, grey and white circles of 6, 8 and 9 pixels.
- **No animation** when the router changes. The Java app has one behind a setting that is off by default.
- **Invert Connection Direction is also in the Edit menu,** so that it can be reached without the pointer. **Assumed.**
- Locked connections exist only on canvas views (CAN-01).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: drag a handle in the middle of a stretch to create a bendpoint, drag a bendpoint's handle to move it, drag it onto the line between its neighbours to remove it. The line follows while dragging. Esc cancels the drag.
- Keyboard: Edit ▸ Delete Bendpoints, Edit ▸ Invert Connection Direction and View ▸ Connection Router work on the selection made with Tab (CNV-19). Adding and moving a single bendpoint stay pointer-only in the first release; without a pointer there are the Manhattan router and Delete Bendpoints. **Assumed.** The one table of canvas keys is in CNV-23.
- Inspector: with nothing selected, the view's section gets a Connection Router pop-up button with Manual and Manhattan. It runs the same command.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Writes `bendpoint` children of a `sourceConnection` with the attributes `startX`, `startY`, `endX` and `endY` (an attribute that is 0 is not written, as in the Java app), and `connectionRouterType="2"` on the view for Manhattan (nothing for Manual). The Java app draws the same route from these values (D-9). An inversion swaps `source` and `target` of the relationship's `element` and of each of its `sourceConnection`s, moves each of those under the object that is now its source, and rewrites its bendpoints.

## 8. Localization

New strings: Create Bendpoint, Move Bendpoint, Delete Bendpoint, Delete Bendpoints, Connection Router, Manual, Manhattan, Invert Connection Direction.

## 9. Tests

- L1 Unit: the offsets for a point between two objects, between nested objects and for odd widths and heights (integer division); the insert index for the first, a middle and the last stretch; each command with undo and redo; Delete Bendpoints on two connections; the snap values above and 37, 56 with a grid of 9 giving 36, 54; the router command, and that bendpoints survive a switch to Manhattan and back. Inverting: when it is offered; the bendpoints of a connection with one, two and three bendpoints; a relationship drawn on two views; two selected connections of one relationship handled once; undo back to the same values and list places. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/policies/snaptogrid/ExtendedConnectionBendpointTrackerTests.java` and `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/commands/InvertConnectionCommandTests.java`.
- L2 Parity: for the connections of "Business Function View", the points computed from the stored bendpoints equal the Java app's (RND-10 already compares routes with the reference pictures). A bendpoint created, one moved and a relationship inverted here, saved and passed through the Java app's load and save: the same bytes come back. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2 to 9 of the click-through; the accessibility audit on the window with a connection selected, light and dark.
- L4 Performance, on a view of `large`: dragging a bendpoint, with line jumps on, stays under 16 ms per frame; switching the router redraws the view within 200 ms.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
