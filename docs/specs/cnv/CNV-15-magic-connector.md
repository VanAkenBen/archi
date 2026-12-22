# CNV-15 Magic connector

Milestone: M4 · Depends on: CNV-05, CNV-20 · Introduces: the magic connector

## 1. Goal

The magic connector makes connecting fast. The modeller draws a line from an object and the tool offers only what ArchiMate allows: between two objects that are on the view, the relationships valid in either direction; from an object to an empty spot, a new element together with its relationship. One choice in a menu, one step on the document's undo (EDT-01), and the model changes exactly as in the Java app.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Service Realisation View". Open the same copy in the Java app.
2. Choose Magic Connector in the palette, click "Handle Claim", then click "Customer". A menu lists the relationships allowed from the first to the second, a separator, and those allowed the other way round, worded "Served by", "Realized by" and so on. The lists are the same as in the Java app. Choose a reverse one: the connection runs from "Customer" to "Handle Claim". The tool is the selection tool again.
3. Do it again between "Handle Claim" and "Claims Payment Service" and choose "Realizes". Those two already have that relationship, so CNV-05's question follows: show the existing one or make a new one.
4. Choose Magic Connector, click an element, then click the empty canvas. A menu lists the relationship types that may start at that element; each has submenus Strategy, Business, Application, Technology, Physical, Motivation, Implementation & Migration and Other with the element types allowed as its target. Choose one: a new element appears where you clicked, connected, with its name being edited. One Undo removes both.
5. Repeat step 4 holding ⌘ at the second click: the menu starts with the element types and ends with the relationships.
6. Repeat step 4 and click inside a group: the new element is a child of the group. Click on a note that lies in the group: the same.
7. Set the view's viewpoint to Organization (CNV-14) and repeat step 4: only types of that viewpoint are offered.
8. Open the menu and press Esc: nothing is created and nothing is on the undo.
9. Select one element with the keyboard and choose Edit > Connect…: the menu of step 4 opens at the element. Select two elements and choose it again: the menu of step 2.
10. Save, and open the file in the Java app: the new elements and relationships are in the model's folders and on the view.

## 3. Data model

No new model field. New in `ArchimateCanvas`:

- `MagicConnector`: for a source and an optional target it gives the menu to show as plain data (relationship types, element types by group, direction), and the command for a choice.
- `CreateElementAndConnectionCommand`: adds a new element with its diagram object and a new relationship with its connection; undo removes both.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/` unless a bundle is named:

- `diagram/tools/MagicConnectionCreationTool.java`: the tool, both menus and the two commands for a new element with its connection.
- `diagram/tools/MagicConnectionModelFactory.java`: what the menu choice sets (relationship type, element type, reversed).
- `diagram/policies/ArchimateDiagramConnectionPolicy.java` (`getConnectionCreateCommand`, `getConnectionCompleteCommand`, and the cases for a null relationship type in `isValidConnectionSource` and `isValidConnection`).
- `diagram/commands/CreateDiagramArchimateConnectionWithDialogCommand.java` (`swapSourceAndTargetConcepts`): CNV-05's command, used for two existing objects.
- `diagram/ArchimateDiagramEditorPalette.java` (`createArchimateRelationsGroup`), `diagram/ArchimateDiagramModelFactory.java` (what the new element and connection get).
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java` (`isValidRelationshipStart`, `isValidRelationship`, `getValidRelationships`, `hasDirectRelationship`), `com.archimatetool.model/src/com/archimatetool/model/viewpoints/ViewpointManager.java` (`isAllowedConceptForDiagramModel`), `ui/ArchiLabelProvider.java` (`getRelationshipPhrase`).

Behaviour that must match:

- **The tool** is the first entry of the palette's Relations group. It goes back to the selection tool after one use.
- **Source.** An ArchiMate object or an ArchiMate connection. A note, a group, a view reference or a legend cannot start it.
- **Target is an ArchiMate object or connection.**
  - A relationship and one of its own ends are never joined: such a target counts as the empty view (`setTargetEditPart`, `hasDirectRelationship`).
  - Connection to connection: the policy gives no command, so nothing is created. Here no menu opens.
  - Otherwise the menu lists every relationship type valid from the source's concept to the target's, in this order: composition, aggregation, assignment, realization, serving, access, influence, triggering, flow, specialization, association (`getRelationsClasses`). Then, after a separator that is there only when both parts have items, every type valid from target to source in the same order, worded with the reverse phrase.
  - The phrases, forward and reverse: Specializes, Specialized by; Composed of, Composed in; Aggregates, Aggregated in; Triggers, Triggered by; Flows to, Flows from; Accesses, Accessed by; Associated to, Associated from; Assigned to, Has Assigned; Realizes, Realized by; Serves, Served by; Influences, Influenced by.
  - A forward choice runs CNV-05's command from source to target. A reverse choice runs it with the two ends swapped. Either way CNV-05's question about an existing relationship of that type between the two concepts applies.
