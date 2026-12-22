# TRE-01 Tree editing

Milestone: M3 · Depends on: EDT-01 · Introduces: new, delete with its cascade, duplicate, move, drag and drop

## 1. Goal

A model can be built and reorganised in the tree without opening a view. The user makes folders and elements, deletes objects together with everything that hangs on them, duplicates elements, and moves objects between folders by drag and drop or by cut and paste. Each action is one command on the document's undo (EDT-01) and follows the rules of the Java app's Models tree.

## 2. Click-through test

Make two copies of `native/Reference/corpus/testDeleteHandler.archimate`. Open one in our app and one in the Java app, do each step in both, and compare the tree and the two views.

1. Right-click the folder "Business" and choose New > Business Actor. A row "Business Actor" appears, selected, with its name ready to type. Type "Clerk" and press Return. Undo twice: first the name goes back, then the element goes.
2. Right-click "Application" and choose New > Folder: "New Folder" appears with its name ready to type. Right-click "Relations": New offers only Folder.
3. Select "Business Actor" in Business and press ⌫. The alert says the element is used in views. Confirm. Gone are the element, the Assignment relationship in Relations, its box and line in "1 View", and in "2 View" both its boxes; the "Business Role" box nested in the large one goes with it, while Business Role itself stays in the tree. The folder "Business" gets the selection, because the row was the first in it. Undo: everything is back in its place.
4. Select "Not included in a diagram" in Business and press ⌫: the alert only asks whether to delete. Cancel.
5. Select "Folder with elements" in Application, press ⌫ and confirm. The folder, its subfolder, the three elements, the Specialization relationship and their boxes in both views are gone. Undo.
6. Select "Business": Delete is greyed out. Select "2 View" and delete it: the alert warns, and afterwards the view reference in "1 View" is gone. Undo.
7. Select "Driver" in Motivation and press ⌘D: "Driver (copy)" appears in the same folder, selected.
8. Make a folder "Sub" in Motivation. Drag "Assessment" onto it: it moves. Drag it onto "Business": the drop is refused. Select "Driver", choose Edit > Cut, select "Sub", choose Edit > Paste: "Driver" is in "Sub" and "Sub" is open. Undo.
9. Save in our app and open the result in the Java app: the tree and both views are the same as in the Java app's own copy.

## 3. Data model

New commands in `ArchimateModel`, each a `Command` of EDT-01:

- `NewElementCommand`, `NewFolderCommand`: add at the end of the folder's list; undo removes.
- `DeleteElementCommand`, `DeleteRelationshipCommand`, `DeleteViewCommand`, `DeleteFolderCommand`, and for a view's content `DeleteDiagramObjectCommand` and `DeleteDiagramConnectionCommand`.
- `DeleteCommandHandler`: given the selected objects it says whether anything is used in a view and builds the one compound command of section 4.
- `DuplicateElementCommand`, `MoveObjectCommand`, `MoveFolderCommand`.
- The rules as functions: `canDelete`, `canDuplicate`, `canMove(_:to:)`.

In the app: the list of cut objects, one per document, never stored.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/views/tree/actions/TreeModelViewActionFactory.java` (the New menu), `E/views/tree/commands/NewElementCommand.java`, `E/views/tree/commands/NewFolderCommand.java`
- `E/views/tree/actions/DeleteAction.java`, `E/views/tree/commands/DeleteCommandHandler.java`, `E/views/tree/commands/DeleteElementsCompoundCommand.java`
- `E/model/commands/DeleteArchimateElementCommand.java`, `E/model/commands/DeleteArchimateRelationshipCommand.java`, `E/model/commands/DeleteDiagramModelCommand.java`, `E/model/commands/DeleteFolderCommand.java`
- `E/diagram/commands/DiagramCommandFactory.java`, `E/diagram/commands/DeleteDiagramObjectCommand.java`, `E/diagram/commands/DeleteDiagramConnectionCommand.java`
- `E/views/tree/commands/DuplicateCommandHandler.java`
- `E/views/tree/TreeModelViewerDragDropHandler.java`, `E/views/tree/commands/MoveObjectCommand.java`, `E/views/tree/commands/MoveFolderCommand.java`
- `E/views/tree/actions/CutAction.java`, `E/views/tree/actions/PasteAction.java`, `E/views/tree/TreeModelCutAndPaste.java`
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java`: the lists of types per layer.

**New**

- New works on the selected folder, or on the folder of the selected element, relationship or view. On the model itself there is no New.
- The menu starts with Folder. What follows depends on the top-level folder above the selection, in the order of the Java app's type lists (`ArchimateModelUtils.getBusinessClasses` and its siblings; MDL-03): Strategy, Business, Application, Motivation, Implementation & Migration: the elements of that layer. Technology & Physical: the technology elements, a separator, the physical elements. Other: Location and Grouping, a separator, Junction. Relations and Views: nothing more (for Views see the end of this section). Relationships cannot be made in the tree.
- After the elements comes one entry for every specialization of the model whose type is in that menu, sorted by name. It is left out when the setting `showSpecializationsInModelTreeMenu` (default on) is off or the model has no specialization.
- A new element is named after its type ("Business Actor"), a new specialization's element after the specialization and it carries it, a new folder is "New Folder". The object goes to the end of the folder's list, is selected, and its name is ready to type; the name typed is a second command, "Rename". The commands are "New Element" and "New Folder". After undo the folder is selected if nothing else is.

**Rename** is built in EDT-01 (assumed there); this spec adds nothing to it.

**Delete**

