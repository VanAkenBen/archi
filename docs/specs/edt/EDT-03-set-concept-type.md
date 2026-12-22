# EDT-03 Set Concept Type

Milestone: M3 · Depends on: TRE-01 · Introduces: Set Concept Type for elements and relationships; relationships that become invalid turned into associations

## 1. Goal

A modeller who made a business role and meant an application component does not want to delete it and lose its relationships and its boxes. Set Concept Type changes the type of an element or a relationship in place: everything that pointed at the old concept points at the new one. A relationship that the ArchiMate rules do not allow for the new type becomes an association, after a warning. It is one undoable command, built here for the tree's menu; the canvas menu (CNV-19) lists the same command.

## 2. Click-through test

Make two copies of `native/Reference/corpus/Archisurance.archimate`. Open one in our app and one in the Java app, do each step in both, and compare.

1. Right-click Business > Actors > "Customer", a business role, and choose Set Concept Type > Application > Application Component. A message says that some relationships will become invalid and will be converted to associations. Click OK.
2. "Customer" is now an application component, directly under the folder "Application", after its subfolders. Its boxes in the six views that show it have the shape of an application component, at the same place and size. Of its 17 relationships 15 are as before; the two aggregations from "Negotiation" and from "Contracting" are associations now, and their lines in the views are drawn as associations.
3. The Edit menu says "Undo Set Element Type". One ⌘Z brings everything back: the role in its old folder and position, its boxes, the two aggregations. Save: `cmp` with `native/Reference/5.12.1/Archisurance/saved.archimate` prints nothing.
4. Select the business actors "Front Office" and "Back Office" together and open Set Concept Type > Business: Business Actor is greyed out, the other types can be chosen. Choose Business Role: no message, because all their relationships stay valid; both are business roles, and one undo turns both back.
5. Under Relations select the triggering relationship from "Customer" to "Request for Insurance" and open Set Concept Type. Flow, Serving, Association and Assignment can be chosen; Triggering and the six other types are greyed out. Choose Flow: the row and its line in the view are a flow. The Edit menu says "Undo Set Relation Type".
6. Select a folder or a view: the menu has no Set Concept Type.
7. Save and open the file in the Java app: it opens without a message and shows the same types.

## 3. Data model

New in `ArchimateModel`:

- `SetConceptTypeCommandFactory`, with the Java class's name: for a set of elements and a type, or a set of relationships and a type, it gives the one compound command of section 4, or none when nothing would change. It also answers the two questions the menu asks: is this type valid for this relationship, and would this element keep only valid relationships.

