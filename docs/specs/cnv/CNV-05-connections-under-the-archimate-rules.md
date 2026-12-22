# CNV-05 Connections under the ArchiMate rules

Milestone: M4 · Depends on: CNV-03 · Introduces: Connection tool; reconnect; connection to connection

## 1. Goal

The palette gets the eleven relationship tools and the plain connection. With one of them the user clicks a source and a target; the app allows only what ArchiMate allows, creates the relationship in the model and draws its connection. An end of a connection can be dragged to another object, and a relationship can start or end on another relationship's line. What changes in the model, on this view and on other views is exactly what the Java app does.

## 2. Click-through test

1. Copy `native/Reference/corpus/testmodel1.archimate` to the Desktop, open the copy at "0 Blank View" and create a Business Actor "Clerk" and two Business Roles "Seller" and "Buyer".
2. Choose Assignment in the palette. Move over "Clerk": it is highlighted. Click it, move to "Seller" (highlighted) and click. An assignment is drawn from "Clerk" to "Seller" and is selected; the tree shows it in Relations. The palette is back on Select.
3. Choose Composition and click "Clerk", then move over "Seller": no highlight and the pointer shows that it is not allowed. Click: nothing is created. Press Esc.
4. Choose Assignment and connect "Clerk" to "Seller" again. A sheet says that a relationship of this type already exists between them. Choose Select: a second line is drawn for the same relationship; the tree still shows one. Repeat and choose New: the tree shows two.
5. Select the connection that New made and drag the handle at its target from "Seller" to "Buyer". The line now ends at "Buyer", and in the tree that relationship goes from "Clerk" to "Buyer". Press ⌘Z: it is back.
6. Choose Association, click "Clerk" and click "Clerk" again: a loop with three bends appears at its right and bottom.
7. Choose Association, click "Buyer", then click on the middle of an assignment line: an association from "Buyer" to that relationship is drawn, ending at the middle of the line.
8. With the keyboard only: go to Association in the palette and press Return. On the canvas press Tab until "Seller" is selected and press Return, then Tab to "Buyer" and press Return: an association from "Seller" to "Buyer".
9. Copy `native/Reference/corpus/Archisurance.archimate` to the Desktop and open the copy at "Business Process View". Drag the target end of the triggering from "Formalise Request" to "Create Contract" onto another process. An alert says that the connection is used in other views. Choose Reconnect. On "Business Cooperation View" the same relationship now ends at the new process if that process is on the view, and is gone if it is not.
10. Save both files and open them in the Java app: connections, relationships and loops are the same there.

## 3. Data model

- `ConnectionRules` in `ArchimateModel`: `isValidConnectionSource(source, type)` and `isValidConnection(source, target, type)`, on diagram objects and connections.
- `CreateDiagramConnectionCommand` (plain) and `CreateArchimateConnectionCommand` (new relationship, or an existing one) in `ArchimateModel`. Undo name: "Create Connection".
- `ReconnectDiagramConnectionCommand` in `ArchimateModel`. Undo names: "Change Source Connection", "Change Target Connection".
- `CanvasTool` gets `connect(entry, sticky)`.
- No new field in the model.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `M/` for `com.archimatetool.model/src/com/archimatetool/model/`.

- `D/policies/ArchimateDiagramConnectionPolicy.java`: the rules, and what a reconnect does on every view.
- `D/policies/BasicConnectionPolicy.java`: the rule for an image.
- `D/commands/CreateDiagramConnectionCommand.java`, `D/commands/CreateDiagramArchimateConnectionWithDialogCommand.java`, `D/commands/ReconnectDiagramConnectionCommand.java`.
- `D/commands/DiagramCommandFactory.java`: removing a connection from another view; the command is the one TRE-01's delete already needs.
- `D/editparts/ArchimateRelationshipEditPart.java`, `D/editparts/LineConnectionAnchor.java`: a relationship as the end of another.
- `D/ArchimateDiagramEditorPalette.java`, `D/tools/ExtConnectionCreationToolEntry.java`, `D/ArchimateDiagramModelFactory.java`: the tools and the new connection.
- `M/util/ArchimateModelUtils.java` (`isValidRelationshipStart`, `isValidRelationship`), `M/impl/DiagramModelArchimateConnection.java` (`connect`, `reconnect`).

Behaviour that must match:

