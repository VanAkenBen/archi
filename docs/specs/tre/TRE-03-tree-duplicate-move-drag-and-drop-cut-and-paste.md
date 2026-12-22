# TRE-03 Tree: duplicate, move, drag and drop, cut and paste

Milestone: M3 · Depends on: TRE-01 · Introduces: duplicate of elements and views; move by drag and drop and by cut and paste

## 1. Goal

What TRE-01 makes can be copied and put elsewhere. Duplicate makes a second element like the first, or a second view with the same boxes and lines for the same elements. Move puts elements, relationships, views and folders into another folder, by dragging them there or by Cut and Paste, within the limits of the Java app's Models tree: nothing leaves its top-level folder. Each action is one command on the document's undo (EDT-01).

## 2. Click-through test

Make two copies of `native/Reference/corpus/testDeleteHandler.archimate`. Open one in our app and one in the Java app, do each step in both, and compare.

1. Select "Driver" in Motivation and press ⌘D: "Driver (copy)" appears in the same folder, selected. The Edit menu says "Undo Duplicate".
2. Select "1 View" and press ⌘D: "1 View (copy)" appears, selected, and the view area shows it with the same boxes and lines as "1 View". In the tree no element was added: the boxes of the copy show the same elements.
3. Rename "Business Actor" to "Clerk": the box changes in "1 View" and in "1 View (copy)". Undo the rename, then undo the duplicate: the copy is gone.
4. Select "Driver" and "1 View" together and press ⌘D: both are copied in one step, and one undo takes both copies away.
5. Select the folder "Business": Duplicate is greyed out.
6. Make a folder "Sub" in Motivation (TRE-01). Drag "Assessment" onto it: it moves, and the Edit menu says "Undo Move Element". Drag it onto "Business": the drop is refused. Drag "Sub" onto "Motivation", where it already is: nothing happens.
7. Make a folder "Deeper" inside "Sub". Drag "Sub" onto "Deeper": refused.
8. Select "Driver" and choose Edit > Cut. Nothing changes yet. Select "Sub" and choose Edit > Paste: "Driver" is in "Sub" and "Sub" is open. Paste is now greyed out. Undo: "Driver" is back at its old place.
9. Duplicate "2 View", save in our app and open the result in the Java app: the tree and the views are the same as in the Java app's own copy, and the Java app opens "2 View (copy)" without a message.

## 3. Data model

New commands in `ArchimateModel`, each a `Command` of EDT-01:

- `DuplicateElementCommand`, `DuplicateViewCommand`: add the copy at the end of the same folder; undo removes it.
- `MoveObjectCommand`, `MoveFolderCommand`: take the object out of its folder and add it at the end of another; undo puts it back at its old position.
- The rules as functions: `canDuplicate`, `canMove(_:to:)`.

