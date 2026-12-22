# CNV-15 Magic connector, new-element shortcut, format painter

Milestone: M4 · Depends on: CNV-05, CNV-11 · Introduces: the three fast tools

## 1. Goal

Three tools that make drawing faster. The magic connector draws a line from an object and then offers only what ArchiMate allows: the relationships between two existing objects, or a new element together with its relationship. The new-element shortcut opens a small list of types at the pointer and creates the chosen one there. The format painter copies the appearance of one object or connection and applies it to others. Each result is one step on the document's undo (EDT-01) and changes the model exactly as the Java app does.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Service Realisation View". Open the same copy in the Java app.
2. Choose Magic Connector in the palette, click a business service, then click another element. A menu lists the relationships allowed from the first to the second, a separator, and those allowed the other way round, worded "Served by", "Realized by" and so on. The lists are the same as in the Java app. Choose one: the connection appears, in the direction chosen. The tool is the selection tool again.
3. Choose Magic Connector, click an element, then click the empty canvas. A menu lists the relationship types that may start at that element; each has submenus Strategy, Business, Application, Technology, Physical, Motivation, Implementation & Migration and Other with the element types allowed as its target. Choose one: a new element appears where you clicked, connected, with its name being edited. One Undo removes both.
4. Repeat step 3 holding ⌘ at the second click: the menu starts with the element types and ends with the relationships.
5. Set the view's viewpoint to Organization (CNV-14) and repeat step 3: only types of that viewpoint are offered.
6. Move the pointer over the empty canvas and press ⇧A. A list of types opens at the pointer with a filter field. Type "serv": the list shrinks and the match is bold. Press ↓ and Return: that element is created at the pointer.
7. Press ⇧A with the pointer over a group: the new element is nested in the group.
8. Choose Format Painter in the palette and click an element that has a fill colour and a font of its own. The tool is primed and its pointer carries that colour. Click three other elements: each takes the fill, line, font and text settings. Click a connection: it takes font, font colour, line colour and line width. Double-click the empty canvas: the painter is empty again.
9. Select the same source, choose Edit > Copy Style (⌥⌘C), select two elements with the keyboard and choose Edit > Paste Style (⌥⌘V): the same result as step 8.
10. Save, and compare the painted objects with the Java app: the same attributes are set there.

## 3. Data model

No new model field. New in `ArchimateCanvas`:

- `MagicConnector`: for a source and an optional target it gives the menu to show, as plain data (relationship types, element types by group, direction), and the command for a choice.
- `NewElementList`: the ordered list of types the shortcut offers for a view, and its filter.
- `FormatPainter`: holds a copy of the source object or connection and the bytes of its image, for the whole app; gives the command that paints a target.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/tools/MagicConnectionCreationTool.java`, `diagram/tools/MagicConnectionModelFactory.java`, `diagram/policies/ArchimateDiagramConnectionPolicy.java` (the cases for a null relationship type), `diagram/ArchimateDiagramEditorPalette.java`; `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java` (`isValidRelationshipStart`, `isValidRelationship`, `getValidRelationships`, `hasDirectRelationship`); `ui/ArchiLabelProvider.java` (`getRelationshipPhrase`).
- `diagram/actions/NewElementHandler.java`; `com.archimatetool.editor/plugin.xml` (the key).
- `diagram/tools/FormatPainterTool.java`, `diagram/tools/FormatPainterInfo.java`, `diagram/tools/FormatPainterToolEntry.java`, `diagram/AbstractPaletteRoot.java`, `diagram/AbstractDiagramEditor.java` (double-click on the palette entry).

Magic connector, behaviour that must match:

- It is the first entry of the palette's Relations group and goes back to the selection tool after one use.
- The source must be an ArchiMate object or connection.
- **Target is an ArchiMate object or connection.** A relationship and one of its own ends are never joined: such a target counts as the empty view (`setTargetEditPart`). Connection to connection is not offered (CNV-05's rule); check in the Java app what a click then does. Otherwise the menu lists every relationship type valid from source to target, then, after a separator that is there only when both parts have items, every type valid from target to source, worded with the reverse phrase ("Served by"). A reverse choice creates the relationship from the target to the source. The command is CNV-05's.
- **Target is the empty view, or an object that is not ArchiMate.** A menu to create an element and a relationship in one go. The new element's parent is the view; a group when the click was on a group; the parent of the object clicked when it was another object. Its position is the click point in the parent's coordinates.
  - Relationship first (the default): one item per relationship type for which the source is a valid start. Each has the submenus Strategy, Business, Application, Technology, Physical, Motivation, Implementation & Migration, Other (with the junction), in this order, listing the element types that are a valid target. Empty submenus and empty relationship items are left out.
  - Element first (⌘ held at the second click, or the Java app's setting, which ⌘ then turns round): the eight groups, then the element types, then for each the valid relationships.
  - Validity is tested between the real source concept and a new, unconnected concept of the target type, so the junction rules apply.
- **Viewpoint.** With the Java app's setting on (the default), relationship and element types the view's viewpoint does not allow are left out.
- **Command.** One step named "Create Element": add the diagram object and its element to the model's folder for that type, then connect a new relationship and add it to the model. Undo removes the relationship, then the element. After it the new object is selected and its name is edited in place when CNV-03's setting is on.
- Closing the menu without a choice does nothing.

New-element shortcut, behaviour that must match:

- ⇧A, in an ArchiMate view only, with the pointer over the view. It opens at the pointer.
- The list, in order: the element types of Other, Strategy, Business, Application, Technology, Physical, Motivation and Implementation & Migration, then the junction, then Note, Group, Legend. Element types the viewpoint does not allow are left out, under the setting that also filters the palette.
- A filter field above the list, placeholder "Filter". The list shows the types whose name contains the text; the matching part is bold; the first row is selected after every change. At most 15 rows show without scrolling.
- Keys: ↓ in the field goes to the first row and ↑ to the last; ↓ on the last row and ↑ on the first go back to the field; Return in the field creates when one row is left; Return or a double-click on a row creates that row. A click elsewhere closes the list and creates nothing.
- The object is created at the pointer position of the moment ⇧A was pressed, in the container under it (an element or a group), else in the view, at its default size, with CNV-03's command for an element and for a note, group or legend (CNV-13).

Format painter, behaviour that must match:

- The third entry of the palette's Tools group. It stays active until another tool is chosen.
- Empty: a click on a paintable object or connection copies it. Primed: a click on a paintable, unlocked target paints it. A double-click on the empty view, or on the palette entry, empties it.
- Paintable: every connection, and every object except a junction and an image object.
- The copy is kept for the whole app, so it can be painted in another model's window; a custom image's bytes travel with it into the other model's image store.
- Painting is one step named "Format Painter", made of one command per value that differs, and only for values the target offers (CNV-11):
  - font and font colour; line colour and line width; text alignment; text position; border type only between two notes or two groups;
  - object to object: fill colour, fill opacity, line opacity, line style, gradient, derive line colour; show icon and icon colour when the target's type has an icon; image source between two ArchiMate objects; the custom image and its position (a source without an image removes the target's);
  - connection to connection: the label position, and for a plain connection its line type.
- Fill colour compares what is shown: a source with its type's default colour paints that colour as an explicit value on a target whose shown colour differs.
- Not painted: size, figure, name, label expression.

Different on purpose:

- The menus and the list are standard Mac menus and a popover (D-2, D-12); the Java app's modal menu loop and borderless window are not copied.
- Copy Style and Paste Style are added as menu commands on the same painter, because a Mac has them by convention and they need no pointer. The Java app has only the tool.
- Assumed: the Java app's two settings (element first; do not filter by viewpoint) are not built here; the defaults apply until APP-04 or a later spec adds them.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the popover and the menus, and `ios-localization` for the strings.

- **Magic connector.** A palette entry (CNV-03). After the second click a standard menu opens at the pointer, with the ArchiMate icons drawn as vectors (DESIGN §6).
- **New-element list.** A popover at the pointer with a search field and a list of rows with icon and name. Esc closes it.
- **Format painter.** A palette entry whose label and help say whether it is empty or primed. The pointer is the system's own while empty and carries a small colour sample while primed. Edit > Copy Style (⌥⌘C) and Paste Style (⌥⌘V).
- **Pointer path:** as in section 4. **Keyboard path:**
  - Magic connector: Edit > Connect… on a selection. With one ArchiMate object selected it opens the menu of the empty-view case at that object, and the new element is placed to its right in the same parent. With two selected it opens the menu of the two-object case, from the first selected to the last. Assumed.
  - New element: ⇧A also works without a pointer over the view; the popover then opens at the middle of the visible part of the view and the object is created there. Edit > New Object… shows the shortcut. Assumed.
  - Format painter: Copy Style and Paste Style on the selection.
- VoiceOver reads each menu item and row by its type's name; after a creation it announces the new object's name and type.

## 6. Automation

None.

## 7. File compatibility

Writes what CNV-03, CNV-05 and CNV-11 write: new `child` and connection elements, new elements and relationships in their folders, and appearance attributes and features. Nothing of the tools' own state goes into the file. The Java app reads the result as its own.

## 8. Localization

New strings in the String Catalog: Magic Connector and its help, the eight group names, the 22 relationship phrases in both directions, "Create Element", "Filter", "Format Painter (empty)", "Format Painter (primed)" with their three help texts, Copy Style, Paste Style, "Connect…", "New Object…", and the announcement after a creation.

## 9. Tests

- **L1 Unit** (`ArchimateCanvasTests`):
  - `MagicConnector`: for chosen pairs of `Archisurance` concepts the forward and reverse lists against `com.archimatetool.model/model/relationships.xml` (MDL-04); a relationship and its own end count as the empty view; no list for connection to connection; the relationship-first and element-first trees for a business actor, with and without a viewpoint; empty groups left out; the compound command and its undo; the parent for a click on a group and on a note in a group.
  - `NewElementList`: the order; the viewpoint filter; the text filter; note, group and legend always present.
  - `FormatPainter`: carry over `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/tools/FormatPainterInfoTests.java` (4 tests) and `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/tools/FormatPainterToolTests.java` (2 tests); plus object to connection, note to note border type, the default-colour rule, a locked target, an image carried into another model.
- **L2 Parity:** none new; the values written are covered by the corpus models of CNV-11 and CNV-13.
- **L3 UI:** with `Archisurance`, "Service Realisation View": ⇧A, type a filter, Return, and the new object exists; Copy Style and Paste Style change a second object; Edit > Connect… on one selected element opens a menu. The accessibility audit runs with the popover open, in the light and in the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