- **Palette.** Relations gets, in this order: Composition, Aggregation, Assignment, Realization, Serving, Access, Influence, Triggering, Flow, Specialization, Association; a type the viewpoint does not allow has no entry. View gets Connection. Specializations gets the model's relationship specializations. A tool returns to Select after one connection unless it was made sticky (CNV-03).
- **A valid start** (`isValidConnectionSource`). Plain connection: anything. Relationship: the source is the object or connection of an ArchiMate concept, and the type may start at that concept: the matrix says so (MDL-04), and a junction only starts the type it already carries.
- **A valid connection** (`isValidConnection`). Plain connection: one of the two ends is a note, a legend, a group or a view reference; the other end may be any object or the connection of a relationship, and both ends may be the same object. An image accepts any plain connection that ends on it (`BasicConnectionPolicy`). Relationship: both ends belong to ArchiMate concepts, they are not both connections, and `ArchimateModelUtils.isValidRelationship` allows the type between the two concepts. That check covers the matrix, the junction rules, and that a relationship cannot connect to a concept it already connects.
- **Connection to connection.** The connection of a relationship can be the source or the target of another relationship. A plain connection cannot. The end sits at the middle of the line (RND-10).
- **A relationship that exists.** Before creating, look for relationships of this type from the source's concept to the target's concept. If there are any, ask: "A relationship of this type already exists between 'A' and 'B'." with the list of them, the first selected. Select draws a connection for the chosen one; New creates another.
- **The new connection** (`ArchimateDiagramModelFactory`): a relationship of the type with an empty name, carrying the specialization if the tool was one; a connection with the default text alignment and no colours, font or line width of its own.
- **The command.** Connects the connection to both ends, which sets the relationship's source and target to their concepts, and adds a new relationship to the default folder for relationships. Undo disconnects the connection and takes a new relationship out of its folder; an existing one is left alone. The new connection is selected.
- **A loop.** When source and target are the same object, three bendpoints are added so the line is visible. With `w = max(100, 0.6 × width)` and `h = max(60, 0.6 × height)` of the object, cut to whole numbers (100 and 60 for a default size), the offsets are (w, 0), (w, h) and (0, h), the same for start and end.
- **Reconnect.** Dragging an end to another object is allowed when `isValidConnection` holds for the new pair and the object is not the one it already ends at. A plain connection just gets its new end. For a relationship the command visits every connection of that relationship, on every view:
  - On this view: if the new object's concept is not yet an end of the relationship on that side, every connection of the relationship on this view moves to the new object. If it is (another object of the same element), only the dragged connection moves and no other view changes.
  - On another view: if the new concept has objects there, the connection moves to the first of them; if it has none, the connection is deleted from that view.

  The relationship's source or target changes with it. All of this is one undo step. An end can also be dropped on the line of another relationship when the rules allow it. The Java edit part gives no anchor for that case while dragging, but its policy returns the command: check it in the Java app before building.
- **The warning.** If another view was changed: "This connection is used in one or more Views and will be affected by this action." The Java app asks after doing it and undoes on No.
- **Undo of a reconnect** restores both ends and the connection's old place in the lists of its source and target. A reconnect that makes a loop adds the three bendpoints if there are none.

Different on purpose:

- **The warning comes first.** Here the alert is shown before anything changes, with Reconnect and Cancel, because a command does not open a dialog (as in CNV-04). The result is the same.
- **Feedback (D-12).** A line follows the pointer from the source; a valid end gets an outline in the accent colour; over an invalid one the pointer is the system's "not allowed". The Java app's own cursors are not copied.
- **No setting** for the reconnect warning; it is always shown. **Assumed.**
- The Magic Connector and Invert Connection Direction are not in this spec (CNV-15; the second is in no row of PLAN.md yet).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the sheet and the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: choose a tool, click the source, click the target; or press on the source and drag to the target. Esc cancels. To reconnect, drag one of the two end handles of a selected connection (CNV-01) to another object.
- Keyboard: Return on a relationship in the palette makes it the active tool. On the canvas, Tab moves the selection (CNV-01) and Return acts as a click on the selected object: the first Return takes the source, the second the target. If an end is not valid the system beeps and the tool stays active; Esc cancels. **Assumed.** Reconnecting without the pointer is left to CNV-18.
- The sheet for an existing relationship: the type as title, the message, a list of the relationships (name, and the specialization in brackets), and the buttons New and Select (default).
- The warning is a standard alert on the document window.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

A new relationship is an `element` in the Relations folder with `source` and `target`; its connection is a `sourceConnection` on the source object with `source`, `target` and `archimateRelationship`; a loop has three `bendpoint` children. A reconnect rewrites those attributes on every view it touched. The Java app opens the file with the same relationships and lines (P3).

## 8. Localization

New strings: the eleven relationship names and Connection (from the table RND-03 introduced), Create Connection, Change Source Connection, Change Target Connection, New Connection, the message about an existing relationship, Select, New, Reconnect, the warning's two sentences.

## 9. Tests

- L1 Unit: the rules for a start and for a pair, for plain connections and relationships, junctions and connection to connection; reuse of an existing relationship; the command with undo and redo for a new and for a reused relationship; the loop's bendpoints for a default-sized and a large object; a reconnect on one view, on two views with and without the new concept, and its undo. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/policies/ArchimateDiagramConnectionPolicyTests.java`, `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/commands/CreateDiagramArchimateConnectionWithDialogCommandTests.java` (not the swap case, which is CNV-15's) and the two connection cases of `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/ArchimateDiagramModelFactoryTests.java`.
- L2 Parity: steps 2, 6 and 7 scripted, and the reconnect of step 9, each saved and passed through the Java app's load and save: it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2 to 5 and 8 of the click-through; the accessibility audit on the sheet and the alert, light and dark.
- L4 Performance, on a view of `large`: the line that follows the pointer and the check of the object under it stay under 16 ms per frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
