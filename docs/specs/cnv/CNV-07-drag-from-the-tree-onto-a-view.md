# CNV-07 Drag from the tree onto a view

Milestone: M4 · Depends on: CNV-04, CNV-05, TRE-03 · Introduces: Drop from the tree, with relationships

## 1. Goal

Elements, relationships and views dragged from the model tree onto a view appear there: an element as a new object, a relationship as a connection with the elements it needs, a view as a view reference. The relationships the new objects have with what is already on the view are drawn at once. This is how an existing model is laid out on a new view, so it follows the Java app's rules step by step.

## 2. Click-through test

1. Copy `native/Reference/corpus/testmodel1.archimate` to the Desktop and open the copy at "0 Blank View".
2. Drag "Business Actor" from the tree onto the view: an object of 120 by 55 appears with its top left corner at the pointer.
3. Drag "Business Role" onto the view: its object appears and the assignment from the actor to the role is drawn.
4. Press ⌘Z twice. Drag the assignment from the Relations folder onto the view: the actor and the role appear 150 apart, connected.
5. Press ⌘Z. Hold Option and drag the actor, then the role: both appear, without the line.
6. Drag the view "2 Test Bounds and Images" from the tree onto the view: a view reference appears. Dragging "0 Blank View" onto itself is refused.
7. Copy `native/Reference/corpus/Archisurance.archimate` to the Desktop and open the copy at "Archimate View". Select five business actors in the tree and drag them to an empty part: three in a row 150 apart, two in a second row 100 lower, and every relationship between them is drawn.
8. Drag another element from the tree onto one of the new objects: it becomes its child, and the sheet of CNV-04 asks for a relationship.
9. With the keyboard only: select an element in the tree and choose Edit ▸ Add to View: it appears in the middle of the visible part of the view.
10. Drag an element from the tree of one model's window onto a view of another model's window: refused.
11. Save both and open them in the Java app: the same objects, connections and view reference.

## 3. Data model

