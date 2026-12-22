# CNV-03 Palette, create, edit a name in place

Milestone: M4 · Depends on: CNV-02 · Introduces: Palette; creation tool; in-place text editor

## 1. Goal

A palette beside the view lists the ArchiMate element types. Choosing one and clicking on the view creates the element in the model and its object on the view, and its name can be typed at once, on the view itself. The same in-place editor renames any object or connection that shows a name. Relationship tools (CNV-05), notes, groups and legends (CNV-13) and the fast tools (CNV-15) add their entries to this palette later.

## 2. Click-through test

1. Copy `native/Reference/corpus/testmodel1.archimate` to the Desktop and open the copy at "0 Blank View".
2. The palette is at the trailing side of the view, with the sections Tools, Relations, Other, Strategy, Business, Application, Technology, Physical, Motivation, Implementation and Migration. Select is the active tool.
3. Choose Business Actor and click on the view. An actor of 120 by 55 appears with its top left corner at the click, selected, with its name "Business Actor" open for editing. Type "Customer" and press Return.
4. The tree has a new "Customer" in the Business folder. The palette is back on Select.
5. Press ⌘Z: the name is "Business Actor" again. Press ⌘Z again: the object and the element are gone. Press ⇧⌘Z twice: both are back.
6. Double-click Business Role in the palette and click three times on the view: three roles. Press Esc: the tool is Select again.
7. Choose Application Component and drag a rectangle on the view: the new object has that size.
8. Drag Junction from the palette onto the view: a junction of 15 by 15.
9. Double-click the name of "Customer", change it and click elsewhere: the name is changed on the view and in the tree.
10. Open `native/Reference/corpus/Archisurance.archimate` at "Organisation Structure View", whose viewpoint is Organization: the palette shows only the types that viewpoint allows. At "Archimate View", which has no viewpoint, it shows them all.
11. With the keyboard only: move focus to the palette, go to Business Process with the arrow keys and press Return. A process appears in the middle of the visible part of the view, with its name open for editing.
12. Save and open the file in the Java app: the new objects are there, with the same names, places and sizes.

## 3. Data model

- `PaletteEntry` and `Palette` in `ArchimateCanvas`: the sections and entries for one view, from the list in §4, the view's viewpoint and the model's specializations.
- `DiagramModelFactory` in `ArchimateModel`: makes a new element with its diagram object for a type or a specialization (Java: `ArchimateDiagramModelFactory`).
- `CreateDiagramObjectCommand` and `CreateDiagramArchimateObjectCommand` in `ArchimateModel`. Undo name: "Create Element".
- `CanvasTool` gets `create(entry, sticky)`.
- `InPlaceTextEditor` in `ArchimateCanvas`: a system text field laid over the canvas, single line or several lines.
- Renaming uses the command that sets a name, on the document's undo (EDT-01). Undo name: "Rename".

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/ArchimateDiagramEditorPalette.java`, `D/AbstractPaletteRoot.java`: the palette's content.
- `D/AbstractDiagramEditor.java` (`configurePaletteViewer`): Shift-click, double-click, dragging from the palette.
- `D/PaletteKeyHandler.java`: a key per tool.
- `D/ArchimateDiagramModelFactory.java`: the new object.
- `D/commands/CreateDiagramObjectCommand.java`, `D/commands/CreateDiagramArchimateObjectCommand.java`, `D/policies/ArchimateDiagramLayoutPolicy.java`: creating.
- `D/directedit/MultiLineTextDirectEditManager.java`, `D/directedit/AbstractDirectEditManager.java`: the in-place editor.
- `D/policies/PartDirectEditTitlePolicy.java`, `D/editparts/ArchimateElementEditPart.java`, `D/editparts/DiagramConnectionEditPart.java`, `D/editparts/LeafEditPart.java`: what can be renamed in place, and how it starts.
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java`: the types per section, in order.
- `E/ui/UIUtils.java`: the characters a name may not hold.

The palette, top to bottom:

| Section | Entries | Spec |
|---|---|---|
| Tools | Select; Format Painter | this spec; CNV-15 |
| Relations | Magic Connector; the 11 relationships; Junction | CNV-15; CNV-05; this spec |
| View | Note, Group, Legend; Connection | CNV-13; CNV-05 |
| Specializations | one entry per specialization of the model: elements first, then relationships, each by name | elements here; relationships CNV-05 |
| Other | Location, Grouping | this spec |
| Strategy | Resource, Capability, Value Stream, Course of Action | this spec |
| Business | Actor, Role, Collaboration, Interface, Process, Function, Interaction, Event, Service, Object, Contract, Representation, Product | this spec |
| Application | Component, Collaboration, Interface, Function, Interaction, Process, Event, Service, Data Object | this spec |
| Technology | Node, Device, System Software, Collaboration, Interface, Path, Communication Network, Function, Process, Interaction, Event, Service, Artifact | this spec |
| Physical | Equipment, Facility, Distribution Network, Material | this spec |
| Motivation | Stakeholder, Driver, Assessment, Goal, Outcome, Principle, Requirement, Constraint, Meaning, Value | this spec |
| Implementation and Migration | Work Package, Deliverable, Implementation Event, Plateau, Gap | this spec |

The table shortens some names; an entry shows the type's full name, such as Business Actor or Technology Service.

Behaviour that must match:

