# NAV-01 Relationships matrix

Milestone: M5 · Depends on: MDL-04, APP-01 · Introduces: matrix window

## 1. Goal

A window shows which relationships ArchiMate 3.2 allows between any two types: the table behind every rule the app checks when a relationship is made. A modeller looks up why a connection is refused, or what is possible between two elements. It shows the data of MDL-04 and belongs to no model.

## 2. Click-through test

1. Help > ArchiMate Relationships, with no model open. A window opens with one row and one column per type, Resource first and Relationship last, each with its icon, and a key of eleven letters beside the table.
2. Find the row Business Actor and the column Business Role: the cell reads `fiotv`. The key says f is Flow, i Assignment, o Association, t Triggering and v Serving.
3. Rest the pointer on that cell: the tooltip reads "Business Actor to Business Role: Flow, Assignment, Association, Triggering, Serving".
4. Switch the axis to "To ↓ From →": the cell in row Business Role, column Business Actor now reads `fiotv`. Close and reopen the window: the axis is as left.
5. Find the last row and column, Relationship: Business Actor to Relationship reads `o`, since only an association can end on a relationship.
6. Move through the cells with the arrow keys, and with VoiceOver on: each cell is read with both types and the names of the relationships.
7. The Java app's window (Help > ArchiMate Relationships) shows the same letters in the same order of types.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- One function that gives the matrix for showing: the list of 62 types in order and, for a pair and an axis, the letters. It reads the matrix of MDL-04.
- The key: the eleven letters with their relationship types, in file order.
- One setting: the axis.

## 4. Java reference

Checked against the baseline `04778f21a`: `com.archimatetool.editor/src/com/archimatetool/editor/ui/dialog/RelationshipsMatrixDialog.java`, opened from `com.archimatetool.editor/src/com/archimatetool/editor/actions/ArchiActionBarAdvisor.java`; its data from `com.archimatetool.model/src/com/archimatetool/model/util/RelationshipsMatrix.java`, `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java` (the order of types) and `com.archimatetool.model/model/relationships-keys.xml`. The grid itself is a Nebula widget, which is not in this repository.

Behaviour that must match:

- **Types,** the same list for rows and columns: every element type in palette order (Strategy, Business, Application, Technology, Physical, Motivation, Implementation & Migration, Other), then Junction, then one entry "Relationship" that stands for any relationship as an end. 62 in all. Each is shown with its icon and name; "Relationship" uses the association's icon.
- **A cell** holds the letters of the relationships allowed from the "from" type to the "to" type, exactly as the matrix has them (`getRelationKeys`), or nothing.
- **The key:** one line per letter, "letter: relationship name", in the order of `relationships-keys.xml`: a Access, c Composition, f Flow, g Aggregation, i Assignment, n Influence, o Association, r Realization, s Specialization, t Triggering, v Serving.
- **The axis:** "From ↓ To →" (rows are the source, the default) or "To ↓ From →". The choice is remembered between runs.
- **Text.** The title "ArchiMate Relationships" and the line "These are the allowed relationships between concepts for the ArchiMate 3.2 specification."
- **Use.** Cells can be selected, a click on a column's header selects the column, nothing can be edited. Columns are as wide as their content. The window can be resized and starts at about 1000 by 700.
- **Where.** Help > ArchiMate Relationships. It needs no model.

Different on purpose:

- A normal window that stays open while one works, not a dialog with a Done button (D-12).
- The Java grid draws "From ↓" and "To →" into its corner cell and keeps the row names in view while scrolling sideways. The standard table does neither; see section 5.
- Colours and fonts are the system's (D-2).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Help > ArchiMate Relationships, as in the Java app. No shortcut. One window for the app, not per model.
- Above the table the line of text. A standard table: the first column is the row's type with its icon, then one column per type with the type's name as header. The first column's header says From or To, according to the axis. Type icons are the ones the model tree shows (APP-01).
- Beside the table the key, and under it a picker for the axis with the two choices.
- Assumed: the first column scrolls sideways with the others. To make up for it, every cell has a tooltip and an accessibility label that name both types and spell the relationships out: "Business Actor to Business Role: Flow, Assignment, Association, Triggering, Serving". An empty cell says "none".
- Fully usable from the keyboard: the arrow keys move through the cells.

## 6. Automation

None: the Java app has no command-line option for the matrix.

## 7. File compatibility

None: nothing is read from or written to a model file. The data is the bundled `relationships.xml` of MDL-04.

## 8. Localization

The menu item, the window's title, its line of text, the two axis names, "From", "To", "Relationship", "none", and the spoken form of a cell. Type and relationship names are the ones the app already has. The letters are data.

## 9. Tests

- **L1 Unit.** The Java project has no test for this window. Ours: the list of 62 types in order, starting with Resource and ending with Junction and Relationship; the letters for a handful of pairs in both axis settings, among them Business Actor to Business Role (`fiotv`), Business Actor to Business Actor (`cfgostv`), Business Actor to Junction and Business Actor to Relationship (`o`); the key's order; the spoken form of a full cell and of an empty one.
- **L2 Parity.** None: nothing is written or drawn in a view. The matrix data itself is checked against the Java app in MDL-04.
- **L3 UI.** The window opens from the Help menu with no model open and the cell of step 2 reads `fiotv`; switching the axis moves that value to the mirrored cell and is kept after reopening. The accessibility audit of the window in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