- Can be deleted: elements, relationships, views, and folders the user made. Delete is enabled when at least one selected object can be deleted; the others are skipped.
- The question before deleting. If anything selected, or anything inside a selected folder, is used in a view (an element or relationship with a box or line, a view that a view reference points to): "One or more of the elements you have selected is referenced in one or more Views." and "Are you sure you want to delete the selected element(s)?". Otherwise, when the setting `showWarningOnDeleteFromTree` (default on) is on, only the second sentence.
- What goes (`DeleteCommandHandler.getObjectsToDelete`):
  1. every selected object that can be deleted, and everything in a selected folder and its subfolders;
  2. for every element or relationship among these, every relationship it is an end of, and so on for those relationships;
  3. for every element or relationship in 1 and 2, every box and line that shows it, in any view;
  4. for every view in 1, every view reference that points to it.
- Deleting a box also deletes the lines at it, the lines at those lines, and the boxes nested in it with their lines (`DiagramCommandFactory.createDeleteDiagramObjectCommand`). The elements of the nested boxes stay in the model.
- Views are deleted first, then the rest. A view that is open is closed first; undo does not reopen it.
- Every command stores the position of its object when it runs and does nothing if the object is already gone; undo puts it back at that position. A relationship is also taken out of the lists of its two ends and put back by undo. A line goes back to its old place in the lists of both its ends.
- It is one undo step: "Delete Elements" when it holds more than one command, otherwise "Delete Element", "Delete Relationship", "Delete View" or "Delete Folder".
- Afterwards the row before the first selected row is selected, or its parent when it was the first.

**Duplicate**

- For elements; anything else in the selection is skipped. The copy has the name with " (copy)" added, the same documentation, properties, features and specialization, and a new id. It goes to the end of the same folder, is on no view and has no relationships. The copies are selected. One undo step, "Duplicate".

**Move**

- By drag and drop onto a folder, or by Cut and Paste. Nothing can be copied in the tree.
- Can be moved: elements, relationships, views and folders the user made. A selection that holds the model or a top-level folder cannot be dragged.
- The target is a folder. Every object must stay under its own top-level folder; a folder cannot go into itself or into a folder below it; an object already in the target is skipped (`isValidDropTarget`, `canDropObject`, `PasteAction.isAllowedToPaste`).
- The object goes to the end of the target's list; undo puts it back at its old position. One undo step: "Move Elements" for more than one, otherwise "Move Element" or "Move Folder".
- Cut only remembers the objects; nothing changes until Paste. Paste needs a folder as the first selected row, moves what the rules allow, forgets the cut objects and opens the folder. An object deleted in between is skipped.

**Different on purpose**

- *Assumed:* New ArchiMate View, New Sketch View and duplicating a view are left to CNV-16, which PLAN.md gives "view creation" and "duplicate"; the Java tree has them here.
- Set Concept Type and Generate View, also in the Java tree's menu, are not in this spec. Dragging from the tree onto a view is CNV-07.
- The Java tree holds several models and sorts its commands by model; one window has one model (D-7), so that is gone. Dropping a file on the tree to open it is the system's job here.
- Shortcuts: ⌫ for Delete and ⌘D for Duplicate as in the Java app.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- All commands are in the context menu of the sidebar's outline (APP-01): New as a submenu, then Cut, Paste, Delete, Duplicate, Rename. Cut, Paste and Delete are also the standard items of the Edit menu, which gets Duplicate (⌘D) next to them.
- The entries of New show the type's icon, as APP-01 draws it in the tree.
- The question before deleting is a standard confirmation with a destructive "Delete" button and "Cancel".
- Drag and drop is the outline's own: the target folder is highlighted, a closed folder opens when the pointer rests on it, a refused drop shows no target.
- Accessibility: everything a drag does can be done with Cut and Paste from the keyboard. The menu items are reachable with full keyboard access, and Delete and Duplicate are among the row's VoiceOver actions.

## 6. Automation

None.

## 7. File compatibility

Writes only what the Java app's commands write: objects added to and removed from folders and views, in the same list positions. New ids come from MDL-01. A command followed by its undo leaves the saved bytes unchanged. After every command the integrity check (MDL-07) passes, so the Java app opens the file without a message.

## 8. Localization

New strings in the String Catalog: the menu items (New, Folder, Delete, Duplicate, Cut, Paste use the system's where it has them); the command labels of section 4; "New Folder"; "(copy)"; the two sentences of the delete question and its buttons. The names of the element types come from MDL-01.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`. The fixture of the Java tests, `testDeleteHandler.archimate`, is in the corpus.

- **L1 Unit.** Carried over: all of `T/views/tree/commands/DeleteCommandHandlerTests.java` except `testDelete_More_Than_One_Model`; from `T/views/tree/commands/DuplicateCommandHandlerTests.java` the three tests on elements (the view tests go with CNV-16); all of `T/views/tree/TreeModelViewerDragDropHandlerTests.java`; the four delete tests of `T/model/commands/CommandsTests.java`. Our own: the content of New for every top-level folder, with and without specializations; the label of each compound; paste rules; the row selected after a delete; a nested box goes with its parent box and comes back with undo.
- **L2 Parity.** For `testDeleteHandler` and `Archisurance`: each command followed by undo, then save, gives the bytes of `saved.archimate`. After each command alone the integrity check passes and the file reads back the same.
- **L3 UI.** New element and typing its name; delete with the alert; duplicate; cut and paste; one drag onto a folder and one refused drag. The sidebar with its context menu open and the alert pass the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