- **Viewpoint.** An element or relationship type the view's viewpoint does not allow has no entry; a section left empty is not shown. Junction is always shown. The palette follows a change of viewpoint and of the model's specializations at once.
- **One use.** After one object the tool goes back to Select. Shift-click or double-click on an entry keeps it active until another tool is chosen.
- **Dragging** an entry onto the view creates the object where it is dropped.
- **The new object** (`ArchimateDiagramModelFactory`): a new element of the type, named with the type's default name ("Business Actor"); for a specialization, named after it and carrying it. Its diagram object has the default figure variant of the type (0), bounds 0, 0 and the type's default size, the type's default text alignment and position (RND-03), and no colours, font or gradient of its own.
- **Place and size** (`CreateDiagramObjectCommand`): the top left corner goes to the point clicked, snapped as in CNV-02. If the user dragged a rectangle, the object takes that width and height; otherwise it keeps the default size. A junction is always 15 by 15.
- **The command** (`CreateDiagramArchimateObjectCommand`): adds the object as the last child of the view and adds the element to the default folder of its type. Undo removes the object and takes the element out of its folder. Redo puts both back.
- **Afterwards** the new object is selected and its name opens for editing ("Edit name after creating new object from Palette", on by default). Renaming is a second step on the undo.
- **Starting an edit:** the Rename command, or a double-click on the name. A double-click elsewhere on the object shows the inspector (CNV-01).
- **What is edited:** the name of an element's object, a group, a view reference or a connection, never the text a label expression makes of it. Setting the name of an ArchiMate object or connection sets the name of its element or relationship, so every view and the tree follow. A junction has no name on the view and cannot be edited in place.
- **Single line** (names): line breaks typed or pasted are removed; Return and Tab commit. **Several lines** (a note's text, CNV-13): Return adds a line. Esc cancels; a click outside commits. Characters that XML 1.0 does not allow are removed as they are typed or pasted (`applyInvalidCharacterFilter`).
- **Where the editor sits** (`MultiLineCellEditorLocator`): for an object, 5 to the right of its left edge, at the height where the name is drawn, as wide as the object and as high as the text needs, at most the object's height. For a connection, on its label, between 100 and 600 wide. It uses the label's font and the object's text alignment.
- **No change, no command.** Committing an unchanged name puts nothing on the undo (GEF's direct-edit manager, not in this repository; check in the Java app).

Different on purpose:

- **The palette's look (D-2, D-12).** A standard list with section headers, each row the type's icon and name. The Java app shows a grid of icons. The icons are drawn as vectors by the RND figure code (DESIGN §6). **Assumed:** a column at the trailing side of the view, shown and hidden with View ▸ Show Palette; the Java app has it in the same place.
- **In this spec a new object is always a child of the view.** CNV-04 makes it a child of the object under the pointer.
- **The editor scales with the zoom** (FND-04); the Java editor keeps its font size at every zoom.
- **Renaming by a second click** on a selected name is left out; Return starts it, as in Finder.
- **No key per tool.** The Java app lets the user bind one in Eclipse's key editor, which DESIGN §3 leaves out, and binds none itself.
- **No settings** for "Edit name after creating", "Show Specializations in Palette", "Palette is open when opening Views" and "Hide disallowed concepts from the Palette": all behave as the Java defaults. **Assumed.**
- The six marquee tools are not in the palette (CNV-01).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the palette and the keyboard path, and `ios-localization` for the type names (CLAUDE.md).

- The palette is a SwiftUI `List` with a `Section` per row of the table, about 180 points wide; the selected row is the active tool. Sections can be collapsed.
- Pointer: click an entry, then click or drag on the view; or drag the entry onto the view. The pointer over the view is a crosshair while a creation tool is active. Esc returns to Select.
- Keyboard: the palette takes focus with full keyboard access; arrow keys move through the entries. Return or Space on an entry uses the tool once without the pointer: it acts as a click in the middle of the visible part of the view. **Assumed.** On the canvas, Return is the active tool's click on the selected item; with Select that is Rename, which is also in the Edit menu.
- The in-place editor is a system text field, so it has the system's spelling, input methods, and its own undo while it is open. Cut, copy and paste go to the field while it is open.
- View ▸ Show Palette and Hide Palette.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Writes one `element` in a model folder and one `child` with `bounds` on the view, each with a new id. With the defaults nothing else is written for the object, which is what the Java app writes. The Java app opens the file and shows the new objects as drawn here (P3); their labels may wrap elsewhere (D-12).

## 8. Localization

New strings: the palette's section names, Select, Show Palette, Hide Palette, Rename, Create Element. The names of the element types come from the table RND-03 introduced.

## 9. Tests

- L1 Unit: the palette's sections and order for no viewpoint and for two viewpoints; specializations sorted and filtered; the new object's fields for every element type; place and size for a click, a dragged rectangle and a junction; the command with undo and redo, including the element's folder; line breaks and invalid characters removed from a name; the editor's frame for an object and for a connection label at 100% and 200%. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/ArchimateDiagramModelFactoryTests.java` (the element cases).
- L2 Parity: create one object of each of three types on "0 Blank View", save, and pass the file through the Java app's load and save: it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 3 to 6, 9 and 11 of the click-through; the accessibility audit on the window with the palette shown and with the editor open, light and dark.
- L4 Performance: creating an object on a view of `large` and each keystroke in the editor redraw within 16 ms.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