- `DropFromTreeCommand` in `ArchimateModel`: built from the dragged items, the target (the view, an object or a group), the drop point and whether connections to elements are wanted. Undo name: "Add Elements". It is made of `AddDiagramObjectCommand`, `AddDiagramModelReferenceCommand` and `AddDiagramArchimateConnectionCommand`, and the nesting step of CNV-04.
- The canvas accepts the drag item of the tree (TRE-03), which names the dragged model objects by id.
- No new field in the model.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/policies/ArchimateDNDEditPolicy.java`: the whole drop, in `getDropCommand`.
- `D/dnd/AbstractDNDEditPolicy.java`: the drop point in the target's coordinates.
- `D/dnd/ArchimateDiagramTransferDropTargetListener.java`, `D/dnd/AbstractDiagramTransferDropTargetListener.java`, `D/dnd/DiagramDropRequest.java`: what is accepted, and the copy key.
- `D/commands/AddDiagramObjectCommand.java`, `D/commands/AddDiagramModelReferenceCommand.java`, `D/ArchimateDiagramModelFactory.java`: the new objects.
- `D/commands/CreateNestedArchimateConnectionsWithDialogCommand.java`: the nesting step.
- `E/model/DiagramModelUtils.java`: finding a concept's objects on a view, hidden connections.
- `E/model/commands/NonNotifyingCompoundCommand.java`: the drop as one batch.
- `E/views/tree/TreeModelViewerDragDropHandler.java`: the tree as the source.
- `D/editparts/ArchimateDiagramPart.java`, `D/editparts/ArchimateElementEditPart.java`, `D/editparts/diagram/GroupEditPart.java`: where a drop can land.

Behaviour that must match:

- **Accepted:** a drag from the tree of the same model that holds at least one element, relationship or view other than the target view. Folders and anything else in the drag are skipped.
- **Target:** the view, or the object of an ArchiMate element (not a junction) or the group under the pointer. The new objects become its last children, placed from the drop point in its coordinates.
- **Gathering,** in the order of the drag, each item once:
  - An element is added, also when the view already shows it: it gets a second object.
  - A relationship between two elements is added, with its source and its target if the view does not show them yet.
  - A relationship that has a relationship at one end is added only if that other relationship has a connection on the view that is not hidden by nesting; otherwise it is skipped.
  - A relationship from an element to itself makes sure the view ends up with two objects of that element, so there is something to draw the line between.
  - A view becomes a view reference.
- **Placing.** The first object goes to the drop point. Each next one goes 150 to the right; when x would pass 400 beyond the drop point, the row starts again at the drop point's x, 100 lower. That is three per row. View references follow the elements in the same grid.
- **The objects.** An element's object is made as in CNV-03 (`createDiagramModelArchimateObject`): default size, default variant, no colours of its own. A view reference has the default size of 120 by 55 and points at the view.
- **Connections for the dragged relationships.** For each one, for every object or connection of its source and of its target that the view already has: if the two are different and have no connection for this relationship yet, and neither is a connection hidden by nesting, add one.
- **Connections for what is new.** For every new object and every new connection, take every relationship of its concept in the model. Connect it to every object or connection the view has for the other end, and to the other new ones. With the copy key held, this is done only for relationships that were dragged themselves.
- **A new connection** is made as in CNV-05 (`createDiagramModelArchimateConnection`), for the existing relationship. Nothing is created in the model: a drop adds objects and connections to the view only.
- **Nesting.** When the target is the object of an ArchiMate element, the relationships step of CNV-04 runs for the new element objects.
- **One step.** Everything is one command on the undo and one redraw.
- **The copy key** is Option on a Mac (the Java app: "Alt on Mac"). The pointer shows a copy badge during every drag onto a view.

Different on purpose:

- **Only one tree can be the source (D-7).** The Java tree holds several models and refuses a drag from another model. Here a drag from another window's tree is refused the same way.
- **The new objects are selected** after the drop, as a Mac user expects; the Java app leaves the selection alone (D-12).
- **Highlight (D-12).** A target object gets the outline of CNV-04.
- **The sheet first.** As in CNV-04, the nesting sheet is shown before the command is built.
- **No setting** for "Create relations when dragging from the model tree"; it behaves as the Java default. **Assumed.**

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: drag one or more rows from the tree onto the view or onto an object; hold Option to leave out the connections to elements. A drag the view cannot take shows the system's "not allowed" badge.
- Keyboard: Edit ▸ Add to View, also in the tree's context menu. It acts as a drop of the tree's selection in the middle of the visible part of the frontmost view; with Option held in the menu it is the Option variant. It is enabled when the selection would be accepted. **Assumed:** this command; the Java app has no way without the pointer.
- The canvas uses the system's drag and drop (`NSDraggingDestination`).

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Writes `child` and `sourceConnection` elements on the view that point at existing elements, relationships and views; nothing is added to the model's folders. The Java app opens the file with the same objects in the same places (P3).

## 8. Localization

New strings: Add Elements, Add to View, Add Object, Add View Reference.

## 9. Tests

- L1 Unit: what is gathered for an element already on the view, a relationship with neither, one or both ends on the view, a relationship on a relationship with a visible, a hidden and no connection, a self-relationship, a view and the target view itself; the grid for seven objects; the connections added with and without the copy key; a drop into an element and into a group; undo and redo of the whole drop. No Java test covers `ArchimateDNDEditPolicy`; `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/DiagramModelUtilsTests.java` covers the lookups it uses.
- L2 Parity: steps 2 to 4 and 6 scripted, saved and passed through the Java app's load and save: it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2, 3 and 9 of the click-through (a drag between the tree and the canvas, and the menu command); the accessibility audit on the window, light and dark.
- L4 Performance: dropping 200 elements of `large` on one of its views, with all their connections, finishes within 1 second, and the view then drags and scrolls under 16 ms per frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
