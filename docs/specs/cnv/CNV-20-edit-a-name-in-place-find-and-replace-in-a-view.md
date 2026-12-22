# CNV-20 Edit a name in place; find and replace in a view

Milestone: M4 · Depends on: CNV-03, CNV-19, EDT-02 · Introduces: In-place text editor; rename on a view; find and replace in a view

## 1. Goal

A name can be typed where it is drawn: a double-click on the name of an object or a connection, or the Rename command, opens a text field on the view, and a new object from the palette opens it at once. The Find and Replace window of EDT-02, which searches the tree, searches the view instead when the view is in front: it finds the objects and connections whose text matches, selects them on the view and replaces the text as one step on the undo.

## 2. Click-through test

1. Copy `native/Reference/corpus/testFindReplace.archimate` to the Desktop and open the copy at the view "FindMe 10". Open the same view in the Java app beside it.
2. Double-click the name of "FindMe 3": a text field opens on the name, in the same font and alignment. Change the name and press Return: the view and the tree show the new name. Press ⌘Z.
3. Select "Application Component" and press Return: its name opens. Type something and press Esc: nothing changes.
4. Zoom to 200% and double-click a name: the field and its text are twice as large.
5. Choose Business Actor in the palette and click on the view: the new actor's name is open for editing. Type "Customer" and press Return. Press ⌘Z: the name is "Business Actor" again. Press ⌘Z again: the object and the element are gone.
6. Double-click the name of a connection ("FindMe 9"): the field opens on the label. Paste a text with a line break: the break is removed.
7. Click the view and press ⌘F. In the Find and Replace window, Include Folders is dimmed. Type "FindMe" and click Next four times: "FindMe 1", "FindMe 2", "FindMe 3" and "FindMe 4" are selected one after the other and scrolled into sight. A fifth click selects "FindMe 1" again.
8. Tick Include Relations and click Find All: five items are selected, the connection "FindMe 9" among them.
9. Type "Found" in Replace With and click Replace All: the five names read "Found …" on the view and in the tree. The Edit menu says "Undo Replace Text"; one ⌘Z brings all five back.
10. Select "FindMe 3" and click Replace: only that name changes. Click Replace again: the next match is selected.
11. Click in the tree and click Next: now the tree is searched, as in EDT-02.
12. Save and open the file in the Java app: the names are the same there.

## 3. Data model

- `InPlaceTextEditor` in `ArchimateCanvas`: a system text field laid over the canvas, single line or several lines.
- Renaming uses the command that sets a name, on the document's undo (EDT-01). Undo name: "Rename".
- `ViewFindReplace` in `ArchimateCanvas`: gives EDT-02's `FindReplace` the items of a view in search order, and each item's text. Replacing uses the same set-name command, or the one that sets a note's text. Undo name: "Replace Text".
- No new field in the model. The options are EDT-02's `FindOptions`.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `D/directedit/MultiLineTextDirectEditManager.java`, `D/directedit/AbstractDirectEditManager.java`: the in-place editor.
- `D/policies/PartDirectEditTitlePolicy.java`, `D/editparts/ArchimateElementEditPart.java`, `D/editparts/DiagramConnectionEditPart.java`, `D/editparts/LeafEditPart.java`: what can be renamed in place, and how it starts.
- `D/commands/CreateDiagramObjectCommand.java` (`editNameOfNewObject`): editing the name of a new object.
- `E/ui/UIUtils.java`: the characters a name may not hold.
- `D/DiagramEditorFindReplaceProvider.java`: find and replace in a view.
- `D/actions/FindReplaceAction.java`, `D/AbstractDiagramEditor.java` (`getAdapter`): how a view offers it.
- `E/ui/findreplace/FindReplaceDialog.java` (`partActivated`, `updateParameterWidget`), `E/ui/findreplace/AbstractFindReplaceProvider.java`: the window follows what is in front; the matching rule.
- `com.archimatetool.model/src/com/archimatetool/model/impl/DiagramModelArchimateObject.java`, `com.archimatetool.model/src/com/archimatetool/model/impl/DiagramModelReference.java` (`getName`, `setName`): whose name an object carries.

Editing in place, behaviour that must match:

- **Starting an edit:** the Rename command, or a double-click on the name. A double-click elsewhere on the object shows the inspector (CNV-01).
- **After creating** from the palette (CNV-03) the new object's name opens for editing ("Edit name after creating new object from Palette", on by default). Renaming is a second step on the undo.
- **What is edited:** the name of an element's object, a group, a view reference or a connection, never the text a label expression makes of it. The name of an ArchiMate object or connection is the name of its element or relationship, and the name of a view reference is the name of the view it points at, so every view and the tree follow. A junction has no name on the view and cannot be edited in place.
- **Single line** (names): line breaks typed or pasted are removed; Return and Tab commit. **Several lines** (a note's text, CNV-13): Return adds a line and ⌘Return commits, so a note can be finished with the keyboard. The Java editor commits such a text with Control-Return, which comes from JFace's text cell editor and is not in this repository. Esc cancels; a click outside commits. Characters that XML 1.0 does not allow are removed as they are typed or pasted (`applyInvalidCharacterFilter`).
- **Where the editor sits** (`MultiLineCellEditorLocator`): for an object, 5 to the right of its left edge, at the height where the name is drawn, as wide as the object and as high as the text needs, at most the object's height. For a connection, on its label, between 100 and 600 wide. It uses the label's font and the object's text alignment.
- **No change, no command.** Committing an unchanged name puts nothing on the undo (GEF's direct-edit manager, not in this repository; check in the Java app).

Find and replace in a view, behaviour that must match:

- **Which is searched.** The window works on the view when the view has the focus and on the tree when the tree has it (`partActivated`). The rules for a text that matches, for the new text, and for when the buttons are enabled are EDT-02's.
- **The order** (`getMatchingEditParts`): the objects of the view in drawing order, a parent before its children. With Include Relations, directly after each object the connections that start at it. A connection that starts on another connection is not visited, so it is never found.
- **An item's text** (`getStringFromEditPart`): for a note its text, for everything else its name as defined above. What cannot be selected (CNV-01) is not searched; the view itself never matches.
- **Next and Previous** (`findNextEditPart`): from the first selected item to the next match in that direction; with nothing selected, from the first item, or from the last going backward. The match becomes the selection and is scrolled into sight. After the last match the search goes round to the first; the tree's search does not.
- **Find All** selects every match and scrolls to the first.
- **Replace:** if the first selected item matches, its text is replaced; otherwise Replace does what Next does.
- **Replace All** replaces the text of every match as one undo step, selects the matches and scrolls to the first.
- **The command** sets the note's text or the name. Its undo name is "Replace Text", for one item and for many.
- **Options.** Include Folders means nothing for a view and is dimmed (`understandsParameter`). Case Sensitive, Whole Word and Include Relations apply.
- No match gives EDT-02's "Not Found".

Different on purpose:

- **The editor scales with the zoom** (FND-04); the Java editor keeps its font size at every zoom.
- **Renaming by a second click** on a selected name is left out; Return starts it, as in Finder.
- **No setting** for "Edit name after creating"; it is on, the Java default. **Assumed.**
- **Scope, Direction and the literal Replace With** are as EDT-02 decided them for the tree.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the text field and the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: double-click a name; or right-click and choose Rename (CNV-19's menu). Click outside to commit.
- Keyboard: Return with one object or connection selected opens its name, or a note's text; Edit ▸ Rename does the same. In the editor Return commits a name; in a note Return starts a new line and ⌘Return commits. Esc cancels. ⌘F opens Find and Replace; ⌘G and ⇧⌘G are Next and Previous, as in EDT-02. **Assumed:** Return and ⌘Return. The one table of canvas keys is in CNV-23.
- The in-place editor is a system text field, so it has the system's spelling, input methods, and its own undo while it is open. Cut, copy, paste and delete go to the field while it is open.
- The Find and Replace window is EDT-02's; this spec adds no control to it.

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Writes the `name` of an element, relationship, group or view, or the `content` of a note. No diagram object changes. The Java app shows the new texts (P3); a label may wrap elsewhere (D-12).

## 8. Localization

New strings: Rename, Replace Text. The window's strings are EDT-02's.

## 9. Tests

- L1 Unit: line breaks and invalid characters removed from a name; in the several-line editor Return adds a line and ⌘Return commits; the editor's frame for an object and for a connection label at 100% and 200%; whose name is set for an element's object, a group, a view reference and a connection; the search order with and without Include Relations on "FindMe 10" (four and five items); Next going round, Previous, Find All; Replace on a matching and on a non-matching selection; Replace All as one undo step; a note's text. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/DiagramEditorFindReplaceProviderTests.java`.
- L2 Parity: rename one object and replace all "FindMe" on the view, save, and pass the file through the Java app's load and save: it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2, 3, 5 and 7 to 9 of the click-through; the accessibility audit on the window with the editor open and with Find and Replace open, light and dark.
- L4 Performance: each keystroke in the editor redraws within 16 ms on a view of `large`; Find All and Replace All on that view finish within 100 ms.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
