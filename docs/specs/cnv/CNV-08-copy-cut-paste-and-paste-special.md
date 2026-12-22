# CNV-08 Copy, cut, paste and Paste Special

Milestone: M4 · Depends on: CNV-05 · Introduces: Copy snapshot; pasteboard; paste between models

## 1. Goal

Selected objects can be copied or cut and pasted onto the same view, another view, or a view of another open model. The app decides as the Java app does whether the pasted objects show the same elements again or new copies of them; Paste Special forces showing the same ones. Connections between the copied objects come along. Pasting into another model brings the elements, their specializations and their images with it.

## 2. Click-through test

1. Copy `native/Reference/corpus/testCopySnapshot.archimate` and `native/Reference/corpus/testmodel1.archimate` to the Desktop. Open the first at "Default View".
2. Press ⌘A, ⌘C, ⌘V. A second set of the 8 objects and 11 connections appears 10 to the right and 10 down, selected. The tree has new elements whose names end in "(copy)".
3. Press ⌘V again: a third set, 20 and 20 from the first.
4. Press ⌘Z twice. Right-click an empty spot and choose Paste: the set's top left corner is at that spot.
5. Press ⌘Z. Choose Edit ▸ Paste Special (⇧⌘V): a second set appears and the tree has no new elements. Rename one pasted object: the original's name changes too. Press ⌘Z twice.
6. Select one object and press ⌘X: it leaves the view with its connections; its element is still in the tree. Press ⌘V: it is back, 10 to the right and 10 down, and shows the same element.
7. Select everything and press ⌘C. Open the copy of `testmodel1.archimate` at "0 Blank View" and press ⌘V: the objects and connections arrive, and that model's tree has new elements with the same names, without "(copy)".
8. In that window open "1 Sketch View": Paste is dimmed.
9. Close the window of `testCopySnapshot.archimate`: Paste is dimmed in the other window.
10. Save and open the files in the Java app: the pasted objects, connections and elements are there.

## 3. Data model

- `CopySnapshot` in `ArchimateModel`: detached copies of the copied objects with their children, of the connections between them, the link from each copy to its original, the source model and the kind of view.
- `PasteCommand` in `ArchimateModel`. Undo name: "Paste". Cut is the copy plus one undo step named "Cut".
- `DiagramPasteboard` in the app: holds the current snapshot for all windows and puts a marker of a private type on the system pasteboard.
- No new field in the model.

## 4. Java reference

