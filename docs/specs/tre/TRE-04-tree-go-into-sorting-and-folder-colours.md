# TRE-04 Tree: Go Into, sorting and folder colours

Milestone: M3 · Depends on: TRE-02, APP-04 · Introduces: Go Into, Back and Home in the tree; alphanumeric sorting; folder colours chosen by the user

## 1. Goal

Three ways the Java app's Models tree helps with a large model, none of which changes the model. Go Into makes one folder the whole tree, so its content is all there is to see, with Back and Home to return. Alphanumeric sorting puts "Process 2" before "Process 10" and "1.2" before "1.10". And the user can give each of the nine top-level folders a colour, which its subfolders take too. The switch and the colours live in Settings (APP-04).

## 2. Click-through test

Use copies of `Archisurance.archimate` and `testFindReplace.archimate` from `native/Reference/corpus/`, with the Java app beside them.

1. Open Archisurance. Select Business > Actors and choose Go Into from the context menu. The tree shows only the content of "Actors", as its top rows, and a bar above the tree names the folder. The other folders of the model, such as "Processes", are not shown.
2. Right-click the empty space of the tree and choose New (TRE-01): the menu is that of the folder "Actors", and a new business actor lands in it.
3. Go into a folder that you first make inside "Actors". Back returns to "Actors", Back again to the whole model, with the folders open as they were. Go into "Actors" and then its subfolder again and choose Home: the whole model at once.
4. Go into the new subfolder, then undo until the subfolder is gone: the tree goes Home by itself.
5. Go into "Actors" and press ⌘F (EDT-02). Find "Layered": the tree goes Home and selects "Layered View".
6. Open testFindReplace. In the folder "1" rename "FindMe 1" to "FindMe 10". The folder shows "Business Role", "FindMe 10", "FindMe 2". In Settings > General turn on "Alphanumeric sorting": the folder shows "Business Role", "FindMe 2", "FindMe 10", at once and in every window. The Java app does the same with its own switch.
7. Open Settings > Colours. Under Folders choose a colour for Business: in every window the folder "Business" and all folders below it have that colour, the other folders are unchanged. Quit and start again: the colour is still there. Reset brings the standard folder back.

## 3. Data model

New in `ArchimateModel`:

- `AlphanumericComparator`, with the Java class's name: compares two strings by the rules of section 4, on top of the system's collation.

In the app, per window and never stored: the folders gone into, in order.

Settings, with the Java app's names: `treeAlphanumericSort` (default off) and `folderColour_<folder type>` for each of the nine top-level folders, a colour as `#rrggbb`, empty by default. Nothing goes into a model file.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/views/tree/TreeModelView.java`: the Go Into, Back and Home actions in the tree's toolbar and context menu; `checkDrillDownHasValidInput`, `setDrillDownHome`. The actions themselves are Eclipse's `DrillDownAdapter`, which is not in this repo.
- `E/views/tree/actions/NewMenuContributionItem.java`: `getTreeInput`, New on the folder gone into.
- `E/views/tree/TreeModelViewer.java`: the comparator of the tree; `getRootVisibleExpandedElements`.
- `E/ui/components/AlphanumericComparator.java`
- `E/ui/factory/model/FolderUIProvider.java`: the colour of a folder's icon.
- `E/preferences/ColoursPreferencePage.java` (the group Folders), `E/preferences/GeneralPreferencePage.java` (the switch).

**Go Into, must match**

- Go Into is offered for exactly one selected row that can be opened, which in a model is a folder with something in it. The tree then shows what is in that folder as its top rows; the folder itself is not a row.
- One can go into a folder inside the folder shown. Back returns one step, with the folders open as they were at that step. Home returns to the whole model.
- Back and Home are offered only when the tree shows a folder; the three commands are in the tree's context menu and in its toolbar.
- When the folder shown is no longer in the model, by a delete or an undo, the tree goes Home (`checkDrillDownHasValidInput`).
- New with nothing selected works on the folder shown (`getTreeInput`). The search of TRE-02 filters what is shown.
- What the tree remembers for the next start (APP-04) are the folders that were open at Home; a start always begins at Home.

