# CNV-22 New-element shortcut and format painter

Milestone: M4 · Depends on: CNV-12, CNV-13, CNV-20 · Introduces: the new-element list; the format painter with Copy Style and Paste Style

## 1. Goal

Two small tools for working fast. The new-element shortcut opens a list of types at the pointer, narrows it as the modeller types, and creates the chosen object there, without a trip to the palette. The format painter copies how one object or connection looks and applies it to others with a click each. Both end in commands on the document's undo (EDT-01) that set the same values the Java app sets.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Service Realisation View". Open the same copy in the Java app.
2. Move the pointer over the empty canvas and press ⇧A. A list of types opens at the pointer with a filter field: the element types, then Junction, Note, Group, Legend. Type "serv": the list shrinks to the three service types and "serv" is bold in each. Press ↓ and Return: that element is created at the pointer, with its name being edited.
3. Press ⇧A, type "note" and press Return: one row was left, so a note is created at once.
4. Open "Layered View" and press ⇧A with the pointer over a group: the new element is a child of the group.
5. Set the view's viewpoint to Organization (CNV-14) and press ⇧A: only that viewpoint's element types are listed, with Junction, Note, Group and Legend.
6. Press ⇧A and click elsewhere, then press ⇧A and Esc: the list closes and nothing is created.
7. Back on "Service Realisation View", give one element a fill colour, a gradient and a bold font (CNV-11). Choose Format Painter in the palette and click that element. The palette entry now reads "Format Painter (primed)" and the pointer carries the fill colour.
8. Click three other elements: each takes the fill, gradient, line and text settings. One Undo takes back one painted element. Click a connection: it takes font, font colour, line colour and line width only.
9. Double-click the empty canvas: the entry reads "Format Painter (empty)" again.
10. Select the source element, choose Edit > Copy Style (⌥⌘C), select two elements with the keyboard and choose Edit > Paste Style (⌥⌘V): the same result as step 8.
11. Open a second model in its own window and paste the style there: it works across windows.
12. Save, and compare the painted objects with the Java app: the same attributes are set there.

## 3. Data model

No new model field. New in `ArchimateCanvas`:

- `NewElementList`: the ordered list of types the shortcut offers for a view, and its filter.
- `FormatPainter`: holds a copy of the source object or connection and the bytes of its custom image, once for the whole app; gives the command that paints a target.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/actions/NewElementHandler.java`: the whole shortcut. `com.archimatetool.editor/plugin.xml`: its key, ⇧A in the diagram context.
- `diagram/commands/CreateDiagramArchimateObjectCommand.java` and `diagram/commands/CreateDiagramObjectCommand.java`: the commands it ends in (CNV-03, CNV-13).
- `diagram/tools/FormatPainterTool.java` (`createCommand`, `isPaintableObject`), `diagram/tools/FormatPainterInfo.java` (the copy and the pointer's colour), `diagram/tools/FormatPainterToolEntry.java` (the two states of the palette entry), `diagram/AbstractPaletteRoot.java` (its place), `diagram/AbstractDiagramEditor.java` (`configurePaletteViewer`: a double-click on the entry empties it).

New-element shortcut, behaviour that must match:

- ⇧A, in an ArchiMate view only, with the pointer over the view. The list opens at the pointer; near a screen edge it is moved to stay on screen.
- The list, in order: the element types of Other, Strategy, Business, Application, Technology, Physical, Motivation and Implementation & Migration, each group in the order of MDL-01, then the junction, then Note, Group, Legend. With the setting that filters the palette by viewpoint on (the default), element types the view's viewpoint does not allow are left out. The junction stays, because every viewpoint allows it (MDL-04), and Note, Group and Legend are always listed. Each row has the type's icon and name.
- A filter field above the list, placeholder "Filter". The list shows the types whose name contains the text, whatever the case; the matching part is bold; the first row is selected after every change. At most 15 rows show without scrolling. The matching is Eclipse's `SearchPattern`, which is not in this repo; check plain text against the Java app.
- Keys: ↓ in the field goes to the first row and ↑ to the last; ↓ on the last row and ↑ on the first go back to the field; Return in the field creates when exactly one row is left; Return or a double-click on a row creates that row.
- A click elsewhere closes the list and creates nothing. Only one list is open at a time.
- The object is created at the pointer position of the moment ⇧A was pressed. Its parent is the object under that point when that is a container (CNV-04), else the view. It gets its default size, and the command is CNV-03's for an element and CNV-13's for a note, a group or a legend, with the relationships CNV-04 offers on nesting. After it the name, or a note's text, is edited in place (CNV-20) when that setting is on.

Format painter, behaviour that must match:

- The third entry of the palette's Tools group, after the selection tool and the marquee. It stays active until another tool is chosen.
- **Empty:** a click on a paintable object or connection copies it. The copy is a snapshot: later changes to the source do not reach it.
- **Primed:** a click on a paintable target that is not locked (CNV-14) paints it. A double-click on the empty view, or on the palette entry, empties the painter.
- **Paintable:** every connection, and every object except a junction and an image object.
- **Palette entry.** Empty: "Format Painter (empty)", help "Click on an element or connection to copy its formatting". Primed: "Format Painter (primed)", help "Click on an element to paste the format." or "Click on a connection to paste the format." after the kind of the copy, and a second line "Double-click this tool or the canvas to clear".
- **Pointer.** While primed it carries the copy's colour: the fill colour of an object, the line colour of a connection, or the type's default when none is set.
- **One for the app.** The copy is kept once for the whole app, so it can be painted in another model. A custom image's bytes are kept with it and go into the other model's image store when painted there.
- **Painting** is one step named "Format Painter", made of one command per value that differs, and only for values the target's type offers (CNV-11's list):
  - any two: font, font colour, line colour, line width, text alignment;
  - object to object: text position; border type only when both are notes or both are groups; fill colour, fill opacity, line opacity, line style, gradient, derive line colour; show icon and icon colour when the target's type has an icon; image source between two ArchiMate objects; the custom image and its position, where a source without an image removes the target's;
  - connection to connection: the label position (source, middle, target), and for a plain connection as target its line style and arrowheads.
- **Fill colour** compares what is shown: a source that shows its type's default colour paints that colour as an explicit value on a target whose shown colour differs. **Line style** paints the source's shown style in the same way.
- **Not painted:** size, position, figure, name, text, label expression, the label's offset and visibility, properties.
- When nothing differs there is no command and nothing goes on the undo.

Different on purpose:

- The list is a popover with a standard search field and list (D-2, D-12); the Java app's borderless window is not copied. Esc closes it.
- The filter matches plain text only. Eclipse's pattern also takes `*`, `?` and capital-letter abbreviations; those are left out.
- Copy Style and Paste Style are added as menu commands on the same painter, because a Mac has them by convention and they need no pointer. The Java app has only the tool.
- One window holds one model (D-7); the painter is still one for the app, as in the Java app.
- Assumed: the pointer while primed is the system's arrow with a small colour sample next to it, not a copy of the Java app's cursor picture.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the popover, and `ios-localization` for the strings.

- **New-element list.** A popover at the pointer: a search field with the placeholder "Filter" and a list of rows with icon and name, the icons drawn as vectors (DESIGN §6). The field has the focus when it opens.
- **Format painter.** A palette entry (CNV-03) whose label and help say whether it is empty or primed. Edit > Copy Style (⌥⌘C) and Edit > Paste Style (⌥⌘V); Paste Style is disabled while the painter is empty or the selection holds nothing paintable.
- **Pointer path:** ⇧A with the pointer over the view; the painter from the palette, then clicks.
- **Keyboard path:**
  - ⇧A also works when the pointer is not over the view: the popover then opens at the middle of the visible part of the view and the object is created there, in the view itself. Edit > New Object… lists the shortcut. Assumed.
  - Copy Style on one selected object or connection primes the painter; Paste Style paints every paintable, unlocked object and connection in the selection, as one undo step. Return or Space on Format Painter in the palette is Copy Style while the painter is empty and Paste Style while it is primed (the table of keys is in CNV-23).
- VoiceOver reads each row by its type's name and says how many rows the filter leaves. When the popover closes the focus goes back to the canvas.
- ⇧A is not active while a name is edited in place or a text field has the focus.

## 6. Automation

None.

## 7. File compatibility

Writes what CNV-03, CNV-11, CNV-12 and CNV-13 write: new `child` elements with their elements in the model's folders, and appearance attributes and features. Nothing of the tools' own state goes into the file. The Java app reads the result as its own.

## 8. Localization

New strings in the String Catalog: "Filter", "New Object…", the number of rows as VoiceOver says it, "Format Painter (empty)", "Format Painter (primed)" with their three help texts, "Format Painter" as undo name, Copy Style and Paste Style. Type names come from MDL-01 and MDL-08.

## 9. Tests

- **L1 Unit** (`ArchimateCanvasTests`):
  - `NewElementList`: the order; the viewpoint filter with None and with Organization; the text filter, with upper and lower case; Note, Group and Legend present; the parent for a point over a group, over an element, over a note and over the empty view.
  - `FormatPainter`: carry over `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/tools/FormatPainterInfoTests.java` (4 tests) and `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/tools/FormatPainterToolTests.java` (2 tests). Plus: object to connection; connection to plain connection; note to note and note to group border type; the default-colour rule; a junction and an image object are not paintable; a locked target; the copy is a snapshot; nothing to paint gives no command; an image carried into another model's store.
- **L2 Parity:** none new; the values written are covered by the corpus models of CNV-11, CNV-12 and CNV-13.
- **L3 UI:** with `Archisurance`, "Service Realisation View": ⇧A, type a filter, Return, and the new object exists; Esc creates nothing; Copy Style and Paste Style change a second object and one Undo restores it. The accessibility audit runs with the popover open, in the light and in the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
