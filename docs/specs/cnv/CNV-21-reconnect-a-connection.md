# CNV-21 Reconnect a connection

Milestone: M4 · Depends on: CNV-05, TRE-01 · Introduces: Reconnect; its effect on other views

## 1. Goal

An end of a selected connection can be dragged to another object. For a plain connection that is all. For a relationship the model changes too: the relationship gets a new source or target, and every view that shows it follows, or loses the line when the new end is not on that view. The app warns before it changes other views. What changes where is exactly what the Java app does.

## 2. Click-through test

1. Copy `native/Reference/corpus/testmodel1.archimate` to the Desktop and open the copy at "0 Blank View". Create a Business Actor and two Business Roles, name them "Clerk", "Seller" and "Buyer" in the inspector, and connect "Clerk" to "Seller" with Assignment (CNV-05).
2. Select the assignment and drag the handle at its target from "Seller" to "Buyer": "Buyer" is highlighted on the way. The line now ends at "Buyer", and in the tree the relationship goes from "Clerk" to "Buyer". The Edit menu says "Undo Change Target Connection". Press ⌘Z: it is back.
3. Drag the same handle onto "Clerk" and let go: the pointer shows that it is not allowed, and the line is as before. The same over empty space.
4. Create a second actor "Manager" and drag the handle at the source from "Clerk" to "Manager": the relationship now starts at "Manager".
5. Connect "Manager" to "Seller" with Assignment again and choose Select in the sheet, so two lines show one relationship. Drag the target end of one of them to "Buyer": both lines move.
6. Create an association from "Seller" to "Buyer" and drag its target end onto "Seller": it becomes a loop with three bends.
7. Copy `native/Reference/corpus/Archisurance.archimate` to the Desktop and open the copy at "Business Process View". Drag the target end of the triggering from "Formalise Request" to "Create Contract" onto another process. An alert says that the connection is used in other views. Choose Cancel: nothing changes.
8. Do it again and choose Reconnect. On "Business Cooperation View" the same relationship now ends at the new process if that process is on the view, and is gone from the view if it is not.
9. Press ⌘Z once: both views and the tree are as before.
10. Save both files and open them in the Java app: the same ends, lines and relationships.

## 3. Data model

- `ReconnectDiagramConnectionCommand` in `ArchimateModel`: gives one connection a new source or a new target. Undo names: "Change Source Connection", "Change Target Connection".
- `ReconnectRelationshipCommand` in `ArchimateModel`: the step for a relationship, made of the command above for each connection that moves and of TRE-01's command that takes a connection off a view.
- `CanvasHit` (CNV-01) already knows the two end handles; this spec makes them draggable.
- No new field in the model.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/policies/ArchimateDiagramConnectionPolicy.java` (`getReconnectCommand`, `createArchimateReconnectCommand`, `isNewConnection`): what a reconnect does on every view, and the warning.
- `D/policies/BasicConnectionPolicy.java`: a reconnect onto an image.
- `D/commands/ReconnectDiagramConnectionCommand.java`: the command for one connection.
- `D/commands/CreateDiagramConnectionCommand.java` (`createBendPointsForCircularConnectionCommand`): the bends of a loop.
- `D/commands/DiagramCommandFactory.java`: removing a connection from another view.
- `D/editparts/DiagramConnectionEditPart.java` (`createEditPolicies`): the handles at the two ends.
- `D/editparts/ArchimateRelationshipEditPart.java` (`getSourceConnectionAnchor`, `getTargetConnectionAnchor`): a relationship's line as the new end.
- `com.archimatetool.model/src/com/archimatetool/model/impl/DiagramModelArchimateConnection.java` (`reconnect`): connecting sets the relationship's source and target.
- `E/preferences/IPreferenceConstants.java`, `E/preferences/PreferenceInitializer.java` (`showWarningOnReconnect`).

Behaviour that must match:

- **When it is allowed.** The new pair of ends passes `isValidConnection` of CNV-05 for the connection's type, and the new object is not the one that end is already on.
- **A plain connection** gets its new end and nothing else changes.
- **A relationship.** The command visits every connection of that relationship, on every view of the model:
  - On this view: if the new object's concept is not yet the relationship's end on that side, every connection of the relationship on this view moves to the new object. If it is (another object of the same element), only the dragged connection moves and no other view changes.
  - On another view: if the new concept has objects or connections there, the connection moves to the first of them; if it has none, the connection is taken off that view.

  Connecting a connection sets the relationship's source and target to the concepts of its ends, so the relationship in the model changes with it. All of this is one undo step.
- **The warning.** If another view was changed: "This connection is used in one or more Views and will be affected by this action. Are you sure you want to do this?" The Java app asks after doing it and undoes on No (`showWarningOnReconnect`, on by default).
- **A loop.** A reconnect that puts both ends on the same object adds the three bendpoints of CNV-05 if the connection has none.
- **Undo** restores both ends, removes bendpoints the reconnect added, and puts the connection back at its old place in the lists of its source and of its target, so the saved file is as before.
- **The line of a relationship as the new end.** The rules allow it where CNV-05 allows such a connection. The Java edit part gives no anchor for that case while dragging, but its policy returns the command: check in the Java app that the drop works before building it.

Different on purpose:

- **The warning comes first.** Here the alert is shown before anything changes, with Reconnect and Cancel, because a command does not open a dialog (as in CNV-04). The result is the same.
- **A relationship's end on an image is refused.** `BasicConnectionPolicy` accepts any end on an image, also that of a relationship, and the Java model then raises an error. Here only a plain connection can be moved onto an image.
- **Feedback (D-12).** The line follows the pointer; a valid end gets an outline in the accent colour; elsewhere the pointer is the system's "not allowed".
- **No setting** for the warning; it is always shown. **Assumed.**

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the alert and the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: drag one of the two end handles of a selected connection (CNV-01) to another object. Esc during the drag cancels; letting go where it is not allowed changes nothing.
- Keyboard: reconnecting an end stays pointer-only in the first release, as it is in the Java app. Without a pointer the nearest way is to delete the connection from the view and connect anew (CNV-05); that draws a relationship between the new ends and leaves the old relationship as it was. The alert works with the keyboard: Return is Cancel, the safe choice. **Assumed.** The one table of canvas keys is in CNV-23.
- The warning is a standard alert on the document window, with the buttons Cancel (default) and Reconnect.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Rewrites `source` or `target` of a `sourceConnection`, moves it to the new source's `child` when the source changed, and for a relationship rewrites `source` or `target` of its `element`; on other views it rewrites or removes the relationship's `sourceConnection`. The Java app opens the file with the same relationships and lines (P3).

## 8. Localization

New strings: Change Source Connection, Change Target Connection, Reconnect, the warning's two sentences. Cancel is the system's.

## 9. Tests

- L1 Unit: the command for a source and for a target, with undo back to the same places in both lists; refusal of the same object and of an invalid pair; a relationship with two connections on one view, moved to a new concept and to another object of the same element; two views with the new concept present and absent, and when the warning is due; the loop's bendpoints added and removed again by undo; a plain connection; an image as the new end. Carried over: the two reconnect cases of `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/policies/ArchimateDiagramConnectionPolicyTests.java`.
- L2 Parity: steps 2 and 6 scripted on `testmodel1`, and step 8 on Archisurance, each saved and passed through the Java app's load and save: it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2, 3, 7 and 8 of the click-through; the accessibility audit on the window and on the alert, light and dark.
- L4 Performance: dragging an end over a view of `large`, with the check of the object under the pointer, stays under 16 ms per frame; a reconnect of a relationship drawn on ten views finishes within 100 ms.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
