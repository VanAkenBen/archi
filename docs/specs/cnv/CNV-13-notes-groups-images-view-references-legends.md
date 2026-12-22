# CNV-13 Notes, groups, images, view references, legends

Milestone: M4 · Depends on: CNV-03, CNV-07, CNV-20, RND-14 · Introduces: creating and editing the non-ArchiMate objects

## 1. Goal

A view holds more than ArchiMate elements: notes with free text, groups that hold other objects, references to other views, a legend that lists what the view uses, and image objects. This spec lets a modeller create a note, a group and a legend from the palette, place a reference to another view, and edit what is particular to each: a note's text and border, a group's name, documentation and border, the legend's options, an image object's picture and border colour. Every change is a step on the document's undo (EDT-01) and is stored as the Java app stores it.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/testmodel1.archimate` and its view "0 Blank View". Open the same copy in the Java app.
2. In the palette's View group choose Note and click on the view. A note of 185 by 80 appears with its text being edited. Type two lines, click outside. The text shows left-aligned.
3. Choose Group and click. A group of 400 by 140 named "Group" appears with its name being edited. Rename it. Drag the note into the group: it nests (CNV-04).
4. In the inspector set the note's Border to Rectangle, then None; set the group's Border to Rectangle. Each shows on the canvas.
5. Open a copy of `native/Reference/corpus/Archisurance.archimate`, view "Layered View". Choose Legend in the palette and click. A legend named "Legend" appears and lists the element and relationship types the view uses.
6. In the inspector's Legend pane turn off Relationships, set Sort to Name, Rows per Column to 5 and Color Scheme to None. The legend follows each change. Delete an element from the view: its type leaves the legend when it was the last of that type.
7. Drag the view "Business Function View" from the tree onto "Layered View". A view reference of 120 by 55 appears with that view's name. Double-click it: the window shows "Business Function View". Go back, rename the reference in place: the view is renamed in the tree too.
8. Open "Archimate View": it holds twelve view references. Select one and choose File > Open View (⇧⌘O): the window shows that view.
9. Undo back through steps 5 to 7. Each step takes one thing back.
10. Save both models and open them in the Java app: notes, groups, the legend with its options and the reference are there and look the same apart from where text wraps.

## 3. Data model

No new model type: note, group, image object and view reference come from MDL-08, the legend's options from RND-14.

New in `ArchimateCanvas`:

- `AddViewReferenceCommand`: adds a reference to a view at a point in a container; undo removes it.
- The palette of CNV-03 gets three more entries, and the creation tool three more templates: note, group, legend.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/ArchimateDiagramEditorPalette.java` (`createExtrasGroup`) and `diagram/ArchimateDiagramModelFactory.java` (`getNewObject`): the palette entries and what a new object gets.
- `diagram/commands/CreateDiagramObjectCommand.java`, `diagram/commands/AddDiagramModelReferenceCommand.java`, `diagram/policies/ArchimateDNDEditPolicy.java` (a view dropped from the tree).
- `diagram/editparts/diagram/NoteEditPart.java`, `diagram/editparts/diagram/GroupEditPart.java`, `diagram/editparts/diagram/LegendEditPart.java`, `diagram/editparts/diagram/DiagramModelReferenceEditPart.java`, `diagram/editparts/diagram/DiagramImageEditPart.java`; `diagram/policies/PartDirectEditTitlePolicy.java`.
- `propertysections/TextContentSection.java`, `propertysections/GroupSection.java`, `propertysections/NoteBorderTypeSection.java`, `propertysections/GroupBorderTypeSection.java` (both `propertysections/BorderTypeSection.java`), `propertysections/LegendSection.java`, `propertysections/DiagramModelImageSection.java`, `propertysections/BorderColorSection.java`.
- `ui/factory/diagram/NoteUIProvider.java`, `ui/factory/diagram/GroupUIProvider.java`, `ui/factory/diagram/DiagramModelReferenceUIProvider.java`, `ui/factory/diagram/DiagramImageUIProvider.java`: sizes and what each offers.
- `com.archimatetool.model/src/com/archimatetool/model/impl/LegendOptions.java`, `com.archimatetool.model/src/com/archimatetool/model/impl/DiagramModelReference.java`.

Behaviour that must match:

- **Palette.** The group named "View" holds Note, Group and Legend, in that order, then the plain connection (not in this spec).
- **A new note:** 185 by 80, text alignment left (1), text position top, border Dog Ear (0), no text. **A new group:** 400 by 140, named "Group", alignment left, border Tabbed (0). **A new legend:** a note named "Legend", 210 by 320, with the feature `legend` set to `display=15,rows=15,offset=0,color=1,sort=1`. All three take the default colours and gradient as CNV-03 gives them to a new element. After creation the in-place editor opens (CNV-20's rule and setting): on the text for a note, on the name for a group, not at all for a legend.
- **Note.** The text is the `content` of the note. Editing in place changes `content` (undo name "Content"). The inspector has a multi-line Content field, applied when it loses focus, to every selected note. Border: 0 Dog Ear, 1 Rectangle, 2 None, attribute `borderType`. A note is not a container.
- **Group.** Name and documentation as for an element; the name is edited in place by a click on the name, a double-click elsewhere shows the inspector. Border: 0 Tabbed, 1 Rectangle. A group is a container (CNV-04).
- **Legend.** A note that has the feature `legend`. The options are one string, `display=<n>,rows=<n>,offset=<n>,color=<n>,sort=<n>`:
  - `display`: the sum of 1 (elements), 2 (relationships), 4 (specializations of elements), 8 (specializations of relationships);
  - `rows` 1 to 100, default 15; `offset` −200 to 200, default 0; `color` 0 none, 1 core, 2 user; `sort` 0 by name, 1 by category.
  - Every change writes the whole string in one command, also when every value is at its default: removing the feature would make it a note.
  - A legend has no text of its own, no label expression, no image, no text alignment or position and no border type. It is not edited in place.
  - It is drawn again when an ArchiMate object or connection is added to or removed from its view, and when a specialization of a concept on the view changes (RND-14 draws it).
- **View reference.** Made by dragging a view from the tree onto a view or into a container on it; never a reference to the view itself. Size 120 by 55, default colours and gradient, attribute `model` pointing at the view. Several references to one view are allowed. Several views dropped at once are laid out from the drop point in steps of 150 to the right, and after 400 a new row 100 lower, after any elements dropped with them. Its name is the referenced view's name: renaming it in place renames the view. A double-click opens the view.
- **Image object.** The Java app has no palette entry for it in an ArchiMate view; only a canvas view has one. One that a file holds is edited: Image with Set Image… and Remove Image (as CNV-12), documentation, properties, and in Appearance a border colour (attribute `borderColor`, `#rrggbb`, or None which removes it; None turned off sets `#000000`), fill opacity, line width, line opacity and line style.
- **Locked objects** (CNV-14) take none of these changes.
- **Undo.** Creating is one step and undo removes the object; each inspector change is one step for the whole selection.

