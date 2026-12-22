# TRE-01 Tree: new and delete

Milestone: M3 · Depends on: EDT-01 · Introduces: new element, folder and ArchiMate view; delete with its cascade

## 1. Goal

A model can grow and shrink in the tree without opening a view. The user makes folders, elements and ArchiMate views, and deletes objects together with everything that hangs on them: the relationships of a deleted element, and its boxes and lines in every view. Each action is one command on the document's undo (EDT-01) and follows the rules of the Java app's Models tree. Duplicating and moving are TRE-03.

## 2. Click-through test

Make two copies of `native/Reference/corpus/testDeleteHandler.archimate`. Open one in our app and one in the Java app, do each step in both, and compare the tree and the views.

1. Right-click the folder "Business" and choose New > Business Actor. A row "Business Actor" appears, selected, with its name ready to type. Type "Clerk" and press Return. Undo twice: first the name goes back, then the element goes.
2. Right-click "Application" and choose New > Folder: "New Folder" appears with its name ready to type. Right-click "Relations": New offers only Folder.
3. Right-click "Views" and choose New > ArchiMate View. A row "New ArchiMate View" appears, selected, with its name ready to type, and the view area shows the empty view. Call it "Overview". Undo twice: the name goes back, then the view goes and "Views" is selected. Redo both.
4. Select "Business Actor" in Business and press ⌫. The alert says the element is used in views. Confirm. Gone are the element, the Assignment relationship in Relations, its box and line in "1 View", and in "2 View" both its boxes; the "Business Role" box nested in the large one goes with it, while Business Role itself stays in the tree. The folder "Business" gets the selection, because the row was the first in it. Undo: everything is back in its place.
5. Select "Not included in a diagram" in Business and press ⌫: the alert only asks whether to delete. Cancel.
6. Select "Folder with elements" in Application, press ⌫ and confirm. The folder, its subfolder, the three elements, the Specialization relationship and their boxes in both views are gone. Undo.
7. Select "Business": Delete is greyed out. Select "2 View" and delete it: the alert warns, and afterwards the view reference in "1 View" is gone. Undo.
8. Save in our app and open the result in the Java app: the tree and the views, "Overview" among them, are the same as in the Java app's own copy.

## 3. Data model

New commands in `ArchimateModel`, each a `Command` of EDT-01:

- `NewElementCommand`, `NewFolderCommand`, `NewViewCommand`: add at the end of the folder's list; undo removes.
- `DeleteElementCommand`, `DeleteRelationshipCommand`, `DeleteViewCommand`, `DeleteFolderCommand`, and for a view's content `DeleteDiagramObjectCommand` and `DeleteDiagramConnectionCommand`.
- `DeleteCommandHandler`: given the selected objects it says whether anything is used in a view and builds the one compound command of section 4.
- The rule `canDelete` as a function.

Nothing new is stored.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/views/tree/actions/TreeModelViewActionFactory.java` (the New menu), `E/views/tree/commands/NewElementCommand.java`, `E/views/tree/commands/NewFolderCommand.java`, `E/views/tree/commands/NewDiagramCommand.java`
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java`: the lists of types per layer.
- `E/views/tree/actions/DeleteAction.java`, `E/views/tree/commands/DeleteCommandHandler.java`, `E/views/tree/commands/DeleteElementsCompoundCommand.java`
- `E/model/commands/DeleteArchimateElementCommand.java`, `E/model/commands/DeleteArchimateRelationshipCommand.java`, `E/model/commands/DeleteDiagramModelCommand.java`, `E/model/commands/DeleteFolderCommand.java`
- `E/diagram/commands/DiagramCommandFactory.java`, `E/diagram/commands/DeleteDiagramObjectCommand.java`, `E/diagram/commands/DeleteDiagramConnectionCommand.java`

**New, must match**

- New works on the selected folder, or on the folder of the selected element, relationship or view. On the model itself there is no New.
- The menu starts with Folder. What follows depends on the top-level folder above the selection, in the order of the Java app's type lists (`ArchimateModelUtils.getBusinessClasses` and its siblings; MDL-03):
  - Strategy, Business, Application, Motivation, Implementation & Migration: the elements of that layer.
  - Technology & Physical: the technology elements, a separator, the physical elements.
  - Other: Location and Grouping, a separator, Junction.
  - Views: ArchiMate View.
  - Relations: nothing more. Relationships cannot be made in the tree.