`D/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `E/` for `com.archimatetool.editor/src/com/archimatetool/editor/`, `M/` for `com.archimatetool.model/src/com/archimatetool/model/`.

- `D/actions/CopySnapshot.java`: the snapshot, the decision between the same and new concepts, the positions, the paste command.
- `D/actions/CopyAction.java`, `D/actions/CutAction.java`, `D/actions/PasteAction.java`, `D/actions/PasteSpecialAction.java`: when each is enabled, and the click point.
- `E/ui/LocalClipboard.java`: the clipboard inside the app.
- `D/commands/DiagramCommandFactory.java`: what Cut removes.
- `M/impl/DiagramModelArchimateObject.java`, `M/impl/DiagramModelArchimateConnection.java` (`getCopy`): a copy of an object carries a copy of its concept.
- `M/util/ArchimateModelUtils.java` (`getProfileByNameAndType`), `E/model/IArchiveManager.java` (`copyImageBytes`): specializations and images in another model.

Behaviour that must match:

- **Copy** is enabled when the selection holds at least one object; connections alone cannot be copied.
- **What the snapshot holds.** Every selected object that has no selected ancestor, with all its children, in their order on the view. And every connection whose two ends are both in the snapshot, whether it was selected or not; for a connection on a connection this must hold all the way down. The snapshot does not change when the originals are edited or deleted afterwards.
- **Paste is enabled** when there is a snapshot, the target view is of the same kind as the source (ArchiMate, sketch or canvas), and at least one copied object can go there. A view reference can only go to a model that holds the view it points at; otherwise it is left out.
- **The same concepts or new ones,** decided once for the whole paste:
  - Paste makes new concepts when the target is another model, or when one of the copied concepts has been deleted from the model, or when the target view already shows one of them. Otherwise the pasted objects show the same concepts.
  - Paste Special in the same model always shows the same concepts, also when the view shows them already. In another model it makes new ones.
- **New concepts** are copies with new ids. In the same model their name gets " (copy)" at the end; in another model the name is kept. They go to the default folder of their type, not to the original's folder. A copied relationship connects the new concepts.
- **Where.** A pasted top-level object becomes a child of the view, also when its original was inside another object. Its position is the original's position on the view plus an offset; children keep their bounds.
  - If the user pressed a mouse button on the view since the last copy or paste, the offset puts the top left corner of the whole set at that point.
  - Otherwise each paste adds 10, 10 to the offset: 10 for the first paste, 20 for the second. After a paste at a click, the next one lands 10, 10 from it.
- **Another model.** For each specialization on a pasted concept, the target model's specialization with the same name and type is used; if there is none, a copy is added to the target model, with its image. Every image an object or specialization uses is copied into the target model's images and the path is set to where it landed.
- **The command.** Adds the objects to the view and, when new, the concepts to their folders; the connections are connected. Undo takes all of it out again and restores the target model's list of specializations. The pasted top-level objects are selected.
- **Cut** copies, then removes the selected objects from the view with their children and connections. It uses the commands that take an object or a connection off a view (`DiagramCommandFactory`), which TRE-01's delete already needs; CNV-09 gives them their menu item. The concepts stay in the model.
- **The clipboard** is one for the whole app. When the model a snapshot came from is closed, the snapshot is dropped.
- **Menu and keys.** Edit ▸ Cut ⌘X, Copy ⌘C, Paste ⌘V, Paste Special ⇧⌘V, and the same in the context menu.

Different on purpose:

- **The system pasteboard carries only a marker.** As in the Java app, the snapshot lives in the app's memory, so it can be pasted into any window of this app until something else is copied or the app quits. Nothing is offered to other apps; Copy As Image to Clipboard is a separate Java command that is in no row of PLAN.md yet.
- **Positions come from the snapshot.** The Java app reads each original's position again at the moment of pasting, so moving the original after copying moves the paste. Here the position at the time of copying is used. **Assumed:** nobody relies on the Java behaviour.
- **No setting** for "Paste Special behaviour"; it is "Always paste a reference", the Java default. **Assumed.**
- Locked objects, which Copy skips, exist only on canvas views (CAN-01).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the keyboard path, and `ios-localization` for the strings (CLAUDE.md).

- Pointer: the context menu on the selection or on empty space. Paste from the context menu lands at the point that was right-clicked.
- Keyboard: ⌘X, ⌘C, ⌘V and ⇧⌘V, through the standard Edit menu. A paste without a click lands 10, 10 from the originals.
- The commands are dimmed when they do not apply. While a name is edited in place they go to the text field (CNV-03).

## 6. Automation

None: editing on the canvas has no command-line option, and App Intents come later (DESIGN §2).

## 7. File compatibility

Writes new `child` and `sourceConnection` elements on the view and, for new concepts, new `element`s in the model's folders, all with new ids. Pasting into another model can add `profile` elements and images; a model that gets its first image is saved as an archive (FMT-03). The Java app opens the result with the same objects and concepts (P3).

## 8. Localization

New strings: Paste Special, Paste (the undo name), Cut (the undo name), and "(copy)" as the ending of a copied name. Cut, Copy and Paste in the menu are the system's.

## 9. Tests

- L1 Unit: what the snapshot holds for nested selections and for connections with one or both ends copied; when Paste is enabled; the decision between the same and new concepts in each of the cases above; names and folders of new concepts; the offset with and without a click and over three pastes; a view reference pasted into another model; specializations matched and copied; an image copied; undo and redo; Cut. Carried over: `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/actions/CopySnapshotTests.java`, without its first case, which tests a Java helper.
- L2 Parity: steps 2, 5 and 7 scripted, each result saved and passed through the Java app's load and save: it loads without a message and writes back the same bytes. Then undo everything and save: the bytes equal `saved.archimate` of the reference output.
- L3 UI: steps 2 to 6 of the click-through; the accessibility audit on the window, light and dark.
- L4 Performance: copying a whole view of `large` and pasting it on the same view finishes within 500 ms, and the view then drags under 16 ms per frame.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
