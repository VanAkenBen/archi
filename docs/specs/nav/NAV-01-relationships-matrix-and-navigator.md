# NAV-01 Relationships matrix and Navigator

Milestone: M5 · Depends on: INS-04 · Introduces: matrix window; Navigator

## 1. Goal

Two aids for finding one's way in relationships. The matrix shows which relationships ArchiMate 3.2 allows between any two types: the table behind every rule the app checks. The Navigator shows the selected element as the root of a tree that follows its relationships outward or inward, as deep as one opens it.

## 2. Click-through test

1. Help > ArchiMate Relationships. A window opens with one row and one column per type, Resource first and Relationship last, and a key of eleven letters beside it.
2. Find the row Business Actor and the column Business Role: the cell reads `fiotv`. The key says f is Flow, i Assignment, o Association, t Triggering and v Serving.
3. Switch the axis to "To ↓ From →": the cell in row Business Role, column Business Actor now reads `fiotv`. Close and reopen the window: the axis is as left. The Java app's window (Help > ArchiMate Relationships) shows the same letters in the same order of types.
4. Open `native/Reference/corpus/Archisurance.archimate`. Window > Navigator, or ⌥⌘4.
5. Select the business actor Client in the tree: the Navigator shows Client, under it its outgoing relationships, and under each relationship its target. Three levels are open.
6. Choose Up: the tree now shows the relationships that end on Client and their sources.
7. Open Layered View and select an object there: the Navigator follows. Turn Pin on and select something else: it stays.
8. Double-click a row: it becomes the root. Back and Home in the Navigator's toolbar return.
9. Select a row in the Navigator: the inspector shows that element. Drag it onto the view: it is added, as from the tree.
10. Rename Client in the tree: the Navigator's row is renamed too. Select a folder: the Navigator is empty.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `NavigatorDirection`: `down` (follow relationships from source to target) or `up`.
- One function for the rows under a concept in a direction, on the lookups of INS-04.
- One function that gives the matrix as a list of types and the letters for each pair, on the matrix of MDL-04.
- Settings: the matrix's axis.

## 4. Java reference

Checked against the baseline `04778f21a`. The matrix: `com.archimatetool.editor/src/com/archimatetool/editor/ui/dialog/RelationshipsMatrixDialog.java`, opened from `…/editor/actions/ArchiActionBarAdvisor.java`; its data from `com.archimatetool.model/src/com/archimatetool/model/util/RelationshipsMatrix.java`, `ArchimateModelUtils.java` (the order of types) and `com.archimatetool.model/model/relationships-keys.xml`. The Navigator: `com.archimatetool.editor/src/com/archimatetool/editor/views/navigator/NavigatorView.java`, `NavigatorViewer.java`, `NavigatorViewerDragHandler.java`, `messages.properties`; its key binding in `com.archimatetool.editor/plugin.xml`.

The matrix, behaviour that must match:

- **Types,** the same list for rows and columns: every element type in palette order (Strategy, Business, Application, Technology, Physical, Motivation, Implementation & Migration, Other), then Junction, then one entry "Relationship" that stands for any relationship as an end. 62 in all. Each is shown with its icon and name; "Relationship" uses the association's icon.
- **A cell** holds the letters of the relationships allowed from the "from" type to the "to" type, exactly as the matrix has them, or nothing.
- **The key:** one line per letter, "letter: relationship name", in the order of `relationships-keys.xml`: a, c, f, g, i, n, o, r, s, t, v.
- **The axis:** "From ↓ To →" (rows are the source, the default) or "To ↓ From →". The choice is remembered.
- Title "ArchiMate Relationships"; the line "These are the allowed relationships between concepts for the ArchiMate 3.2 specification."; cells can be selected, nothing can be edited; the window can be resized and starts at about 1000 by 700.

The Navigator, behaviour that must match:

- **Root.** The first selected object, when it is an element or a relationship, or a diagram object or connection that shows one. Anything else gives an empty Navigator.
- **Rows.** Under an element: its relationships, outgoing for Down and incoming for Up. Under a relationship, for Down: the relationships that start from it, then its target; for Up: the relationships that end on it, then its source. Every row can be opened again in the same way, so a loop in the model can be followed round without end; rows are made when opened.
- **Order and labels.** Rows under one parent are sorted by label with the user's language rules. The label and icon are the tree's: a relationship reads "name (source - target)".
- **Open levels.** After a new root, and after switching direction, the tree is open to three levels.
- **Following.** The Navigator takes each new selection in the tree or in a view, unless Pin is on. Its own selection does not change its root.
- **Go Into.** A double-click makes the row the root; Back and Home undo that. A new selection resets it.
- **Its selection** is what the inspector shows, several rows can be selected, and rows can be dragged onto a view like rows of the model tree (CNV-07).
- **Changes.** When a concept is added, removed or changed, the tree is refreshed and keeps its open rows. When the root is deleted the Navigator is empty.
- Down is the default. The two directions read "Show target relations" and "Show source relations" as help text.

Different on purpose:

- The Java Navigator is a tab docked under the model tree. Assumed: here it is a panel that floats above the model windows and shows the front window's selection, like an inspector panel in other Mac apps. It needs no room in the document window (D-7, D-12).
- The matrix is a normal window that stays open while one works, not a dialog with a Done button.
- The Java grid draws "From ↓ / To →" into its corner cell and keeps the row names in view. The standard table cannot do either; see section 5.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- **Matrix.** Help > ArchiMate Relationships, as in the Java app. One window for the app, not per model. A standard table: the first column is the row's type, then one column per type with the type's name as header. Beside it the key and a picker for the axis; above it the line of text. The first column's header says From or To.
- Assumed: the first column scrolls sideways with the others. To make up for it, every cell has a tooltip and an accessibility label that name both types and spell the relationships out: "Business Actor to Business Role: Flow, Assignment, Association, Triggering, Serving".
- **Navigator.** Window > Navigator with ⌥⌘4, the Java app's shortcut on a Mac. A utility panel with a standard outline, and in its toolbar Back, Home, a Down/Up picker and Pin. Its title names the model it shows. With no model window open it is empty.
- The context menu of a row has Go Into, and the commands the model tree has for the row that make sense here: Show in Inspector.
- Both are fully usable from the keyboard: arrow keys in the table and the outline, Return for Go Into.

## 6. Automation

None: the Java app has no command-line option for either.

## 7. File compatibility

None: nothing is read from or written to a model file. Dragging from the Navigator onto a view changes the model as CNV-07 does.

## 8. Localization

The two menu items, the matrix's title, its line of text, the axis names, "Relationship", the Navigator's title and toolbar items with their help text, and the spoken form of a cell. Type and relationship names are the ones the app already has. The letters are data.

## 9. Tests

- **L1 Unit.** The Java project has no tests for these two screens. Ours: the list of 62 types in order; the letters for a handful of pairs in both axis settings, among them Business Actor to Business Role (`fiotv`), Business Actor to Junction and Business Actor to Relationship (`o`); the key's order; the Navigator's rows for an element and for a relationship in both directions, their sort order, and a loop that does not hang.
- **L2 Parity.** None: nothing is written or drawn in a view. The matrix data itself is checked against the Java app in MDL-04.
- **L3 UI.** The matrix opens and the cell of step 2 reads `fiotv`; the Navigator follows a selection in the tree and stops with Pin on. The accessibility audit of the matrix window and of the Navigator panel, in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