Different on purpose:

- A legend's size and the place where a note's text wraps come from the system's text layout (D-12, D-14) and can differ from the Java app.
- A double-click on a view reference shows that view in the same window (D-7); the Java app opens another editor tab.
- Assumed: File > Open View, ⇧⌘O in the Java app, also acts on a view reference selected on the canvas, so that opening it needs no pointer. In the Java app the command acts on the tree only.
- Assumed: no palette entry for an image object in an ArchiMate view, as in the Java app. The owner is asked.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the new inspector rows, and `ios-localization` for the strings.

- **Palette** (CNV-03): Note, Group and Legend in the group "View", with system symbols.
- **Inspector, main pane:** for a note a multi-line Content field with the placeholder "Add some content text here"; for a group Name and Documentation; for an image object an Image button with the menu Set Image… and Remove Image, and Documentation.
- **Inspector, Appearance pane** (CNV-11): a Border pop-up for a note (Dog Ear, Rectangle, None) and for a group (Tabbed, Rectangle); for an image object Border Color as a colour well with a None checkbox.
- **Inspector, Legend pane** (the place of the Java app's Legend tab), a form: Concepts with the checkboxes Elements and Relationships; Specializations with the same two; Sort (Name, Category) and Color Scheme (None, Core, User) as pop-up menus; Rows per Column and Width Offset as number fields with steppers.
- **Pointer path:** choose in the palette and click on the view; drag a view from the tree; double-click a reference. **Keyboard path:** create a note, group or legend with the new-element list (CNV-22) or the palette's keyboard path (CNV-03); edit a selected note or group in place with the key CNV-20 gives in-place editing; File > Open View (⇧⌘O) opens the view of a selected reference; placing a view reference without a pointer is Add to View (CNV-07).
- VoiceOver reads a note by its text, a group by its name, a legend as "Legend" and a reference as "View reference" and the view's name; the canvas elements themselves come with CNV-18.

## 6. Automation

None.

## 7. File compatibility

Writes `child` elements of type `archimate:Note` (with `content`, `borderType` and for a legend the `feature` named `legend`), `archimate:Group` (`name`, `documentation`, `borderType`), `archimate:DiagramModelReference` (`model`) and attributes of `archimate:DiagramModelImage` (`imagePath`, `borderColor`), all through FMT-02. The Java app reads each as its own; a legend made here shows there with the same options.

## 8. Localization

New strings in the String Catalog: Note, Group, Legend, View Reference, the palette group "View", Content and its placeholder, Border and its five options, Border Color, None, the Legend pane's labels and options, and the undo names (Create Note, Create Group, Create Legend, Add View Reference, Content, Border Type, Border Color, Legend Elements, Legend Relationships, Legend Sort, Legend Color, Legend Rows, Legend Offset).

## 9. Tests

- **L1 Unit:**
  - What a new note, group and legend get: carry over `testGetNewObjectGroup`, `testGetNewObjectNote` and `testGetNewObjectLegend` from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/ArchimateDiagramModelFactoryTests.java`.
  - The legend string: `tests/com.archimatetool.model.tests/src/com/archimatetool/model/impl/LegendOptionsTests.java`, if RND-14 has not carried it over; plus: every option change gives the whole string, the limits of rows and offset, one command per change.
  - Note content and border, group border: set, undo, several selected, a legend refuses content and border.
  - View reference: the command and its undo; no reference to the view itself; the layout of three views dropped at once; renaming the reference renames the view and undo restores it.
  - Image object: border colour set, None, None turned off.
  - Sizes and what each object offers: `NoteUIProviderTests.java`, `GroupUIProviderTests.java`, `DiagramModelReferenceUIProviderTests.java` and `DiagramModelImageUIProviderTests.java`, all four in the folder `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/factory`, if RND-03 and RND-08 have not carried them over.
- **L2 Parity:** a model saved by this app with a note of each border, a group of each border, a legend with changed options, a view reference and an image object with a border colour is added to the corpus; `scripts/reference.sh` gives its reference output and the save test of FMT-02 must pass for it. This is also the first corpus model with a legend and with an image object in an ArchiMate view.
- **L3 UI:** with `testmodel1`, "0 Blank View": create a note and a group with the keyboard, type text, undo. With `Archisurance`, "Archimate View": ⇧⌘O on a selected reference shows its view. The accessibility audit runs on the window with the Legend pane in the light and in the dark appearance.
- **L4 Performance:** a legend on a view of `large` (100 objects) is drawn again after an add in under one frame (16 ms).

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
