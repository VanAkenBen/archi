# CNV-19 Canvas: marquee, keyboard, context menu and tooltips

Milestone: M4 · Depends on: CNV-01, EDT-03 · Introduces: Marquee; keyboard selection; Select All and Select Objects of Same Type; context menu; tooltips

## 1. Goal

The selection of CNV-01 can also be made by dragging a marquee and with the keyboard, and two commands select many items at once. A right-click opens a context menu with the commands the Java app has in its menu, each filled in by the spec that builds it. Resting the pointer on an object or a connection shows a tooltip with its name and type, as the Java app does. Nothing here changes the model.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate` and its view "Actor Cooperation view". Open the same view in the Java app beside it.
2. Drag from empty space across three objects. A marquee follows the pointer; on release everything it touched is selected. Hold Shift and drag over two more: they are added.
3. Press ⌘A: all 47 objects and connections are selected. Press Esc: none.
4. Click the canvas, then press Tab four times: the selection steps through four objects, from the top of the view down and from left to right, a container before the objects inside it, and each is scrolled into sight. ⇧Tab steps back. Keep pressing Tab: after the last object come the connections, and after the last connection the first object again.
5. With one object selected, hold Option and press Tab twice: a focus ring moves on two items and the selection stays. Press Space: that item is added and is now the one selected last. Press Space again: it leaves the selection.
6. Press Page Down and Home: the view scrolls. Press ⌃Tab: the focus leaves the canvas for the next control of the window; ⌃⇧Tab brings it back. Tab alone never leaves the canvas.
7. Right-click an actor that is not selected: it becomes the selection and a menu opens. Choose Select Objects of Same Type: every actor on the view is selected.
8. Select one actor with Tab and press the system's key for a context menu (⌃Return; check on macOS 27): the same menu opens at the actor.
9. Right-click an actor again: the menu has Set Concept Type with the element types under their layers. Choose Business ▸ Business Role and confirm if EDT-03 asks: the object is drawn as a role and the tree shows a role. Press ⌘Z.
10. Right-click empty space: the menu has what applies to the view, and no Set Concept Type.
11. Open the Edit menu: Select All and Select Objects of Same Type are there, so both work without the pointer.
12. Rest the pointer on an actor: a tooltip shows its name and "Type: Business Actor". On a connection: the relationship's name, its type and a sentence that names both ends. The Java app shows the same texts.
13. Open "Goal and Principle View" and rest the pointer on a group: the tooltip says "Group".

## 3. Data model

Nothing in the model or the file. New in `ArchimateCanvas`:

- `Marquee`: from a rectangle on the view to the objects and connections it touches.
- `CanvasSelection` (CNV-01) gets the focus mark: the one item the keyboard is on. It is the item selected last, or the item ⌥Tab moved it to, which need not be selected.
- `KeyboardOrder`: the items of a view in the order Tab follows.
- `CanvasContextMenu`: the menu for a selection, built from the groups in §4; later specs add their commands to their group.
- `CanvasTooltip`: the text for an object or a connection.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/AbstractDiagramEditor.java` (`DiagramRootEditPart`): the marquee on a drag from empty space.
- `D/AbstractPaletteRoot.java`: the six marquee tools. `D/figures/MarqueeSelectionFigure.java`: the rectangle.
- `D/actions/SelectAllAction.java`, `D/actions/SelectSameObjectTypeAction.java`.
- `D/AbstractDiagramEditorContextMenuProvider.java`, `D/ArchimateDiagramEditorContextMenuProvider.java`: the context menu.
- `com.archimatetool.editor/plugin.xml` (the contribution to `ArchimateDiagramEditorContextMenuProvider`), `E/actions/SetConceptTypeExtensionContributionFactory.java`: Set Concept Type in that menu.
- `D/figures/ToolTipFigure.java`, `D/figures/AbstractDiagramModelObjectFigure.java` (`getToolTip`), `D/figures/diagram/GroupFigure.java`, `D/figures/diagram/DiagramModelReferenceFigure.java`, `D/figures/diagram/LineConnectionFigure.java`, `D/figures/connections/AbstractArchimateConnectionFigure.java`, `D/figures/connections/AccessConnectionFigure.java`: the tooltips.
- `E/ui/ArchiLabelProvider.java` (`getLabel`, `getRelationshipSentence`): the texts in them.

