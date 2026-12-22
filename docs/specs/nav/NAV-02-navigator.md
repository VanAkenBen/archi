# NAV-02 Navigator

Milestone: M5 · Depends on: INS-04, CNV-07 · Introduces: Navigator panel

## 1. Goal

The Navigator shows the selected element as the root of a tree that follows its relationships: under the element its relationships, under each relationship the element at its other end, and so on as deep as one opens it. It answers "what does this lead to" and, turned round, "what leads to this", without drawing a view. It follows the selection in the model window and changes nothing in the model.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate`. Window > Navigator, or ⌥⌘4. A panel opens; its title names the model.
2. Select the business actor Client in the tree: the Navigator shows Client, under it its outgoing relationships, and under each relationship its target. Three levels are open. One relationship has no name and reads "Assignment relation"; under it stands Insurant.
3. Choose Up: the tree now shows the relationships that end on Client and their sources.
4. Open Layered View and select an object there: the Navigator shows that object's element. Select a connection: it shows the relationship.
5. Turn Pin on and select something else: the Navigator stays. Turn Pin off.
6. Double-click a row under the root: it becomes the root. Back returns one step, Home returns to the element that was selected.
7. Select a row in the Navigator: the inspector shows that element. Drag the row onto the open view: the element is added, as from the tree.
8. Rename Client in the tree: the Navigator's row is renamed and its open rows stay open. Select a folder: the Navigator is empty.
9. Open a second model: the Navigator shows the selection of whichever model window is in front.
10. In the Java app (Window > Navigator) select the same element: the same rows in the same order.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `NavigatorDirection`: `down` (follow relationships from source to target) or `up`.
- One function for the rows under a concept in a direction, on the lookups of INS-04. Rows are made when their parent is opened.
- No setting is stored: direction and Pin start as Down and off, as in the Java app.

## 4. Java reference

Checked against the baseline `04778f21a`: `com.archimatetool.editor/src/com/archimatetool/editor/views/navigator/NavigatorView.java`, `NavigatorViewer.java` (the rows), `NavigatorViewerDragHandler.java`, `messages.properties`; the command, menu entry and key binding in `com.archimatetool.editor/plugin.xml`. Going into a row uses Eclipse's `DrillDownAdapter`, which is not in this repository.

Behaviour that must match:

- **Root.** The first selected object, when it is an element or a relationship, or a diagram object or connection that shows one. Anything else gives an empty Navigator.
- **Rows.** Under an element: its relationships, outgoing for Down and incoming for Up. Under a relationship, for Down: the relationships that start from it, then its target; for Up: the relationships that end on it, then its source. Every row can be opened again in the same way, so a loop in the model can be followed round without end.
- **Order and labels.** Rows under one parent are sorted by label with the user's language rules. The label is the object's name with line breaks turned into single spaces, or the default name of its type when it has none ("Assignment relation"). The "(source - target)" that the model tree adds to a relationship is not added here. The icon is the type's.
- **Open levels.** After a new root, and after switching direction, the tree is open to three levels.
- **Following.** The Navigator takes each new selection in the tree or in a view, unless Pin is on. Its own selection does not change its root.
- **Go Into.** A double-click on a row, or Go Into, makes it the root; the root itself cannot be gone into. Back returns one step and Home to the first root. A new selection from outside clears the steps.
- **Its selection** is what the inspector shows. Several rows can be selected. Rows can be dragged onto a view like rows of the model tree (CNV-07).
- **Changes.** When a concept is added, removed or changed, the tree is refreshed and keeps its open rows. When the root is deleted the Navigator is empty. Undo and Redo of the model stay available while the Navigator has the keyboard.
- **Controls.** Back, Home and Go Into; Down ("Show target relations") and Up ("Show source relations"), of which one is on, Down at first; "Pin to selection" ("Pins the content to the current selection").
- **Where.** Window > Navigator, with ⌥⌘4 on a Mac.

Different on purpose:

- The Java Navigator is a tab docked under the model tree. Assumed: here it is a panel that floats above the model windows and shows the front window's selection, like an inspector panel in other Mac apps. It needs no room in the document window (D-7, D-12).
- With one window per model (D-7) there are several selections in the app. The Navigator shows the front model window's, and its title says which model that is.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Window > Navigator with ⌥⌘4, the Java app's shortcut on a Mac. Choosing it again closes the panel.
- A utility panel with a standard outline. In its toolbar: Back, Home, a picker with Down and Up, and Pin as a toggle. Each has its Java help text as tooltip and accessibility hint.
- The panel's title is "Navigator" and the model's name. With no model window open, or a selection that is not a concept, the outline is empty and says "No element selected".
- A row's context menu has Go Into and Show in Inspector.
- Fully usable from the keyboard: the arrow keys move and open rows, Return goes into the selected row.
- Dragging a row out uses the same pasteboard type as the model tree, so everything that accepts a drop from the tree accepts one from here.

## 6. Automation

None: the Java app has no command-line option for the Navigator.

## 7. File compatibility

None: nothing is read from or written to a model file. Dragging from the Navigator onto a view changes the model as CNV-07 does, as one undo step of the model.

## 8. Localization

The menu item, the panel's title, the toolbar items with their help texts, the context menu items and the empty state. Labels of rows come from the model.

## 9. Tests

- **L1 Unit.** The Java project has no test for the Navigator. Ours: the rows under an element and under a relationship in both directions; a relationship that ends on a relationship; the sort order; a loop in the model opened five levels deep without hanging; the root for a diagram object and for a connection; no root for a folder or a view.
- **L2 Parity.** None: nothing is written or drawn in a view.
- **L3 UI.** The Navigator follows a selection in the tree, shows three open levels, switches with Up, stops following with Pin on, and goes into a row and back. The accessibility audit of the panel in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
