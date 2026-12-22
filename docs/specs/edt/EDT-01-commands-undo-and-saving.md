# EDT-01 Commands, undo and saving

Milestone: M3 · Depends on: APP-01, MDL-07 · Introduces: commands on the document's undo, with rename in the tree as the first one; save; autosave; changes on disk

## 1. Goal

From this spec on a model can change. Every change is a command that can be undone and redone, and the commands of one model sit on the undo of its document (D-7). The document that APP-01 opens read-only becomes a normal Mac document: it knows when it has unsaved changes, saves itself in place, writes the file the Java app would write, and notices when another app changes the file on disk. The spec builds this base and one command to prove it with, renaming a row in the tree. Every later editing spec adds its own commands to this chain and nothing else.

Rename is built here and not with the other tree commands (TRE-01, TRE-03) because this spec needs one change to click through, and rename is the smallest.

## 2. Click-through test

1. Copy `native/Reference/corpus/Archisurance.archimate` to the Desktop and open the copy in our app. Edit > Undo is greyed out and the title bar does not say "Edited".
2. Choose File > Duplicate and save the duplicate as `copy.archimate` on the Desktop. In Terminal, `cmp ~/Desktop/copy.archimate native/Reference/5.12.1/Archisurance/saved.archimate` prints nothing: a model that was not changed saves to the Java app's bytes. Close the duplicate.
3. In the tree open Business > Actors, select "Client", press Return, type "Customer" and press Return. The row shows the new name, the title bar says "Edited" and the Edit menu says "Undo Rename".
4. Press ⌘Z: the name is "Client" again, "Edited" is gone and the Edit menu says "Redo Rename". Press ⇧⌘Z: "Customer" again.
5. Press Return on the row and Return again without typing. The Edit menu still says "Undo Rename" once: nothing was added.
6. Press ⌘S, or wait until the app saves by itself. "Edited" goes away. ⌘Z still undoes the rename and the document is edited again. Redo it and save.
7. Open the file in the Java app: the actor is called "Customer" and the model opens without a message. Rename it there to "Client 2" and save in the Java app. Within a few seconds the row in our window reads "Client 2", and Edit > Undo is greyed out.
8. Rename the row in our app and, while the title bar still says "Edited", change and save the model in the Java app again. Our app shows the system's message that the file was changed by another application, with the choice which version to keep. If our app had already saved, try again.
9. Select the folder "Business" and press Return: nothing happens, a top-level folder has a fixed name.

## 3. Data model

New in `ArchimateModel`, Foundation only:

- `Command`: a protocol with `label`, `canExecute`, `execute()`, `undo()` and `redo()`. `redo()` is `execute()` unless a command says otherwise.
- `CompoundCommand`: commands that run in order and are undone in reverse order, as one command. Its label is its own or, without one, that of its first member. It cannot execute when it is empty or when a member cannot. A compound with one member can be replaced by that member (GEF's `unwrap`).
- `SetValueCommand`: sets one field of one model object (Java: `EObjectFeatureCommand`). It reads the old value when it is made and cannot execute when old and new are equal.
- `AddListMemberCommand`, `RemoveListMemberCommand`: add an object to a list of the model and take one out, as the Java classes of these names do. Removing reads the position when it runs; undo puts the object back there. Later specs build on them (EDT-03, INS-03).
- `CommandStack`: one per model, made with an `UndoManager`. `execute(_:)` does nothing when the command cannot execute; otherwise it runs it and registers it with the undo manager. It keeps no undo or redo list of its own.
- `canRename(_:)`: the rule of section 4.

The document owns the stack of its model. No field of the model is new and nothing of this is stored in a file.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- GEF's `CommandStack`, `Command` and `CompoundCommand` (`org.eclipse.gef.commands`). GEF is not in this repo; what is said about it below comes from how the Java app uses it.
- `E/model/commands/EObjectFeatureCommand.java`, `E/model/commands/AddListMemberCommand.java`, `E/model/commands/RemoveListMemberCommand.java`, `E/model/commands/NonNotifyingCompoundCommand.java`, `E/model/commands/EObjectNonNotifyingCompoundCommand.java`
- `E/model/impl/EditorModelManager.java`: one stack per model, the dirty state, save, save as, close.
- `E/model/impl/ArchiveManager.java`: plain file or archive.
- `E/actions/SaveAction.java`, `E/actions/SaveAsAction.java`
- `E/views/tree/commands/RenameCommandHandler.java`, `E/views/tree/actions/RenameAction.java`, `E/views/tree/TreeModelViewer.java` and `E/ui/components/TreeTextCellEditor.java` (the cell editor)
- `com.archimatetool.model/src/com/archimatetool/model/ModelVersion.java`

**Commands, must match**

- One stack per model (`EditorModelManager.createNewCommandStack`), shared by the tree, the inspector and every view of that model.
- A command that would change nothing is not run: no undo step, and the model does not become dirty (`EObjectFeatureCommand.canExecute`; an empty compound).
- A compound is one undo step. Members run in order and are undone in reverse order.
- A command that needs a position to undo reads it at the moment it runs, not when it is made, because an earlier member of the same compound can have moved things (every delete command stores its index in `execute`).
- Running a new command empties redo. The depth of undo is not limited.
- Around a compound the listeners get one notice at the start and one at the end, so the tree draws once (`NonNotifyingCompoundCommand`). Here: the change events (MDL-03) of one command arrive as one batch, on execute, on undo and on redo.
- The model is dirty when the stack is not where it was at the last save (`isModelDirty`, `markSaveLocation`). Undoing back to the save makes it clean; undoing past the save makes it dirty again. The stack survives a save.

**Rename, must match**

- Can be renamed: an element, a relationship, a view, the model, and a folder the user made. The nine top-level folders cannot (`RenameCommandHandler.canRename`).
- In place in the tree, for exactly one selected row (`RenameAction.update`). The command is called "Rename" and sets the name. Any text is accepted, an empty name too; the row then shows what APP-01 shows for an object without a name.
- The field drops line breaks, and characters that XML 1.0 does not allow, as they are typed or pasted (`E/ui/UIUtils.java`: `applyNewlineFilter`, `applyInvalidCharacterFilter`). Every later text field that writes to a model does the same; a field of several lines keeps its line breaks.

**Saving, must match** (`EditorModelManager.saveModel`)

1. The integrity check (MDL-07) runs first. If it fails nothing is written; the user sees "Error in model", "There was an error in model: <name>" and the check's messages in sorted order.
2. A model without a file asks where to save, and `.archimate` is added to the name.
3. The file gets version 5.0.0, whatever version it was read with.
4. The file is plain XML when no image is in use and an archive when one is (`ArchiveManager.saveModel`, FMT-03).
5. The save point of the stack moves to where the stack is.

**How this fits a Mac document**

*Assumed:* APP-01's document is SwiftUI's `Document` in a `DocumentGroup` (macOS 27), the kind the document skill of section 5 describes. The five parts hang together like this, and nothing may go around it; with another kind of Mac document the same five parts hold:

1. **Command to undo.** `CommandStack.execute` runs the command and registers one undo action with the document's undo manager. The action calls `undo()` and registers the redo, which calls `redo()`. The action's name is the command's label, so the Edit menu reads "Undo Rename".
2. **Undo to unsaved changes.** The document scene takes registered undo actions as its sign that the document has unsaved changes. So there is no dirty flag of our own, and a change that does not go through the stack is never saved. Undoing back to the last save makes the document clean again, as in the Java app.
3. **Unsaved changes to autosave.** The scene saves a document with unsaved changes in place, by itself. ⌘S is the same write. A document without a file gets the system's save panel; the app writes nowhere else (D-11).
4. **The write.** Steps 1, 3 and 4 of the Java save happen when the scene asks the document for its snapshot, on the main actor; the bytes go to disk in the background. A failed integrity check is thrown as the save's error: the system shows it, the file is untouched and the document stays edited. *Assumed:* the snapshot is the finished file content, because model objects cannot be handed to another thread; section 9 measures it.
5. **Changed on disk.** The scene watches the document's file.
   - No unsaved changes: the scene reads the file again and hands it to the same document. The document replaces its model, empties the undo manager (the old commands point at objects that are gone) and the window finds its selection, its expanded folders and its open views again by id; what no longer exists drops out.
   - Unsaved changes: the system's own message lets the user keep one version. Nothing is overwritten without it.
   - File > Revert To arrives the same way as a changed file.

   If the scene turns out not to read a changed file again by itself, stop and ask the owner before building a file watcher.

**Different on purpose**

- No "Save changes?" at close or quit. The Java app asks Yes, No or Cancel for every dirty model (`askSaveModel`); a Mac document saves itself (D-7). No asterisk before the model's name either: the title bar says "Edited".
- Save As is the system's Duplicate, Rename and Move To. The Java app refuses a file that another open model uses; here the other window sees its file change (part 5).
- Rename starts with Return, the Mac's way in a list, where the Java app uses F2 (D-12).
- *Assumed:* no `.bak` copy beside the file. The Java app makes one before every save (`backupOnSave`, on by default). A sandboxed app cannot write beside the document, and File > Revert To gives earlier versions.
- *Assumed:* in the app a model with images is always saved as an archive. The Java app writes plain XML and an `images` folder when the model's folder holds a `.git` folder (`ArchiveManager.useArchiveFormat`); the sandbox lets the app see neither. The command line (FMT-03) can.
- *Assumed:* a document read from a file with a later model version asks once, before its first change, whether to go on, since saving writes version 5.0.0 (P10; FMT-05 knows the file's version). Cancel leaves the model as it is.
- The Java app's animation of commands (`AnimationUtil`) is not ported.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md). Also `building-document-based-swiftui-applications` (installed for the owner's account) for the document, its snapshot and its undo.

- APP-01's document becomes a read-write document. Its File menu is the system's: Save, Duplicate, Rename, Move To, Revert To. Edit > Undo and Redo carry the command's name.
- Rename: Return on the selected row, or Edit > Rename. A text field takes the place of the row's name. Return or a click elsewhere commits; Escape cancels.
- The errors of a save and the later-version question are standard alerts.
- Accessibility: Rename is in the menu bar and among the row's VoiceOver actions; the text field has the label "Name".

## 6. Automation

None. The commands can be used from the command-line tool, but this spec adds no option.

## 7. File compatibility

Reads and writes `.archimate` through FMT-01 to FMT-05. A model that was not changed saves to the bytes of the Java app's `saved.archimate` (P3). A changed model opens in the Java app without a message. Nothing about undo, selection or the window goes into the file. Content the app does not know (FMT-05) stays with its object through a command and its undo.

## 8. Localization

New strings in the String Catalog: "Rename" (menu item and command label), "Error in model", "There was an error in model: %@", the later-version question and its two buttons. The check's own messages belong to MDL-07. "Undo", "Redo", "Edited" and the message about a changed file are the system's.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`.

- **L1 Unit.** Carried over from `T/model/commands/CommandsTests.java`: `testEObjectFeatureCommand`, `testNonNotifyingCompoundCommand`, `testEObjectNonNotifyingCompoundCommand` (its four delete tests go with TRE-01). From `T/model/impl/EditorModelManagerTests.java`: `isModelDirty_Model` and `saveModel`. Our own: execute, undo and redo through a `CommandStack` whose `UndoManager` does not group by event; a command that cannot execute registers nothing; a compound undoes in reverse order; a new command empties redo; an object removed from a list comes back at its old position; the undo action carries the label; `canRename` for every kind of object; a failed integrity check stops the save and leaves the bytes on disk as they were.
- **L2 Parity.** Every corpus model the Java app loads goes through the document's read and its write without a change and gives the bytes of `saved.archimate`. Rename, undo, save: the same bytes. Rename, save, read again: the integrity check passes and the name is there.
- **L3 UI.** Rename a row with the keyboard; the Edit menu reads "Undo Rename", then "Redo Rename"; the document is no longer edited after the undo; save, close and reopen shows the name. With a clean document the test overwrites the file and the window shows the new content. The window passes the accessibility audit in light and dark.
- **L4 Performance.** The time the snapshot of `large` takes on the main actor is measured and written in the pull request. If typing a name stutters while it saves, raise it with the owner.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