- After the elements comes one entry for every specialization of the model whose type is in that menu, sorted by name. It is left out when the setting `showSpecializationsInModelTreeMenu` (default on; its switch comes with APP-04) is off or the model has no specialization.
- A new element is named after its type ("Business Actor"); the element of a specialization entry is named after the specialization and carries it; a new folder is "New Folder"; a new view is "New ArchiMate View", with no viewpoint and the default router.
- The object goes to the end of the folder's list, is selected, and its name is ready to type. The name typed is a second command, "Rename" (EDT-01). A new view is also shown in the view area.
- The commands are "New Element", "New Folder" and "New ArchiMate View". After undo the folder is selected if nothing else is; a view that was showing leaves the view area first.

**Delete, must match**

- Can be deleted: elements, relationships, views, and folders the user made. Delete is enabled when at least one selected object can be deleted; the others are skipped.
- The question before deleting. If anything selected, or anything inside a selected folder, is used in a view (an element or relationship with a box or line, a view that a view reference points to): "One or more of the elements you have selected is referenced in one or more Views." and "Are you sure you want to delete the selected element(s)?". Otherwise, when the setting `showWarningOnDeleteFromTree` (default on; its switch comes with APP-04) is on, only the second sentence.
- What goes (`DeleteCommandHandler.getObjectsToDelete`):
  1. every selected object that can be deleted, and everything in a selected folder and its subfolders;
  2. for every element or relationship among these, every relationship it is an end of, and so on for those relationships;
  3. for every element or relationship in 1 and 2, every box and line that shows it, in any view;
  4. for every view in 1, every view reference that points to it.
- Deleting a box also deletes the lines at it, the lines at those lines, and the boxes nested in it with their lines (`DiagramCommandFactory.createDeleteDiagramObjectCommand`). The elements of the nested boxes stay in the model.
- Views are deleted first, then the rest. A view that is showing leaves the view area first; undo does not bring it back to the front.
- Every command stores the position of its object when it runs and does nothing if the object is already gone; undo puts it back at that position. A relationship is also taken out of the lists of its two ends and put back by undo. A line goes back to its old place in the lists of both its ends.
- It is one undo step: "Delete Elements" when it holds more than one command, otherwise "Delete Element", "Delete Relationship", "Delete View" or "Delete Folder".
- Afterwards the row before the first selected row is selected, or its parent when it was the first.

**Different on purpose**

- New Sketch View is SKT-01 and New Canvas is CAN-01; the Java tree has both in this menu.
- The Java tree holds several models and sorts its commands by model; one window has one model (D-7), so that is gone.
- The Java app opens a view in a tab and closes that tab when the view is deleted. Here the view area shows the view that is selected in the sidebar (APP-01), so showing and leaving follow the selection.
- The shortcut for Delete is ⌫, as in the Java app.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The sidebar's outline (APP-01) gets a context menu: New as a submenu, then Delete and Rename (EDT-01). TRE-03 and EDT-03 add their commands to it. Delete is also the standard item of the Edit menu.
- The entries of New show the type's icon, as APP-01 draws it in the tree.
- The question before deleting is a standard confirmation with a destructive "Delete" button and "Cancel".
- Accessibility: New and Delete are reachable with full keyboard access through the context menu and the menu bar, and Delete is among the row's VoiceOver actions.

## 6. Automation

None.

## 7. File compatibility

Writes only what the Java app's commands write: objects added to and removed from folders and views, in the same list positions. A new view is an empty `archimate:ArchimateDiagramModel` element with a name and an id. New ids come from MDL-01. A command followed by its undo leaves the saved bytes unchanged. After every command the integrity check (MDL-07) passes, so the Java app opens the file without a message.

## 8. Localization

New strings in the String Catalog: New, Folder, ArchiMate View, Delete (the system's where it has one); the command labels of section 4; "New Folder"; "New ArchiMate View"; the two sentences of the delete question and its buttons. The names of the element types come from MDL-01.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`. The fixture of the Java tests, `testDeleteHandler.archimate`, is in the corpus.

- **L1 Unit.** Carried over: all of `T/views/tree/commands/DeleteCommandHandlerTests.java` except `testDelete_More_Than_One_Model`, and the four delete tests of `T/model/commands/CommandsTests.java`. Our own: the content of New for every top-level folder, with and without specializations; a new view, its undo and redo; the label of the delete compound; the row selected after a delete; a nested box goes with its parent box and comes back with undo.
- **L2 Parity.** For `testDeleteHandler` and `Archisurance`: each command followed by undo, then save, gives the bytes of `saved.archimate`. After each command alone the integrity check passes and the file reads back the same.
- **L3 UI.** New element and typing its name; new view and seeing it in the view area; delete with the alert, and undo. The sidebar with its context menu open and the alert pass the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