- **Target is the empty view, or an object that is not ArchiMate.** A menu to create an element and a relationship in one go.
  - Relationship first (the default): one item per relationship type for which the source is a valid start, in the order above. Each has the submenus Strategy, Business, Application, Technology, Physical, Motivation, Implementation & Migration, Other (the Other types and the junction), in this order, listing the element types that are a valid target. Empty submenus and relationship items without any submenu are left out.
  - Element first (⌘ held at the second click; the Java app also has a setting for it, which ⌘ then turns round): the same eight groups, then the element types, then for each the valid relationships. Element types without a valid relationship and empty groups are left out.
  - Validity is tested between the real source concept and a new, unconnected concept of the target type, so the junction rules of MDL-04 apply to a source that is a junction.
  - Parent of the new element: the view; a group when the click was on a group; the parent of the object clicked when it was any other object. Position: the click point in the parent's coordinates. Size, figure, colours and name: as CNV-03 makes a new element.
- **Viewpoint.** With the Java app's setting on (the default), relationship types and element types the view's viewpoint does not allow are left out of both menus.
- **Command for a new element.** One step named "Create Element": add the diagram object to the parent and its element to the model's folder for that type; then connect a new relationship from the source to the new object and add it to its folder. Undo disconnects and removes the relationship, then removes the object and the element. After it the new object is selected and its name is edited in place (CNV-20) when the setting for editing a new object's name is on.
- **No choice.** Closing the menu without choosing creates nothing and puts nothing on the undo.

Different on purpose:

- The menu is a standard Mac menu opened at the pointer (D-2, D-12). The Java app runs a modal loop around an SWT menu and sets its choice while the pointer hovers; neither is copied.
- Edit > Connect… is added, so that the same menus can be reached without a pointer. The Java app has only the tool.
- Assumed: the Java app's two settings (element first; do not filter by viewpoint) are not built here. The defaults apply until APP-04 or a later spec adds them.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the menus, and `ios-localization` for the strings.

- **Palette** (CNV-03): Magic Connector as the first entry of Relations, with the help text "Create Connections automatically".
- **While drawing:** the line follows the pointer from the source as with CNV-05's tool; a target that would count as the empty view is not highlighted.
- **The menu:** a standard menu at the pointer, with submenus; each item has the ArchiMate icon of its type, drawn as a vector (DESIGN §6).
- **Pointer path:** choose the tool, click the source, click the target or the empty view, choose in the menu.
- **Keyboard path:** Edit > Connect… on a selection made with the keyboard (Tab, ⌥Tab and Space; the table of keys is in CNV-23). Return or Space on Magic Connector in the palette is the same command. Assumed:
  - with one ArchiMate object or connection selected it opens the menu of the empty-view case at that object, and the new element is placed 20 to the right of the source, in the source's parent;
  - with two selected it opens the menu of the two-object case, from the first selected to the last;
  - with anything else it is disabled.
- VoiceOver reads each item by its phrase or its type's name. After a choice the new connection, or the new element, is the selection; what is announced then is CNV-18's.
- No shortcut for the tool or for Connect…: the Java app has none.

## 6. Automation

None.

## 7. File compatibility

Writes what CNV-03 and CNV-05 write: a new element and a new relationship in their folders, a `child` for the element's diagram object and a connection element, with new ids. The tool's own state is not stored. The Java app reads the result as its own.

## 8. Localization

New strings in the String Catalog: Magic Connector and its help text, the eight group names, the 22 phrases, "Create Element" as undo name, and "Connect…". The phrases are the Java app's own words.

## 9. Tests

- **L1 Unit** (`ArchimateCanvasTests`, `MagicConnectorTests`):
  - Two objects: for six pairs of `Archisurance` concepts the forward and reverse lists against `com.archimatetool.model/model/relationships.xml` (MDL-04); the separator only when both have items; a reverse choice gives a relationship from target to source.
  - A relationship and its own end count as the empty view; no menu for connection to connection; a note cannot be the source.
  - Empty view: the relationship-first and the element-first tree for a business actor and for a junction that already has a relationship; empty groups left out; the same with the Organization viewpoint.
  - The parent for a click on the view, on a group, and on a note in a group; the position in the parent's coordinates.
  - The command: element and relationship land in the right folders; undo and redo; nothing on the undo when the menu is closed.
  - No Java test covers the tool (`tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/tools/` tests the format painter only).
- **L2 Parity:** none new; what is written is covered by the corpus models of CNV-03 and CNV-05.
- **L3 UI:** with `Archisurance`, "Service Realisation View": Edit > Connect… on one selected element opens a menu, a choice makes one more object and one more connection, and one Undo removes both. The accessibility audit runs on the window in the light and in the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