Behaviour that must match:

- **Select All** (`SelectAllAction`): every object at every depth of nesting, plus each connection that starts or ends at one of them. On "Actor Cooperation view" (id `4165`) of Archisurance that is 47.
- **Select Objects of Same Type** (`SelectSameObjectTypeAction`): take the type of each selected item: for an ArchiMate object or connection the type of its concept, for anything else its own class. Select every object and connection on the view with one of those types. Do nothing when that gives one item or none.
- **Context menu:** the commands of the Java menu, each added by the spec that builds it. The table gives the groups, top to bottom.

| Group | Commands | Spec |
|---|---|---|
| Clipboard | Cut, Copy, Copy As Image, Paste, Paste Special | CNV-08; Copy As Image calls APP-05 |
| Delete | Delete from View, Delete from Model, Delete from View (keep children); Delete Bendpoints | CNV-09; CNV-06 |
| Object | Invert Connection Direction; Set Concept Type ▸; Rename | CNV-06; EDT-03; CNV-20 |
| Select | Select in Model Tree; Select Objects of Same Type; Generate View For | CNV-14; this spec; CNV-16 |
| Export | Export ▸ View As Image… | this spec, calling APP-01 |
| Arrange | Order ▸, Position ▸ | CNV-10 |
| View | Connection Router ▸; Viewpoint ▸ | CNV-06; CNV-14 |
| Inspector | Show Inspector (Java: Properties) | this spec |

  A command that does not apply to the selection is left out, as the Java menu leaves out its optional items. A right-click on an item outside the selection selects it first; on empty space the menu is the view's.
- **Set Concept Type** is in the menu, just before Rename, when the selection holds the object of an element that is not a junction, or the connection of a relationship. EDT-03 builds the submenu and its command for a set of concepts; this spec hands it the concepts of the selected objects and connections, each once.
- **Tooltips** appear when the pointer rests on an object or a connection (Java: "Show tooltips in Views", on by default). The lines are:
  - Any object: its name; if the name is empty, the default name of its type.
  - The object of an ArchiMate element: a second line "Type: " and the element type, such as "Type: Business Actor".
  - A group: the one line "Group", not its name.
  - A view reference: the name, and "Type: View Reference".
  - The connection of a relationship: the relationship's name, or its type's default name if empty; "Type: " and the relationship type; and the sentence that describes it between its two ends (`getRelationshipSentence`), such as "A is assigned to B" or "A is composed of B"; when one end is a junction it is "A connects to B". For an access relationship the type line ends with the kind: "(write)", "(read)", "(access)" or "(read/write)".
  - A plain connection: its name or the default name, and "Type: Connection".

  A tooltip shows the name, never the text a label expression makes of it.

Different on purpose:

- **One marquee instead of six tools (D-12).** The Java palette has six marquee tools: objects or connections, touched or fully inside, with or without the connections between them. **Assumed:** one marquee, started by dragging from empty space, that selects every object and connection it touches, as Finder and Keynote do. Shift or Command adds to the selection.
- **The marquee's look (D-12).** A rectangle filled with the accent colour at low opacity; the Java app's marching ants are not copied.
- **Undo and Redo are not in the context menu,** as on a Mac; they are in the Edit menu (EDT-01).
- **Arrow keys.** In the Java app they move the selection to a neighbouring object (GEF's key handler, not in this repository). Here they move the selected objects (CNV-02), as in Mac drawing apps, and Tab steps through the items. What is kept of the Java app is a focus that can move without selecting, and Space to select it. **Assumed.** The one table of canvas keys is in CNV-23.
- **Tooltips are the system's (D-2).** Plain text in the system's tooltip, which sets its own delay and width. The Java tooltip makes the name bold and the sentence italic and wraps at 400 pixels.
- **No setting for tooltips;** they are on, the Java default. **Assumed.**
- Lock, in the Java menu, exists only for canvas views (CAN-01).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the keyboard path, and `ios-localization` for the menu titles and the tooltip texts (CLAUDE.md).

- Pointer: drag from empty space for a marquee; right-click or Control-click for the menu; rest the pointer for a tooltip.
- Keyboard, **Assumed**. The one table of canvas keys is in CNV-23. This spec builds these rows of it:
  - ⌘A selects all.
  - Tab and ⇧Tab select the next or previous item alone and scroll it into sight. The order: the objects from top to bottom, then left to right, by their top left corner; a container before the objects inside it, which follow in the same way; then the connections, in the order of their source. It wraps around. CNV-18 reads a view to VoiceOver in this same order.
  - ⌥Tab and ⌥⇧Tab move the focus mark to the next or previous item; the selection does not change. The focus mark is a ring in the system's focus colour around that item.
  - Space adds the item under the focus mark to the selection, or takes it out. An added item is the one selected last. It acts when the key is released with no drag in between, so that holding Space to pan (CNV-01) does not change the selection.
  - ⌃Tab and ⌃⇧Tab leave the canvas for the next or previous control of the window, as from a text view. Tab never leaves it.
  - Page Up, Page Down, Home and End scroll the view; they are the scroll view's own keys.
  - The system's key for a context menu (⌃Return; check on macOS 27) opens the context menu of the selection, at the item selected last.
  - Esc cancels the innermost of: the in-place editor (CNV-20); an open menu, popover or sheet; a drag, the marquee included; an armed tool, which goes back to Select (CNV-03). With none of those it clears the selection (CNV-01).
- Every command of the context menu is also in the menu bar, so it can be reached without the pointer: Select All and Select Objects of Same Type in Edit, Show Inspector in View, the others where their own spec puts them.
- A tooltip needs the pointer; the same facts are in the inspector, and VoiceOver reads them from CNV-18's elements.
- The context menu is a standard `NSMenu`; the tooltip is the standard one of `NSView`.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

None: selecting changes no model. Set Concept Type changes it, and what it writes is in EDT-03.

## 8. Localization

New strings in the String Catalog: Select Objects of Same Type, Show Inspector, Export, View As Image…, "Type: %@", Group, View Reference, Connection, and the four access kinds. Select All is the system's. The type names come from the table RND-03 introduced. The twelve sentences of `getRelationshipSentence` (one per relationship type and one for a junction) are added here; CNV-04 uses them too.

## 9. Tests

- L1 Unit: the Tab order for a view with nested containers and connections, and that it wraps; ⌥Tab moving the focus mark alone; Space adding an item as the one selected last and taking it out, and not acting after a Space-drag; the Esc order; the marquee (touching an edge counts, nested children, connections, adding with Shift); Select All; Select Objects of Same Type for one type, two types and a single match; the menu's groups for an element, a connection, a note, a mixed selection and empty space, including when Set Concept Type is listed; the tooltip lines for each kind in the list above, with an empty name and with a label expression. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/actions/SelectAllActionTests.java` (47 items).
- L2 Parity: none of its own: nothing is written. The tooltip texts are compared by hand with the Java app in step 12.
- L3 UI: steps 2 to 11 of the click-through on Archisurance, with a check that Tab does not leave the canvas and ⌃Tab does; the accessibility audit on the window with the context menu's commands reached through the menu bar, light and dark.
- L4 Performance, on a view of `large`: Select All and a marquee across the whole view stay under 16 ms per frame; the tooltip text for the item under the pointer is found within one frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
