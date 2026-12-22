# CNV-04 Nesting and its relationships

Milestone: M4 · Depends on: CNV-03 · Introduces: Nesting rules; relationships created by nesting

## 1. Goal

An object can be put inside another: by dragging it there, or by creating it there from the palette. It then moves with its parent, and dragging it out again makes it a child of the view. When an ArchiMate element is put inside another, the app offers to create the relationship the nesting stands for, and it adds the connections for relationships that already exist, as the Java app does.

## 2. Click-through test

1. Copy `native/Reference/corpus/testmodel1.archimate` to the Desktop and open the copy at "0 Blank View".
2. Create a Business Actor, name it "Company" in the inspector and make it about 400 by 250. Create a second Business Actor beside it and name it "Sales".
3. Drag "Sales" over "Company": "Company" is highlighted. Drop it. A sheet asks which relationship to create and lists Composition, Aggregation and Specialization, each with a sentence that names both actors. Choose Composition and confirm.
4. "Sales" is inside "Company". The tree shows a new composition relationship from "Company" to "Sales". No line is drawn between them.
5. Move "Company": "Sales" moves with it.
6. Press ⌘Z once: "Sales" is outside again, at its old place, and the relationship is gone.
7. Press ⇧⌘Z. Drag "Sales" out onto the view: the composition is now drawn as a line. Drag it back in: no sheet, and the line is hidden again.
8. Choose Business Role in the palette and click inside "Company": the sheet offers Assignment only. Choose None: the role is inside "Company" and no relationship is made.
9. Select two new actors on the view and drag them into "Company" together: one sheet with a row per actor and a relationship pop-up in each row.
10. Open a copy of `native/Reference/corpus/Archisurance.archimate` at "Application Cooperation View" and drag an element from one group into the other: no sheet.
11. Save. Open the file in the Java app: the nesting, the relationships and the hidden lines are the same there.

## 3. Data model