In the app: the list of cut objects, one per document, never stored.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/views/tree/actions/DuplicateAction.java`, `E/views/tree/commands/DuplicateCommandHandler.java`
- `com.archimatetool.model/src/com/archimatetool/model/util/UUIDFactory.java`: `generateNewIDs`.
- `E/views/tree/TreeModelViewerDragDropHandler.java`, `E/views/tree/commands/MoveObjectCommand.java`, `E/views/tree/commands/MoveFolderCommand.java`
- `E/views/tree/actions/CutAction.java`, `E/views/tree/actions/PasteAction.java`, `E/views/tree/TreeModelCutAndPaste.java`

**Duplicate, must match**

- For elements and for views of any kind. Duplicate is enabled when at least one selected object is one of these; the others are skipped. Relationships and folders cannot be duplicated.
- An element's copy has the name with " (copy)" added, the same documentation, properties, features and specialization, and a new id (MDL-03's copy). It is on no view and has no relationships.
- A view's copy has the name with " (copy)" added and a copy of everything in the view: boxes, nested boxes, lines, lines that end on lines, bendpoints, notes, groups, view references. The view and every object in it get a new id (`generateNewIDs`). A box of the copy shows the same element as the original box, a line the same relationship, a view reference the same view; no element or relationship is copied. The copies count as uses of their elements and relationships (INS-04, the unused mark of TRE-02).
- A copy goes to the end of the same folder. All copies are selected, and a copied view is shown in the view area.
- It is one undo step, "Duplicate". Undo takes the copies out; a copied view that is showing leaves the view area first.

**Move, must match**

- By drag and drop onto a folder, or by Cut and Paste. Nothing can be copied this way.
- Can be moved: elements, relationships, views and folders the user made. A selection that holds the model or a top-level folder cannot be dragged (`isValidTreeSelection`).
- The target is a folder, never the empty space of the tree. Every object must stay under its own top-level folder (`hasCommonAncestorFolder`); a folder cannot go onto itself or into a folder below it (`canDropObject`); an object already in the target is skipped.
- The object goes to the end of the target's list; undo puts it back at its old position. One undo step: "Move Elements" for more than one command, otherwise "Move Element" or "Move Folder".
- Cut only remembers the objects; nothing changes until Paste (`TreeModelCutAndPaste`). Cut takes elements, relationships, views and folders the user made.
- Paste needs a folder as the first selected row. It moves each cut object that is still in the model, is not already in that folder, stays under its top-level folder and, for a folder, does not go into itself or below itself (`PasteAction.isAllowedToPaste`). Then it forgets the cut objects and opens the folder. Paste is enabled only when at least one cut object can go into the selected folder.

**Different on purpose**

- The Java tree can hold several models and refuses to move between them; one window has one model (D-7). Cut objects stay with their document.
- In the Java app a file dropped on the empty space of the tree opens as a model; here opening a dropped file is the system's job.
- Dragging from the tree onto a view is CNV-07.
- The shortcut for Duplicate is ⌘D, as in the Java app. The Mac's File > Duplicate, which copies the document, keeps its own place and shortcut.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The context menu of the sidebar's outline (TRE-01) gets Cut, Paste and Duplicate. Cut and Paste are also the standard items of the Edit menu, which gets Duplicate (⌘D) next to them. Copy stays greyed out in the tree.
- Drag and drop is the outline's own: the target folder is highlighted, a closed folder opens when the pointer rests on it, a refused drop shows no target.
- Accessibility: everything a drag does can be done with Cut and Paste from the keyboard. Duplicate is among the row's VoiceOver actions.

## 6. Automation

None.

## 7. File compatibility

A moved object is written under its new folder, at the end. A duplicated view is written as a second view element whose content is that of the original with other ids; its `archimateElement`, `archimateRelationship` and `model` references are the original's. A command followed by its undo leaves the saved bytes unchanged. After every command the integrity check (MDL-07) passes, so the Java app opens the file without a message.

## 8. Localization

New strings in the String Catalog: Duplicate; "(copy)"; the command labels "Duplicate", "Move Element", "Move Folder" and "Move Elements". Cut and Paste are the system's.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`.

- **L1 Unit.** Carried over: all six tests of `T/views/tree/commands/DuplicateCommandHandlerTests.java` and all of `T/views/tree/TreeModelViewerDragDropHandlerTests.java`. Our own: a duplicated view with a view reference, a note, a group and nested boxes; every id in the copy is new and no id appears twice in the model; undo and redo of a duplicate; the paste rules one by one; the label of each move; an object moved and undone is back at its old position.
- **L2 Parity.** For `testDeleteHandler` and `Archisurance`: duplicate a view and undo, move an object and undo, then save: the bytes of `saved.archimate`. Duplicate a view of `Archisurance`, save and read again: the copy's content equals the original's when the ids are left out, and the integrity check passes.
- **L3 UI.** Duplicate an element and a view; cut and paste with the keyboard; one drag onto a folder and one refused drag. The sidebar with its context menu open passes the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