**Sorting, must match** (the comparator in `TreeModelViewer`)

- Folders come before everything else. The nine top-level folders keep the model's order; folders the user made are sorted like other rows.
- Rows are compared by the text they show (TRE-02), with the system's collation. APP-01 builds this much.
- With `treeAlphanumericSort` on, the same texts are compared by `AlphanumericComparator`:
  - A run of digits is compared as a number: "file2" before "file10", "9" before "10". Leading zeros do not change the number; with the same number the shorter run comes first: "7", "07", "007".
  - The text between numbers is compared with the collation.
  - When both texts begin with a numbered path of at least two numbers, the paths are compared number by number and a parent comes before its children: "1.2" before "1.2.1" before "1.10". A path may start after spaces and an opening bracket, and any characters that are not digits separate its numbers: "1.2", "1-2", "1_2", "2/1/1", "(1.1) Receive quotation".
  - Texts that are still equal are compared whole with the collation.
- Changing the switch sorts the open trees again at once and keeps the folders open.

**Folder colours, must match** (`FolderUIProvider`)

- There are nine colours, one for each top-level folder. A top-level folder and every folder below it show their icon in that colour.
- Without a chosen colour a folder has the standard icon.
- The colours are the app's, not the model's: they hold for every model and are remembered. In the Java app they are on the Colours page under Folders, in the tree's order, each with Edit… and Reset.

**Different on purpose**

- Go Into, Back and Home are menu items and a bar above the tree; the Java app has three buttons in the tree's toolbar (D-12).
- *Assumed:* a command that has to show a row outside the folder shown goes Home first: Find of EDT-02, the reveals of INS-04 and VAL-01. The Java app selects nothing in that case.
- The standard folder icon is the system's, in the sidebar's own colour, where the Java app's is yellow (D-12).
- The Java app's Colours page also holds the default colours of elements and connections and the import and export of a colour scheme. Those are not here; this spec makes the page with the Folders group only.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Go Into, Back and Home are in the context menu of the sidebar's outline and in the View menu. *Assumed:* Back has ⌘[, the Mac's shortcut for going back; the Java app has none for these.
- While the tree shows a folder, a bar above it holds a Back button, the folder's name and a Home button, all standard controls. At Home the bar is not there.
- Settings > General > Model Tree gets the switch "Alphanumeric sorting" (the rule of APP-04).
- Settings gets the page Colours with the group Folders: the nine folder names, each with the system's colour well and a Reset button that is enabled only when a colour is chosen.
- A folder's icon in the tree is the system's folder symbol, tinted with the chosen colour.
- Accessibility: the bar's buttons have their names as labels and VoiceOver reads the folder's name as "Showing folder Actors". A folder's colour carries no meaning of its own and is not read. Every colour well is labelled with its folder's name.

## 6. Automation

None.

## 7. File compatibility

Reads the model only. The folder shown, the sorting and the colours are never written to a model file, and the order of objects in the file does not change with the sorting.

## 8. Localization

New strings in the String Catalog: Go Into, Back, Home, "Showing folder %@", "Alphanumeric sorting", Colours, Folders, Reset. The folder names come from MDL-01.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`.

- **L1 Unit.** Carried over: all nine tests of `T/ui/components/AlphanumericComparatorTests.java`. Our own: the order of a folder's rows with the switch off and on; folders first; the top-level folders keep their order; the steps of Go Into, Back and Home as a list of folders; a deleted folder drops out of that list and what follows it.
- **L3 UI.** Go into a folder, make an element there, go Back and Home; delete the folder shown and see the whole model; turn the switch on and read the order of three rows; choose a folder colour and reset it. The sidebar with its bar and the Colours page pass the accessibility audit in light and dark.
- **L4 Performance.** Sorting the largest folder of `large` with the switch on is timed and written in the pull request.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
