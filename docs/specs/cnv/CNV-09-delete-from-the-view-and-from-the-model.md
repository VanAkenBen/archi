# CNV-09 Delete from the view and from the model

Milestone: M4 · Depends on: CNV-05, CNV-19, TRE-01 · Introduces: The delete variants

## 1. Goal

On a view there are three ways to delete, as in the Java app. Delete from View takes the selected objects and connections off this view and leaves the model alone. Delete from Model removes the elements and relationships themselves, with everything attached to them, from the model and from every view. Delete from View (keep children) removes a container and leaves what was inside it on the view. Each is one step on the undo.

## 2. Click-through test

1. Copy `native/Reference/corpus/testDeleteHandler.archimate` to the Desktop and open the copy at "2 View".
2. Select an object that has connections and press ⌫. The object, its connections and anything inside it leave the view. Its element is still in the tree.
3. Press ⌘Z: everything is back, in the same stacking order.
4. Select a connection and press ⌫: only the line leaves the view; the relationship is still in the tree.
5. Press ⌘Z. Select the "Business Role" that holds two objects and choose Edit ▸ Delete from View (keep children). The role is gone; the two objects are where they were, now directly on the view.
6. Press ⌘Z. Select an object whose element is also on "1 View" (the inspector's Analysis lists the views) and press ⇧⌫. An alert says the element is used elsewhere in a view. Choose Delete.
7. The element and its relationships are gone from the tree, and its objects and their connections from both views.
8. Press ⌘Z: the tree and both views are as before.
9. Select a group and an element together: Delete from Model removes the element only.
10. Save and open the file in the Java app: it opens without a message and shows the same model and views.

## 3. Data model

- The commands that take an object or a connection off a view (Java: `DeleteDiagramObjectCommand`, `DeleteDiagramConnectionCommand`, built by `DiagramCommandFactory`) and that remove an element or a relationship from the model (`DeleteArchimateElementCommand`, `DeleteArchimateRelationshipCommand`) are the ones TRE-01's delete uses. This spec adds no command of that kind, only an option on the first: leave the children.
- New: three canvas commands that build one undo step each from them. Undo names: "Delete from View", "Delete from Model", "Delete from View (keep children)".
- No new field in the model.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/policies/PartComponentEditPolicy.java`, `D/editparts/DiagramConnectionEditPart.java` (`createEditPolicies`): what Delete from View does to an object and to a connection.
- `D/commands/DiagramCommandFactory.java`, `D/commands/DeleteDiagramObjectCommand.java`, `D/commands/DeleteDiagramConnectionCommand.java`.
- `D/actions/DeleteFromModelAction.java`, `D/actions/DeleteContainerAction.java`.
- `E/model/commands/DeleteArchimateElementCommand.java`, `E/model/commands/DeleteArchimateRelationshipCommand.java`, `E/model/commands/NonNotifyingCompoundCommand.java`, `E/model/commands/AlwaysExecutingChainedCompoundCommand.java`.
- `D/AbstractDiagramEditor.java` (`createActions`: the label "Delete from View"), `D/AbstractDiagramEditorActionBarContributor.java`, `D/ArchimateDiagramEditorActionBarContributor.java`: where the commands are in the menus.
- `com.archimatetool.editor/plugin.xml`: the keys.
- `E/views/tree/commands/DeleteCommandHandler.java`: the tree's delete (TRE-01), which uses the same commands.

Behaviour that must match:

- **Delete from View, an object** (`createDeleteDiagramObjectCommand`): take the object out of its parent; remove every connection that starts or ends at it; then do the same for each of its children, to any depth.
- **Delete from View, a connection** (`createDeleteDiagramConnectionCommand`): first remove the connections that start or end on this connection, in the same way, then the connection itself.
- **Several at once.** All selected items go in one undo step. An item reached twice (a child of a selected parent, a connection between two selected objects) is removed once.
- **Undo** puts each object back at its old place among its parent's children, and each connection at its old place in the lists of its source and of its target, so the drawing order and the saved file are as before.
- **The model is not touched** by Delete from View. An element that is on no view any more is marked so in the tree (TRE-02).
- **Delete from Model** (`DeleteFromModelAction`) is offered when the selection holds at least one object or connection of an ArchiMate concept. It does this:
  1. Collect the concepts of those selected items. Add every relationship that starts or ends at a collected concept, and the relationships on those, until nothing is added.
  2. Collect every object and connection of those concepts, on every view of the model.
  3. If any collected concept has more than one object or connection in all, ask first: "One or more of the elements you have selected is referenced elsewhere in a View. Are you sure you want to delete the selected element(s)?"
  4. In one undo step: remove each element from its folder and each relationship from its folder, disconnecting it from its ends; then take each collected object and connection off its view as Delete from View does, so an object's children leave the view with it although their elements stay in the model.

  Selected items that have no ArchiMate concept (a note, a group, a plain connection) are left alone. Undo restores every element and relationship at its old place in its folder, and every view.
- **Delete from View (keep children)** (`DeleteContainerAction`) is offered when the selection holds an object that can hold children and has at least one. For each such object, in one undo step:
  1. Take it off the view with its connections, but not its children.
  2. Move each child, in order, to the object's parent as its last child, with x and y increased by the object's x and y and the same size, so it stays where it was on the view.
- **Menus.** Edit has Delete from View, Delete from Model and Delete from View (keep children), in that order, before Delete Bendpoints (CNV-06). The context menu has the same three; the second and third only when they apply.
- **Keys.** Delete from View is ⌫ (the Java app binds Backspace on a Mac), Delete from Model is ⇧⌫; the third has none.

Different on purpose:

- **The alert (D-2).** A standard alert on the document window with the Java message and the buttons Delete and Cancel; the Java app shows a Yes and No dialog.
- **One command set with the tree.** The Java app builds the same cascade twice, in `DeleteFromModelAction` and in the tree's `DeleteCommandHandler`. Here both call the commands TRE-01 built.
- **Forward Delete** (⌦) does the same as ⌫, as in other Mac apps.
- Locked objects, which Delete from View skips, exist only on canvas views (CAN-01).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the alert and the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: the context menu (CNV-19) on the selection, or the Edit menu.
- Keyboard: ⌫ or ⌦ for Delete from View and ⇧⌫ for Delete from Model, on a selection made with the pointer or with Tab (CNV-19). In the alert, Return is not the default for Delete: Cancel is, as for any destructive choice; Delete is marked destructive.
- After a delete nothing is selected and the inspector shows the view.
- The commands are dimmed when they do not apply. While a name is edited in place, ⌫ goes to the text field (CNV-20).

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Removes `child` and `sourceConnection` elements from views and, for Delete from Model, `element`s from the model's folders. Nothing that points at a removed element or relationship is left behind, so the integrity check (MDL-07) passes and the Java app opens the file without a message (P3).

## 8. Localization

New strings: Delete from View, Delete from Model, Delete from View (keep children), the alert's message, Delete, Cancel.

## 9. Tests

- L1 Unit: Delete from View for an object with connections, a parent with children, a connection that carries a connection, and overlapping selections, each with undo to the same order of children and connections; Delete from Model for an element on one view and on two, with relationships on relationships, with a nested child that must leave the view but stay in the model, and with a note in the selection; when the alert is due; keep children for a container on the view and for one inside another, with the children's new bounds and order. No Java test covers `DeleteFromModelAction`, `DeleteContainerAction` or `DiagramCommandFactory`; the tests of the shared commands were carried over by TRE-01 (`tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/views/tree/commands/DeleteCommandHandlerTests.java`, `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/commands/CommandsTests.java`).
- L2 Parity: each of the three deletes scripted on `testDeleteHandler`, saved and passed through the Java app's load and save: it loads without a message and writes back the same bytes. Each followed by undo and a save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2 to 8 of the click-through; the accessibility audit on the window and on the alert, light and dark.
- L4 Performance: Delete from Model of an element of `large` that has objects on several views, and its undo, each finish within 200 ms with one redraw per view.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