- `RemoveObjectCommand` and `AddObjectCommand` in `ArchimateModel`: take an object out of its parent, and add it to another with new bounds. Undo name of the pair: "Move Elements".
- `CreateNestedConnectionsCommand` in `ArchimateModel` (Java: `CreateNestedArchimateConnectionsWithDialogCommand`): the new relationships the user chose, and the connections that were missing.
- `NestedRelationChoice`: source object, target object, relationship type, reverse or not (Java: `NestedConnectionInfo`).
- No new field in the model: nesting is the `child` of a `child` that MDL-08 already has.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/policies/DiagramLayoutPolicy.java` (`createAddCommand`, `AddObjectCommand`), `D/policies/BasicContainerEditPolicy.java` (`RemoveObjectCommand`): moving between parents.
- `D/policies/ArchimateContainerLayoutPolicy.java`, `D/commands/CreateDiagramArchimateObjectCommand.java`: when the relationships step runs.
- `D/commands/CreateNestedArchimateConnectionsWithDialogCommand.java`: that step.
- `D/dialog/NewNestedRelationDialog.java`, `D/dialog/NewNestedRelationsDialog.java`, `D/dialog/NestedConnectionInfo.java`: the two dialogs.
- `E/preferences/ConnectionPreferences.java`, `E/preferences/PreferenceInitializer.java`: which relationship types count.
- `E/model/DiagramModelUtils.java` (`isNestedConnectionTypeRelationship`, `hasDiagramModelArchimateConnection`).
- `D/editparts/ArchimateElementEditPart.java`, `D/editparts/diagram/GroupEditPart.java`, `D/editparts/LeafEditPart.java`, `D/editparts/diagram/NoteEditPart.java`: what can hold children.
- `D/policies/ContainerHighlightEditPolicy.java`: the highlight on the target.

Behaviour that must match:

- **What can hold children:** the view, the object of any ArchiMate element except a junction, and a group. A note, legend, image, view reference or junction cannot; a drop or click on one of them goes to what holds it.
- **The target** of a drag or a creation click is the innermost such object under the pointer that is not being dragged itself. GEF decides this from the pointer, not from the object's bounds (GEF is not in this repository; check in the Java app).
- **Moving to another parent** is two commands in one undo step. `RemoveObjectCommand` takes the object out of its parent and remembers its bounds and its place among the children. `AddObjectCommand` gives it bounds in the new parent's coordinates, so that it stays where it was dropped, and adds it as the last child. Inside an object or group an x or y below 0 becomes 0; on the view it stays as it is. The size does not change. The moved objects stay selected.
- **When the relationships step runs:** the new parent is the object of an ArchiMate element (not a group, not the view), and the objects are moved in, or one is created there from the palette. It is part of the same undo step as the move or the creation.
- **Asking for a new relationship.** For each child that is an ArchiMate element and not a junction, ask only if both hold:
  - No relationship of an offered type exists yet from the parent's element to the child's element, and no specialization from the child to the parent.
  - At least one offered type is valid from parent to child (MDL-04). Specialization is tested in that direction too.

  The offered types are, in this order: Composition, Aggregation, Access, Assignment, Realization, Specialization (`newRelationsTypes`). Types that the view's viewpoint does not allow are left out. The reverse direction (`newReverseRelationsTypes`) is empty by default.
- **One child** (`NewNestedRelationDialog`): a list of the valid types, each as "Type: sentence", the first one selected. The buttons are OK and None.
- **Several children** (`NewNestedRelationsDialog`): a table with the child's name and a choice per row: "(none)" and the valid types, preset to the first valid type. Holding the modifier while choosing gives every row the same choice where it is valid, and "(none)" where it is not.
- **What a choice creates:** a relationship of that type from the parent's element to the child's element, in the default folder for relationships, and a connection for it between the two objects. For Specialization the direction is turned round: the child specializes the parent.
- **Connections that were missing.** For each child, whatever the sheet's answer: take the relationships from the parent's element to the child's element that have a type nesting can stand for (`hiddenRelationsTypes`, all eleven by default). If none of them has a connection between these two objects, add a connection for each. The same for the direction child to parent. Also, when the parent's element has a relationship with a relationship whose connection starts or ends at one of the parent's children, add that connection to the parent if it is missing.
- **None** in the sheet leaves the move or creation as it is and creates no relationship.
- **What is drawn.** RND-15 hides a connection between a parent and its child when its type is one nesting stands for, and shows it again when the child is taken out. This spec changes nothing there.

Different on purpose:

- **Sheets instead of dialogs (D-2).** The Java commands open their dialog while they execute. Here the sheet is shown first and the command is built from the answer, so undo and redo never show a sheet (diagram-engine.md §8 point 5).
- **Highlight (D-12).** The target gets an outline in the accent colour; the Java app draws a blue rectangle of 2 pixels.
- **No settings.** The Java preferences for nested elements (ask on create, on drag from the tree, on move; the three lists of types) stay at their defaults. **Assumed.**
- The modifier that fills every row is Option; the Java app uses Control. **Assumed.**
- **A relationship that points at the parent from another relationship.** For this case the Java code still connects from the parent to the other relationship's line, and connecting sets the relationship's source and target, so the relationship is turned round in the model. **Assumed:** a slip. Here the new connection follows the relationship's own direction.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the sheets, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: drag objects over a container and drop; or click or drag inside a container with a creation tool. Esc during the drag cancels.
- Keyboard: select one container and press Return or Space on a palette entry: the object is created in the middle of that container, with this spec's relationships step. Existing objects go into and out of a container without the pointer with Edit > Move Into Container and Move Out of Container, which CNV-23 builds on this spec's commands. **Assumed.** The one table of canvas keys is in CNV-23.
- The sheet for one child: the title "Nested Elements Relationship", the Java message, a list with one row per type (its icon, name and sentence), and the buttons None (Esc) and Create (Return, default).
- The sheet for several children: a table with the columns Child Element and Relationship, a pop-up button in each row, and the same two buttons.
- Both sheets are standard SwiftUI sheets on the document window and work with the keyboard alone.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

A nested object is written as a `child` inside its parent's `child`, with bounds relative to the parent. A new relationship is an `element` in the Relations folder, and its connection a `sourceConnection` on the source object, both as the Java app writes them. The Java app opens the file with the same nesting and hides the same lines (P3).

## 8. Localization

New strings: Move Elements; Nested Elements Relationship; the two messages ("Select a relationship type if you wish to create a new relationship between '%@' and '%@'." and its plural); None; Create; (none); Child Element; Relationship; (reverse). The sentence per relationship type is the one CNV-19 adds for its tooltips; if CNV-19 is not built yet, it is added here.

## 9. Tests

- L1 Unit: the target under a point for nested containers; remove and add with undo and redo, including the old place among the children; the clamp to 0; when to ask, for existing relationships in both directions and for a specialization; the offered types and their order for three element pairs (actor in actor: Composition, Aggregation, Specialization; role in actor: Assignment; device in node: Composition, Aggregation, Assignment, Realization); the turned direction for Specialization; the missing connections, also for a relationship on a relationship. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/DiagramModelUtilsNestedRelationsTests.java`, and from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/DiagramModelUtilsTests.java` the cases `hasDiagramModelArchimateConnection`, `getAbsoluteBounds` and `getRelativeBounds`, unless MDL-03 carried them over already.
- L2 Parity: steps 2 to 4 and 8 scripted on "0 Blank View", saved and passed through the Java app's load and save: it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 3, 8 and 9 of the click-through; the accessibility audit on both sheets, light and dark.
- L4 Performance, on a view of `large`: dragging 20 objects over containers, with the target looked up on every move, stays under 16 ms per frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
