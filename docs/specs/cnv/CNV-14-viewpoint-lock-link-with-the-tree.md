# CNV-14 Viewpoint, lock, link with the tree

Milestone: M4 · Depends on: CNV-19, TRE-02 · Introduces: viewpoint on a view; lock; selection link

## 1. Goal

Three small things around a view. A modeller sets the view's viewpoint, and the canvas, the palette and the tree follow it. A modeller locks an object so that it cannot be moved or changed by accident. And the selection on the canvas and in the model tree can be linked, so that selecting on one side selects on the other; a command also shows a selected object in the tree once. The viewpoint and the lock are commands on the document's undo (EDT-01); the link changes no model.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Layered View". View > Viewpoint has a checkmark at Layered.
2. Choose View > Viewpoint > Organization. Objects whose type the Organization viewpoint does not allow are drawn ghosted (RND-15), the palette offers only allowed types (CNV-03), and the tree greys the concepts that are not allowed (TRE-02). Edit > Undo brings Layered back; the three follow again.
3. Right-click the empty canvas: the context menu has the same Viewpoint submenu. Click the empty canvas and look at the inspector: its Viewpoint pop-up shows the same value and changes it too.
4. Choose View > Viewpoint > None, save, and open the file in the Java app: the view has no viewpoint there. Set one in the Java app, save, reopen here: it shows.
5. Choose View > Link Model Tree to View. Select an element on the canvas: the tree selects and reveals it. Select a relationship in the tree: its connection on the canvas is selected and scrolled into sight. Select an element that is not on the view: the canvas selection is cleared.
6. Open "Archimate View" and select a view reference: the tree selects the view it points to. Click the empty canvas: the tree selects "Archimate View".
7. Turn the link off. Select two elements on the canvas, right-click, choose Select in Model Tree: the tree shows and selects both; later selections no longer follow.
8. Lock: open a copy of `native/Reference/corpus/canvas-bmc.archimate` and its canvas view. Its blocks are locked: a selected block shows no handles, cannot be dragged, resized or deleted, and the inspector's Appearance controls are disabled. Right-click it and choose Unlock: it has handles and can be moved. Undo locks it again. Assumed: this step needs CNV-01's selection to work on a canvas view; see section 4.
9. Do steps 2, 5 and 7 with the keyboard only.

## 3. Data model

No new model field: `viewpoint` on an ArchiMate view (MDL-02, with the viewpoints of MDL-04) and `locked` on lockable objects (MDL-06) exist.

New:

- `LockCommand` (`ArchimateCanvas`): sets `locked` on one object; undo sets it back.
- `SelectionLink` (app): keeps the tree's selection and the views' selections in step while the setting is on.
- One app setting, `linkTreeToView`, off by default, kept in the app's own settings and not in the model file.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/` unless a bundle is named:

- Viewpoint: `diagram/actions/ViewpointAction.java`, `propertysections/ViewpointSection.java`, `diagram/ArchimateDiagramEditor.java` (`setViewpoint`, `notifyChanged`), `diagram/ArchimateDiagramEditorActionBarContributor.java` and `diagram/ArchimateDiagramEditorContextMenuProvider.java` (the two menus), `com.archimatetool.model/src/com/archimatetool/model/viewpoints/ViewpointManager.java`.
- Lock: `diagram/actions/LockObjectAction.java`, `diagram/commands/LockObjectCommand.java`, `propertysections/LockedSection.java`, `diagram/policies/LockedResizableEditPolicy.java`, `diagram/policies/DiagramLayoutPolicy.java`, `diagram/policies/PartComponentEditPolicy.java`, `diagram/editparts/AbstractBaseEditPart.java`, `diagram/editparts/DiagramConnectionEditPart.java`, `diagram/actions/CopyAction.java`; `com.archimatetool.model/src/com/archimatetool/model/ILockable.java`; `com.archimatetool.canvas/src/com/archimatetool/canvas/CanvasEditorActionBarContributor.java`.
- Link: `views/tree/TreeSelectionSynchroniser.java`, `views/tree/actions/LinkToEditorAction.java`, `diagram/actions/SelectElementInTreeAction.java`, `diagram/AbstractDiagramEditor.java` and `diagram/ArchimateDiagramEditor.java` (`selectObjects`).

Viewpoint, behaviour that must match:

- An ArchiMate view has one attribute `viewpoint`: the viewpoint's id, such as `layered`. The empty string means None and is not written. Sketch and canvas views have none.
- The list is None first, then the 25 viewpoints sorted by name, compared character by character (`String.compareTo`), not by the user's language.
- Choosing a viewpoint is one command that sets the attribute; undo sets the old id back. Choosing the one that is already set does nothing.
- It is offered in three places: View > Viewpoint, the Viewpoint submenu of the view's context menu, after Connection Router, and a Viewpoint pop-up in the inspector when the view itself is selected (not for a view reference).
- Nothing is refused or removed by a viewpoint. What follows the attribute is display only: ghosting or hiding (RND-15), the palette's types (CNV-03), the greyed concepts in the tree (TRE-02), and the lists of the magic connector (CNV-15) and of the new-element shortcut (CNV-22). All of them must follow the change at once, also on undo.