The commands inside it are EDT-01's `AddListMemberCommand` and `RemoveListMemberCommand` and small commands of its own that move a relationship's end, a box's element and a line's relationship. One setting is read, `addDocumentationNoteOnRelationChange` (default off), with the Java app's name; its switch comes with APP-04. Nothing new is stored.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/model/commands/SetConceptTypeCommandFactory.java`: the commands and the two validity checks.
- `E/actions/SetConceptTypeExtensionContributionFactory.java`: the menu, what is enabled, the warning.
- `E/model/commands/AlwaysExecutingChainedCompoundCommand.java`: a compound whose members run as they are added, because each member needs the result of the one before.
- `com.archimatetool.editor/plugin.xml`: the menu sits before Rename in the tree's and in the view's context menu.
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java`: `isValidRelationship` (MDL-04's matrix) and the lists of types.

**The menu, must match**

- Set Concept Type shows when the selection holds at least one element that is not a junction, or one relationship. Junctions, folders and views in the selection are ignored.
- With elements selected it has a submenu per layer, named as the top-level folders: Strategy, Business, Application, Technology & Physical (technology, a separator, physical), Motivation, Implementation & Migration and Other (Location and Grouping). Junction is not offered. A type is enabled when at least one selected element has another type.
- With relationships selected it lists the eleven relationship types, in a submenu "Relations" when elements are selected too. A type is enabled when at least one selected relationship has another type and may have this one.
- A relationship may have a type when the matrix allows that type between its source and its target, and every relationship that ends on this relationship stays allowed (`isValidTypeForRelationship`).

**An element, must match** (`createSetElementTypeCommand`)

- Nothing happens for an element that already has the type, that is no longer in the model, or that is a junction.
- A new element of the new type is made, with a new id. It gets the old one's name and documentation and copies of its properties and features. It does not get the specialization, which belongs to the old type.
- The new element goes to the end of a folder: the old element's own folder when that lies under the top-level folder for the new type, otherwise that top-level folder itself (`getFolderForNewConcept`).
- Every relationship that had the old element as source or target gets the new one instead.
- Every box of the old element, in every view, shows the new element and takes the default figure of the new type. It keeps its place among its siblings, its bounds and its looks.
- The old element is taken out of its folder.
- Then, for every changed element, each of its relationships that the matrix no longer allows becomes an association, by the rule for a relationship below. With `addDocumentationNoteOnRelationChange` on, the documentation of such an association starts with "(Changed from <old type>)", followed by an empty line when there was documentation.
- Before any of this the menu checks the selected elements (`isValidTypeForElement`, which treats the other selected elements as already changed). If a relationship would become invalid it asks, under the title "Set Concept Type": "Some connected relationships for the chosen elements will become invalid by this operation. They will be converted to Association relationships." Cancel does nothing.
- It is one undo step, "Set Element Type", for all selected elements together. Undo restores the old elements with their ids, at their positions.

**A relationship, must match** (`createSetRelationTypeCommand`)

- Nothing happens for a relationship that already has the type, is no longer in the model, or may not have the type.
- A new relationship of the new type is made, with a new id, the old name and documentation and copies of the properties and features. It does not get the specialization, and the fields only some types have (access type, directed, strength) start at their defaults.
- It connects the same source and target and goes to the end of the old relationship's folder (the same rule as for an element; that folder lies under Relations).
- Relationships that ended on the old relationship end on the new one. Every line of the old relationship, in every view, shows the new one and keeps its place in the lists of both its ends.
- The old relationship is disconnected from its ends and taken out of its folder.
- It is one undo step, "Set Relation Type", for all selected relationships together.

**Different on purpose**

- The Java command spans several models, one command per model; one window has one model (D-7).
- *Assumed:* "the default figure of the new type" is the first figure. In the Java app it is a setting per type (`defaultFigure…`, Diagram > Default figures), which no spec built so far has.
- The old concept is gone, so afterwards nothing is selected in the tree, as in the Java app.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Set Concept Type is a submenu in the context menu of the sidebar's outline (TRE-01), before Rename, with the submenus of section 4. Each type shows its icon, as APP-01 draws it. A type that cannot be chosen is greyed out, not hidden.
- The warning is a standard alert with OK and Cancel.
- Accessibility: the submenus work with the keyboard; VoiceOver reads a type's name and whether it is dimmed.

## 6. Automation

None.

## 7. File compatibility

The file holds the new concept under a new id and no trace of the old one; every `archimateElement`, `archimateRelationship`, `source` and `target` that named the old id names the new one, as after the same command in the Java app. A command followed by its undo leaves the saved bytes unchanged. After the command the integrity check (MDL-07) passes.

## 8. Localization

New strings in the String Catalog: "Set Concept Type", "Relations", the warning, "Set Element Type", "Set Relation Type", "(Changed from %@)". The names of the layers and types come from MDL-01.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`. The Java tests work on Archisurance, which is in the corpus.

- **L1 Unit.** Carried over: all seven tests of `T/model/commands/SetConceptTypeCommandFactoryTests.java`: no command for the same type or an invalid type; "Customer" to Application Component with execute, undo and redo; the triggering relationship `95f13189` to Flow with execute, undo and redo; no second command for a change already made. The integrity check runs after each step, as in the Java tests. Our own: the two aggregations of step 2 become associations; the note in the documentation with the setting on, with and without earlier documentation; two elements changed together whose shared relationship stays valid only because both change; the folder rule for an element in a subfolder and for one in a foreign folder; which types the menu enables for the relationship of step 5.
- **L2 Parity.** For `Archisurance`: each of the two commands followed by undo, then save, gives the bytes of `saved.archimate`. After each command alone the file reads back the same and the integrity check passes.
- **L3 UI.** Change an element's type through the menu with the warning; undo; change a relationship's type. The context menu with a submenu open and the alert pass the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
