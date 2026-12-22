# CNV-10 Align, match size, default size, order

Milestone: M4 · Depends on: CNV-02, CNV-19 · Introduces: position and order actions

## 1. Goal

A modeller tidies a view without dragging: align the selected objects on one edge or centre, give them the same width or height, set them back to their default size, bring an image back to its proportions, and change which object lies in front. Every command works on the selection, changes only bounds or the order of children, and is one step on the document's undo (EDT-01). The commands sit where the Java app has them.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Service Realisation View". Open the same copy in the Java app beside it.
2. Click one object, then Shift-click two more. Choose View > Position > Align Left. The first two move so that their left edge is that of the object clicked last; that one does not move. Do the same in the Java app: the three objects have the same bounds there (compare in the inspector).
3. Choose Align Middle, then Edit > Undo twice. Each undo takes back one alignment.
4. With the three still selected choose View > Position > Match Size. The first two take the width and height of the last; their top-left corners stay.
5. Drag one object larger, then press ⌘/. It becomes 120 by 55, the default size of an element.
6. Open "Layered View". Select a group that holds objects, make it much larger, press ⌘/: it shrinks until it ends 10 below and 10 to the right of its outermost child, and never below 400 by 140.
7. Drag one object half over another. Choose View > Order > Bring To Front, then Send To Back: it changes sides each time. Right-click it: Order and Position are in the context menu with the same items.
8. Select one object only: the align and match items are disabled. Select two objects in different groups: the align items are disabled, the match items are not.
9. Save, and open the file in the Java app: positions, sizes and the order are as you left them.

## 3. Data model

In `ArchimateCanvas`, new:

- `Alignment`: left, center, right, top, middle, bottom.
- `SizeMatch`: width, height, both.
- `OrderChange`: toFront, forward, toBack, backward.
- `OrderCommand`: moves one diagram object to another index among its parent's children and back on undo.