Lock, behaviour that must match:

- Only four classes can be locked in the Java app, all from the canvas plug-in: block, sticky, image and connection of a canvas view. **No object of an ArchiMate or sketch view has `locked`**, so on those views Lock is never offered.
- `locked` is a boolean attribute, written only when true.
- Lock and Unlock are one menu item. It reads the first lockable object in the selection: when that one is unlocked the item is Lock and locks every lockable object in the selection, otherwise it is Unlock and unlocks them all. One undo step. The item is in the context menu only when the selection has a lockable object, and in the Edit menu of a canvas view. The inspector has a Locked checkbox for lockable objects.
- A locked object can be selected. It shows no handles and cannot be dragged or resized. It is not deleted from the view and not copied. A locked connection has no end handles, no bendpoint handles, no in-place label editing and is not deleted.
- Every command of CNV-10, CNV-11, CNV-12, CNV-13 and the format painter of CNV-22 skips a locked object, and the inspector disables its controls when the first selected object is locked.

Link, behaviour that must match:

- The setting is off by default (`LINK_VIEW`) and is toggled by "Link to View" in the tree's toolbar.
- While on, a change of selection on a view selects and reveals in the tree: the concept of each selected ArchiMate object or connection, the view a selected view reference points to, and the view itself when the view is what is selected. Notes, groups and other objects add nothing.
- While on, a change of selection in the tree selects on every open view: all diagram objects and connections of a selected concept on that view, and the view references to a selected view. The first is scrolled into sight. A view that shows none of them gets an empty selection.
- While on, bringing a view to the front selects that view in the tree. Turning the setting on applies the last selection once.
- A selection made by the link never triggers the link back.
- Select in Model Tree, in the context menu, works whatever the setting: it shows the tree and selects the concepts and views of the selection as above. It is enabled when the selection holds the view, a view reference, or an ArchiMate object or connection.

Different on purpose:

- One window holds one model (D-7), so the link works inside one window: its tree and the views open in it.
- The toggle is a View menu command with a checkmark, not a toolbar button in the tree (D-2, D-12). Assumed; the tree's own toolbar belongs to TRE-02.
- Assumed: Lock is built here as the row asks, although the Java app has nothing to lock on an ArchiMate view. Until CAN-01 its only use is on a canvas view a file already holds. The owner is asked whether to move it to CAN-01.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the menu states and the announcements, and `ios-localization` for the strings.

- **View > Viewpoint:** a submenu with None and the 25 names, a checkmark on the current one; shown only for an ArchiMate view. The same submenu is in the canvas context menu (CNV-19), after Connection Router.
- **Inspector:** the Viewpoint pop-up of a selected view uses the same command (INS-01 may already have made it editable; then nothing is added).
- **Lock / Unlock:** in the canvas context menu when the selection has a lockable object, and a Locked checkbox in the inspector's main pane. A locked object's selection outline is drawn without handles.
- **View > Link Model Tree to View:** a checkmark item. **Select in Model Tree:** in the canvas context menu, and in the Edit menu so that it is reachable without a pointer.
- **Pointer path:** the menus and context menus above. **Keyboard path:** the View and Edit menus with the keyboard; the Viewpoint pop-up and the Locked checkbox by Tab in the inspector. No shortcuts: the Java app has none for these.
- VoiceOver: a locked object's canvas element says "locked" (CNV-18). When the link selects something in the other pane, nothing is announced; the focus does not move.

## 6. Automation

None.

## 7. File compatibility

Writes `viewpoint` on a view and `locked` on a lockable object through FMT-02, each left out at its default. The link and its setting write nothing to the model file. The Java app reads both attributes as its own.

## 8. Localization

New strings in the String Catalog: Viewpoint, None (the 25 viewpoint names come with MDL-04), Lock, Unlock, Locked, "Link Model Tree to View", "Select in Model Tree", the undo names (Viewpoint, Lock, Unlock) and the spoken word "locked".

## 9. Tests

- **L1 Unit:**
  - Viewpoint: the list's order; set, undo, redo; setting the current id gives no command; None removes the attribute. Carry over `testGetAllViewpoints`, `testNoneViewpoint` and `testGetViewpoint_ReturnsNoneViewpoint` from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/viewpoints/ViewpointManagerTests.java` if MDL-04 has not.
  - Lock: the direction comes from the first lockable object; all lockable objects in the selection change in one step; an object that cannot be locked is ignored; a locked object refuses move, resize, delete and copy.
  - Link: for a selection of an element, a connection, a view reference, a note and the view, the tree items it maps to; for a tree selection of a concept shown twice on a view and of a concept not on it, the canvas selection; no echo.
  - No Java test covers `TreeSelectionSynchroniser`, `LockObjectAction` or `ViewpointAction`.
- **L2 Parity:** none new. FMT-02 covers both attributes with the corpus: `viewpoint` in `Archisurance`, `locked` in the four canvas models (`canvas-bmc` has ten locked objects).
- **L3 UI:** with `Archisurance`, "Layered View": choose another viewpoint from the menu with the keyboard, see the checkmark move, undo. Turn the link on, select a tree row, and read the canvas selection through the inspector's title. The accessibility audit runs on the window in the light and in the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
