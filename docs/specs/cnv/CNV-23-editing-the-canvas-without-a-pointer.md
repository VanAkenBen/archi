# CNV-23 Editing the canvas without a pointer

Milestone: M4 · Depends on: CNV-04, CNV-07, CNV-15, CNV-18, CNV-22 · Introduces: the one keyboard model of the canvas; Move Into and Out of Container; the plain connection in Connect…; move and resize from VoiceOver; the keyboard-only test of the canvas

## 1. Goal

Every edit of a view that the earlier canvas specs do with a drag has a way that needs no pointer, for people who work with the keyboard, with Full Keyboard Access or with VoiceOver. Most of those ways exist by now, each built by the spec that owns the edit. This spec fixes the one set of keys they all follow, adds the ways that are missing (putting objects into and taking them out of a container, a plain connection between two selected objects, move and resize from VoiceOver), and proves the whole: one test that models a small view from an empty one with the keyboard only. Two edits stay pointer-only and are named as such.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate`. Put the mouse aside. Make a new view from the tree with the keyboard (TRE-01) and move the focus to its canvas.
2. Press ⇧A and create a business actor, then a business role (CNV-22). Name each when its name is edited in place (CNV-20).
3. Press Tab until the actor is selected. Hold Option and press Tab until the focus mark is on the role, then press Space: both are selected, the role last. Choose Edit > Connect… (CNV-15) and "Assigned to". The connection appears.
4. Select the role alone with Tab. Press → three times and ⇧↓ once: it is 3 to the right and 10 down. Press ⌥→: it is 1 wider (CNV-02). Press Return, type a new name, press Return (CNV-20).
5. Create a group with ⇧A. Select the actor with Tab, add the role and then the group with ⌥Tab and Space, so that the group is selected last, and choose Edit > Move Into Container. Both are children of the group and stay where they were on screen, or stand at its top left if they were outside it. Select the role and choose Edit > Move Out of Container: it is a child of the view again, at the same place on screen.
6. Create a note with ⇧A. Select the note and the actor and choose Edit > Connect…: the menu has one item, Connection. Choose it: a plain connection joins them.
7. Select the actor and the role, press ⌃Tab until the palette has the focus, go to Composition with the arrow keys and press Return: the system beeps, because an actor is not composed of a role. Go to Association and press Return: an association joins them.
8. Select "Layered View" in the tree and choose Add to View (CNV-07): a view reference appears on the canvas. Align two objects (CNV-10), change a fill colour in the inspector (CNV-11), copy and paste one object (CNV-08), delete one from the view (CNV-09), press Esc to clear the selection, and undo everything back to the empty view. Press ⌃Tab: the focus leaves the canvas. Nothing needed the pointer.
9. Turn on Full Keyboard Access and repeat steps 2 to 8: the focus mark is always visible on the canvas, in the popovers and in the inspector.
10. Turn on VoiceOver. After each arrow key VoiceOver says the new position, after ⌥→ the new size. Use VoiceOver's own Move and Resize commands on an object: it moves and resizes under the rules of CNV-02.
11. Save, and open the file in the Java app: the view is there with the group, its children, the connections and the reference.

## 3. Data model

No model change and no new command type:

- Move Into Container and Move Out of Container give the commands of a drop in CNV-04.
- The plain connection gives CNV-05's command for a plain connection.
- A frame set by an assistive app gives the set-bounds command of CNV-02.

New in `ArchimateCanvas`: `ContainerMove`, which works out for a selection whether the two commands are enabled, the new parent and the new bounds of each object.

## 4. Java reference

The Java app has none of the commands this spec adds; it does these edits with drags. What a drag does must be what the new commands do. Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- Into and out of a container: `diagram/policies/BasicContainerEditPolicy.java` (`getOrphanChildrenCommand`, `RemoveObjectCommand`), `diagram/policies/DiagramLayoutPolicy.java` (`createAddCommand`, `AddObjectCommand`), `diagram/policies/ArchimateContainerLayoutPolicy.java` (`getAddCommand`).
- Plain connection: `diagram/policies/ArchimateDiagramConnectionPolicy.java` (`isValidConnectionSource`, `isValidConnection`), `diagram/commands/CreateDiagramConnectionCommand.java`.
- Bounds: `diagram/commands/SetConstraintObjectCommand.java` (`canExecute`).
- Pointer-free already: `diagram/actions/DeleteBendpointsAction.java`, `diagram/actions/SelectAllAction.java`, `diagram/actions/SelectSameObjectTypeAction.java`.
- Keys: `diagram/AbstractDiagramEditor.java` (`configureGraphicalViewer`) installs GEF's `GraphicalViewerKeyHandler`, which is not in this repo. As known from GEF 3.x, and to be checked in the Java app: the arrow keys move the selection to the nearest object in that direction, ⌥↓ goes into a container and ⌥↑ out of it, `/` goes to an object's connections, ⌃ with an arrow key moves the focus without selecting and Space selects what has the focus.

Behaviour that must match:

- **Moving to another parent** is two commands in one undo step named "Move Elements": remove the object from its old parent, then add it to the new one with its new bounds, at the end of the new parent's children. Undo puts it back at its old index with its old bounds.
- **Bounds in the new parent** are in the new parent's coordinates. In a parent that is not the view itself, x and y below 0 become 0.
- **Nesting relationships.** When the new parent is an ArchiMate object and the setting for it is on, CNV-04's question about the relationships to create is asked for the ArchiMate objects moved in. Moving out removes no relationship.
- **Plain connection.** Allowed when at least one of the two ends is a note, a group or a view reference; the other end may be anything, also an ArchiMate object or a connection. Not allowed between two ends that are both ArchiMate objects or connections. An object may be connected to itself. The command is named "Create Connection"; after it the new connection is selected.
- **Set bounds.** Inside a container that is not the view, a position with x or y below 0 is refused. The smallest size is CNV-02's.
- **Locked objects** (CNV-14) take none of these changes.

Different on purpose:

- **The keys.** The Java app's arrow keys move the selection to a neighbour. A Mac has its own convention for a drawing surface, the one Keynote and Pages follow: Tab steps through the objects and the arrow keys move them. Where a Mac has a convention it wins over the Java app's key (D-12). What is kept of the Java app is the focus that can move without selecting, and Space to select it.
- **The commands** below are new. The Java app's canvas cannot be edited without a pointer; this app must be usable with the keyboard on every screen (CLAUDE.md, DESIGN §6).

## 5. UI on macOS

**Skills:** load `ios-accessibility` first; `apple-hig` for keyboard conventions; `swiftui-pro` for hosting; `ios-localization` for the strings.

**Decided (D-16):** the keys of the canvas, one model for CNV-01 to CNV-22. The spec named in a row builds that row. Where another canvas spec still marks one of these keys "Assumed", D-16 settles it.

| Key | What it does on the canvas | Spec |
|---|---|---|
| Tab, ⇧Tab | Select the next or previous item alone and scroll it into sight. The order is CNV-18's reading order: objects, a container before its children, then connections. It wraps around. | CNV-19 |
| ⌥Tab, ⌥⇧Tab | Move the focus mark to the next or previous item; the selection does not change. | CNV-19 |
| Space | Add the item under the focus mark to the selection, or take it out. An added item is the one selected last. It acts when the key is released, and only if nothing was dragged meanwhile: holding Space and dragging pans the view (CNV-01). | CNV-19 |
| ⌘A | Select all. | CNV-19 |
| Arrow keys | Move the selected objects by 1; with ⇧ by 10. With nothing selected they scroll the view. | CNV-02 |
| ⌥ with an arrow key | Resize the selected objects by 1 from the bottom right corner; with ⇧ by 10. | CNV-02 |
| Return | With one item selected: edit its name, or a note's text, in place. In the editor Return commits a name; in a note it starts a new line and ⌘Return commits. | CNV-20 |
| Esc | Cancels the innermost of: the in-place editor, an open menu, popover or sheet, a drag, an armed tool (back to Select). With none of those it clears the selection. | CNV-01, CNV-03, CNV-20 |
| ⌃Tab, ⌃⇧Tab | Leave the canvas for the next or previous control of the window, as from a text view. Tab never leaves it. | CNV-19 |
| Page Up, Page Down, Home, End | Scroll the view; the scroll view's own keys. | CNV-19 |
| The system's key for a context menu (⌃Return; check on macOS 27) | Open the context menu of the selection. | CNV-19 |
| ⇧A, ⌘/, Delete, ⇧Delete, ⌘C, ⌘X, ⌘V, ⌘D, ⌘Z | As their own specs say. | CNV-22, CNV-10, CNV-09, CNV-08, EDT-01 |
| Return or Space on a palette entry (the arrow keys move between entries) | Use the entry on the canvas's selection at once; no tool stays armed without a pointer. An element, note, group or legend entry creates the object in the one selected container, else in the middle of the visible part of the view. A relationship entry, or Connection, connects the item selected first to the item selected last when exactly two are selected and the rules allow it; else the system beeps. Magic Connector is Edit > Connect…. Format Painter is Copy Style when empty and Paste Style when primed. | CNV-03, CNV-04, CNV-05, CNV-13, CNV-15, CNV-22 |

The pointer-free path of every canvas edit. Rows marked "here" are built by this spec; the others are checked here with Full Keyboard Access and VoiceOver.

| Edit | With a pointer | Without |
|---|---|---|
| Select | click, Shift-click, marquee | the keys above, Select Objects of Same Type |
| Move and resize | drag, drag a handle | the arrow keys; here: VoiceOver's Move and Resize |
| Create | palette and click | ⇧A; Return in the palette |
| Edit a name | double-click | Return; VoiceOver's Edit Name (CNV-18) |
| Nest | drag into or out of a container | Return in the palette with a container selected; here: Move Into Container, Move Out of Container |
| Connect | drag from source to target | Connect…; Return in the palette; here: the plain connection in Connect… |
| Reconnect (CNV-21) | drag an end | none, see below |
| Bendpoints, router, direction (CNV-06) | drag on a line; menus | Delete Bendpoints, the router and Invert Connection Direction from the menus. Adding and moving a bendpoint: none, see below |
| From the tree | drag | Add to View (CNV-07) |
| Copy, paste, delete, and CNV-10 to CNV-17 | menus and keys | the same keys; the keyboard path each spec states |

Built here:

- **Edit > Move Into Container.** Enabled when two or more objects are selected and the one selected last may hold all the others under CNV-04's rules. Objects that are already its children, and the container's own ancestors, make it disabled. Each object keeps its place on screen when its top-left corner lies inside the container; otherwise it goes to 10, 10 in the container, and each further such object 10 more to the right and down. Assumed.
- **Edit > Move Out of Container.** Enabled when every selected object has a parent that is not the view. Each goes to its parent's parent and keeps its place on screen.
- **Connect… with a plain connection.** With two items selected of which at least one is a note, a group or a view reference, the menu of CNV-15's Connect… has one item, Connection, from the one selected first to the one selected last.
- **Move and resize from VoiceOver.** CNV-18's element for a diagram object accepts a new frame from an assistive app (`NSAccessibilityLayoutItem`), turns it into the parent's coordinates at the current zoom, and applies it with the set-bounds command.
- **What VoiceOver hears after a key.** After the arrow keys the new position ("x 300, y 120"), after ⌥ with an arrow key the new size ("200 by 60"), once per burst of presses; after a refused move, nothing changes and the system beeps.

Stays pointer-only. Assumed, and asked of the owner in the first round:

- **Reconnecting an end** (CNV-21): there is no way without a pointer in the first release. Deleting the connection from the view and connecting again is not the same edit: it draws a relationship between the new ends and leaves the old relationship as it was. **Adding and moving a bendpoint** (CNV-06): instead, the Manhattan router, or Delete Bendpoints.

## 6. Automation

None.

## 7. File compatibility

Nothing of its own. The commands write what CNV-02, CNV-04 and CNV-05 write: `bounds`, the place of a `child` under its parent, a connection element. The Java app reads the result as its own.

## 8. Localization

New strings in the String Catalog: Move Into Container, Move Out of Container, "Move Elements" as undo name, Connection as the menu item, and the spoken position and size ("x %lld, y %lld", "%lld by %lld").

## 9. Tests

- **L1 Unit** (`ArchimateCanvasTests`):
  - `ContainerMove`: enabled and disabled cases (one object; last selected is a note; an object already inside; the container's parent in the selection); the bounds of an object that lies inside the container, outside it, and of three outside it; move out from a group in a group and from a group on the view; x and y clamped at 0; undo restores parent, index and bounds; the nesting question is asked for an ArchiMate parent only.
  - Plain connection: a table of pairs (note and element, group and group, reference and connection, element and element, connection and connection) against allowed or not; an object with itself.
  - A frame set at 50% and at 200% zoom, on a nested object, gives the right bounds.
  - No Java test exists for these; `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/policies/ArchimateDiagramConnectionPolicyTests.java` is carried over for the plain-connection cases if CNV-05 has not done so.
- **L2 Parity:** none new.
- **L3 UI:** click-through steps 1 to 8 as one XCUITest that uses the keyboard only and finds objects by their identifier (CNV-18); it presses every key of the table at least once and checks that Tab does not leave the canvas and ⌃Tab does. The accessibility audit runs on the window in the light and in the dark appearance. Not automated, and listed in the pull request as done by hand: step 9 with Full Keyboard Access and step 10 with VoiceOver.

## 10. Done when

Tested code is merged to `dev` and the click-through passes, with the keyboard alone, with Full Keyboard Access and with VoiceOver.
