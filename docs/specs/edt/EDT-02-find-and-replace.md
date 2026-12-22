# EDT-02 Find and replace

Milestone: M3 · Depends on: EDT-01 · Introduces: find and replace

## 1. Goal

Find and replace works on names. It finds the objects of a model whose name contains a text, one after the other or all at once, and it replaces that text in one name or in all of them as a single undoable command. This is how a modeller renames a term through a whole model, or removes " (copy)" from a batch of duplicates. It follows the Java app's Find/Replace for the Models tree.

## 2. Click-through test

Use two copies of `native/Reference/corpus/testFindReplace.archimate`, one in our app and one in the Java app (Edit > Find/Replace with the Models tree in front).

1. Press ⌘F. The Find and Replace window opens. With Find empty, every button is greyed out.
2. Type "FindMe" in Find and click Next ten times. First the model itself, "FindMe 0", is found, then "FindMe 1" to "FindMe 8" and "FindMe 10" in the order of the tree, with folders opening as needed. One more click: "Not Found". Previous goes back up.
3. Tick Include Relations and click Find All: all rows with "FindMe" are selected, the relationship "FindMe 9" among them.
4. Type "Found" in Replace With. Select "FindMe 1" and click Replace: the row is "Found 1" and stays selected. Click Replace again: "FindMe 2" is selected. Again: it is renamed.
5. Click Replace All: every remaining "FindMe" is "Found". The Edit menu says "Undo Rename" and one ⌘Z brings all of them back.
6. Tick Whole Word and look for "Find": "Not Found". Untick it and tick Case Sensitive, look for "findme": "Not Found".
7. Look for "f1": "Not Found". Tick Include Folders: the folder "f1" is selected. Look for "Business" with Include Folders on: the top-level folder "Business" is never selected, only "Business Role".
8. Type `$1` in Replace With, look for "Role" and click Replace All: the element is called "Business $1".
9. Save and open the file in the Java app: the names are as in our tree.

## 3. Data model

New in `ArchimateModel`:

- `FindOptions`: case sensitive, whole word, include folders, include relations.
- `FindReplace`: works on an ordered list of objects. `matches(_:text:)`, `next(after:text:forward:)`, `all(text:)`, `replaced(name:text:with:)`.

The app keeps the four options as settings, all off by default. The find and replace texts are not kept. Nothing goes into a model file.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/ui/findreplace/FindReplaceDialog.java`: the dialog, its buttons and options.
- `E/ui/findreplace/IFindReplaceProvider.java`, `E/ui/findreplace/AbstractFindReplaceProvider.java`: the options and how a text is matched and replaced.
- `E/views/tree/TreeModelViewerFindReplaceProvider.java`: find and replace in the Models tree.
- `E/views/tree/actions/FindReplaceAction.java`
- `E/views/tree/commands/RenameCommandHandler.java`: `canRename`, `doRenameCommands`.

**Must match**

- **What is searched.** The objects of the model in the order the tree shows them, from the top: the model, then every row, a folder before what it holds. What a filter or a hidden folder (TRE-02) takes out of the tree is not searched (`getSortedChildren`). *Assumed:* the model takes part as in the Java app, where it is a row of the tree; if APP-01's tree has no row for the model, finding it shows it in the inspector.
- **What can match** (`matches`): an object that can be renamed (EDT-01's rule, so never a top-level folder) and has a name. A folder only with Include Folders, a relationship only with Include Relations. Elements, views and the model always.
- **When a name matches** (`getSearchStringPattern`): it contains the text. The text is taken literally, not as a pattern. Without Case Sensitive, case is ignored for all letters, not only A to Z. With Whole Word there must be a word boundary before and after the text: "Find" does not match "FindMe 1", "Business" matches "Business Role".
- **Find** goes from the first selected row to the next match in the chosen direction, selects it and makes it visible. With nothing selected it starts at the top, or at the bottom going backward. It does not go round: after the last match it says "Not Found".
- **Find All** selects every match. No match: "Not Found".
- **Replace.** If the first selected row matches, its name is changed and it stays selected. If it does not, Replace does what Find does. So Replace, Replace, Replace walks through the model.
- **Replace All** changes every match in one undo step and selects them.
- **The new name** (`getReplacedString`): every occurrence of the text in the name is replaced, with case as the option says. Whole Word decides which names match; inside a matching name occurrences within longer words are replaced too.
- The command is "Rename" (EDT-01): one for a single name, one compound for several.
- Find and Find All need a text in Find. Replace and Replace All need it too; Replace With may be empty.
- The options are remembered. The first time all are off.

**Different on purpose**

- No Scope. The Java app chooses between Selected Model and All Models; a window holds one model (D-7).
- No Direction. Forward and Backward become the buttons Next and Previous, with the Mac's ⌘G and ⇧⌘G (D-12).
- Replace With is taken literally. The Java app hands it to `String.replaceAll`, where `$` and `\` have a meaning, so "$1" there gives an error. Step 8 shows the difference.
- The Java dialog's lists of earlier texts are left out.
- The Java app also finds and replaces in a view when a view is in front (`E/diagram/DiagramEditorFindReplaceProvider.java`). That is not in this spec and in no row of PLAN.md.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Edit > Find gets the Mac's usual items: Find and Replace… (⌘F), Find Next (⌘G), Find Previous (⇧⌘G).
- Find and Replace is one small window for the app that stays open beside the documents and works on the document window in front, as the Java dialog does. *Assumed:* this form, a standard utility window; the other candidate is a bar above the tree.
- In it: the text fields Find and Replace With; the checkboxes Case Sensitive, Whole Word, Include Folders and Include Relations; the buttons Previous, Next, Find All, Replace and Replace All; and a line of text that says "Not Found". Next is the default button, so Return finds the next.
- With no document window in front the buttons are greyed out.
- Accessibility: "Not Found" is announced by VoiceOver when it appears; the red of the Java app is not the only sign, the words are. Every control is reachable with Tab.

## 6. Automation

None.

## 7. File compatibility

Changes names only, through EDT-01's command. The Java app sees renamed objects and nothing else.

## 8. Localization

New strings in the String Catalog: Find and Replace, Find, Replace With, Case Sensitive, Whole Word, Include Folders, Include Relations, Previous, Next, Find All, Replace, Replace All, Not Found, and the three menu items.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`. The Java fixture `testFindReplace.archimate` is in the corpus; the Java tests also load Archisurance for some counts.

- **L1 Unit.** Carried over: all of `T/views/tree/TreeModelViewerFindReplaceProviderTests.java`, with the parts on All Models left out, and from `T/ui/findreplace/AbstractFindReplaceProviderTests.java` the tests `testCanFind`, `testCanFindAll`, `testCanReplace`, `testCanReplaceAll`, `testGetReplacedString` and `testGetSearchStringPattern`, the last as tests of what matches, not of the pattern's text. Our own: Replace on a matching and on a non-matching selection; Replace All is one undo step; a replacement with `$` and `\`; a top-level folder never matches; a filtered-out row is not found.
- **L2 Parity.** On `testFindReplace`: Replace All and undo, save: the bytes of `saved.archimate`.
- **L3 UI.** Open the window with ⌘F, find next and previous with the keyboard, replace all, undo. The window passes the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