Align, match size, default size and reset aspect ratio make no command type of their own: each gives the set-bounds command of CNV-02 per object, grouped into one undo step.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/AbstractDiagramEditor.java` (`createActions`): registers GEF's stock `AlignmentAction` (six), `MatchWidthAction`, `MatchHeightAction`, `MatchSizeAction`, and Archi's own actions below. GEF's source is not in this repo.
- `diagram/actions/ObjectPositionAction.java`: the four order commands.
- `diagram/actions/DefaultEditPartSizeAction.java`, `diagram/actions/ResetAspectRatioAction.java`.
- `diagram/commands/SetConstraintObjectCommand.java`: the bounds command all of them end in.
- `diagram/policies/DiagramLayoutPolicy.java` (`createChangeConstraintCommand`): no command for a locked child.
- `diagram/figures/AbstractDiagramModelObjectFigure.java` and `diagram/figures/AbstractContainerFigure.java` (`getDefaultSize`).
- `diagram/AbstractDiagramEditorActionBarContributor.java` and `diagram/AbstractDiagramEditorContextMenuProvider.java`: where the commands sit. `com.archimatetool.editor/plugin.xml`: the one shortcut.

Behaviour that must match:

- **Primary selection.** The object selected last is the reference for align and match size. It does not change.
- **Align** (GEF). Enabled with two or more selected objects that share one parent. Objects with a selected ancestor are left out first; connections do not count. With reference `r` and object `o`, in the parent's coordinates:
  - Left `o.x = r.x`; Right `o.x = r.x + r.width − o.width`; Top `o.y = r.y`; Bottom `o.y = r.y + r.height − o.height`.
  - Center `o.x = r.x + r.width/2 − o.width/2`; Middle `o.y = r.y + r.height/2 − o.height/2`. Sizes do not change.
  - Rounding of Center and Middle when the difference is odd: expected is the floor of the result computed in fractions (GEF's precision rectangles). Check it in the Java app before building: centre an object 55 wide on one 120 wide.
- **Match Width, Match Height, Match Size** (GEF). Enabled with two or more selected objects; they need not share a parent. Every object but the reference gets the reference's width, height or both. Its x and y stay, and its children are not moved. An object that cannot be resized (a junction, `LeafEditPart`) is skipped.
- **Default Size.** Per selected object: width and height become the default, x and y stay; an object that already has that size gets no command. The default is, in this order:
  1. the pixel size of its custom image, when the image position is Fill and the object has no children;
  2. for an object with children: the largest `child.x + child.width + 10` and `child.y + child.height + 10`, and at least the type's default in each direction;
  3. the type's default from RND-03: 120 by 55 for an element (a setting in the Java app), a square of the smaller side for a function or a principle in its second figure, 400 by 140 for a group and a grouping, 185 by 80 for a note, 15 by 15 for a junction, 120 by 55 for a view reference; a legend's own computed size (RND-14), or 210 by 320 when that is empty; an image object's picture size, or 200 by 150 without a picture.
- **Reset Image Aspect Ratio.** For an image object that has a picture and for an object whose custom image has position Fill. Skipped when width or height is below 1. With `ratio = imageHeight / imageWidth`: nothing happens when it differs from `height / width` by 0.01 or less; else, when `width < height`, `width = Int(height / ratio)`, otherwise `height = Int(width × ratio)`. x and y stay.
- **Order.** The order of a parent's children is the drawing order and the order of the `child` elements in the file. Bring To Front moves the object to the last index, Bring Forward one up, Send To Back to index 0, Send Backward one down. With several objects selected the moves are applied one after the other, in selection order, each from the index the object has at that moment. An object already at that end gets no command; the item is disabled when no selected object can move. Order is among siblings only. Connections always draw above every object and have no order.
- **Bounds rule.** Inside a container that is not the view itself, x and y may not go below 0 (`SetConstraintObjectCommand.canExecute`).
- **Locked objects** (CNV-14) are skipped by every command here.
- **Undo.** One step per menu command, restoring the old bounds or the old index of every object.
- **Where.** View > Order with the four items; View > Position with Align Left, Center, Right, then Top, Middle, Bottom, then Match Width, Height, Size, then Default Size and Reset Image Aspect Ratio. Both submenus are also in the view's context menu. Default Size is ⌘/; the others have no shortcut.

Different on purpose:

- All results are computed in model units, so they do not depend on the zoom. GEF computes through the zoomed screen rectangle (inferred from GEF, not read).
- The Java app shows eleven buttons for these commands in its main toolbar. Here they are menu commands only (D-2, D-12: a standard toolbar). Assumed: no toolbar items; APP-01 owns the toolbar.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the menu items' states, and `ios-localization` for the strings.

- **Menus.** View > Order and View > Position as in section 4, with separators between the groups. Assumed: they stay in the View menu, where the Java app has them (D-12), and are not moved to an Arrange menu as in Pages or Keynote.
- **Context menu.** The same two submenus are added to the canvas context menu of CNV-19.
- **Pointer path:** select with click and Shift-click (CNV-01) or a marquee (CNV-19), then the menu or the context menu.
- **Keyboard path:** select with the keyboard (CNV-19), then ⌘/ for Default Size, or the View menu through the menu bar with the keyboard. No other shortcuts: the Java app has none and a Mac has no convention for them.
- A disabled item says nothing more; no alert is shown when a command has nothing to do.
- The undo menu names the command: "Undo Align Left", "Undo Bring To Front".

## 6. Automation

None.

## 7. File compatibility

Writes only what FMT-02 already writes: the `bounds` of diagram objects and the order of `child` elements inside their parent. The Java app reads both as its own.

## 8. Localization

New strings in the String Catalog: the two submenu titles, the fifteen command names and their undo names.

## 9. Tests

- **L1 Unit** (`ArchimateCanvasTests`):
  - Align: a table of reference and object bounds against the expected x or y for the six alignments, with odd differences; the reference never moves; different parents disable it; a selected child of a selected parent is left out.
  - Match: width, height, both; x and y unchanged; a junction is skipped.
  - Default size: an element, a function in its second figure, a group with and without children, an object with a Fill image, an image object with and without a picture.
  - Reset aspect ratio: the 0.01 tolerance, both branches, truncation.
  - Order: each of the four changes on a list of four children, with one and with two selected; nothing to do at the ends; undo restores the list.
  - A locked object is skipped everywhere.
  - No Java test exists for these actions (`tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/actions/` holds two other classes). `testGetDefaultSize` in `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AbstractDiagramModelObjectFigureTests.java` is carried over here if RND-03 has not done so.
- **L2 Parity:** none new; bounds and child order are covered by FMT-02.
- **L3 UI:** with `Archisurance` open: the items are disabled without a selection; after Select All they are enabled; Align Left followed by Undo leaves the document unchanged. The accessibility audit runs with the View menu's window in the light and in the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
