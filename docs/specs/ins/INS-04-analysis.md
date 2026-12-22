# INS-04 Analysis

Milestone: M3 · Depends on: APP-02 · Introduces: used in views; model relations

## 1. Goal

For the selected element or relationship the inspector answers two questions a modeller asks all day: in which views is it used, and which relationships does it have. Both are lists, as on the Analysis tab of the Java app's Properties view, and both lead on: a double click on a view opens it, a double click on a relationship selects it in the tree. Nothing is edited here.

## 2. Click-through test

Open `native/Reference/corpus/Archisurance.archimate` in our app and in the Java app. In the Java app choose the Analysis tab of the Properties view.

1. Select the business process "Handle Claim". Used in Views lists Business Cooperation View, Business Process View, Layered View and Service Realisation View, in that order. Model Relations lists its four relationships, each as "name (source - target)". Both lists are the same as in the Java app.
2. Rest the pointer on a row: the tip shows the folders above it and its name, such as "Views/Business Process View".
3. Double-click "Layered View": the view opens. Double-click a relationship: the tree shows it selected, with its folder open, and the inspector now shows that relationship and its own two lists.
4. Open `testDeleteHandler.archimate` and select "Not included in a diagram" in Business. Used in Views is empty. Model Relations holds one Access relationship, in italics, because no view shows it.
5. Select two elements: the lists are those of the first.

## 3. Data model

None. The two lookups exist: the views that show a concept come from MDL-08, which knows the boxes and lines of a concept, and MDL-03's utilities; the relationships of a concept come from MDL-02.

Two settings are read, with the Java app's names: `useLabelExpressionInAnalysisTable` (default on) and `highlightUnusedElementsInModelTree` (default on). Their switches come with APP-04.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/propertysections/UsedInViewsSection.java`
- `E/propertysections/UsedInRelationshipsSection.java`
- `E/model/DiagramModelUtils.java`: `findReferencedDiagramsForArchimateConcept`, `isArchimateConceptReferencedInDiagrams`.
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java`: `getAllRelationshipsForConcept`, `getParentFolderHierarchyAsString`.
- `E/ui/ArchiLabelProvider.java`: `getLabel`, the text of a row.

**Must match**

- Both lists show for an element and for a relationship. With several objects selected they are those of the first.
- **Used in Views.** Every view that holds a box or a line for the concept, each view once. The row's text is the view's name. When `useLabelExpressionInAnalysisTable` is on and the view lies below a folder with a label expression, it is the text that expression gives (RND-12), with line breaks as spaces. The rows are sorted by their text with the system's collation.
- **Model Relations.** Every relationship that has the concept as its source or its target, each once. The row's text is the relationship's label, then " (", the source's label, " - ", the target's label and ")". A label is the name, or the type's name when the name is empty ("Access relation"). The row has the type's icon. It is italic when no view shows the relationship and `highlightUnusedElementsInModelTree` is on. The rows are sorted by their text.
- **The tip** of a row is the names of the folders above the object, from the top-level folder down, each followed by "/", and then the row's name. Longer than 120 characters, it is cut to 117 and "..." is added.
- **Double click.** On a view: the view opens and the concept's boxes or lines in it are selected. On a relationship: it is selected in the model tree and made visible there.
- Several rows of Model Relations can be selected and dragged onto a view.

**Different on purpose**

- The Java app fills the lists when the selection changes. Here they follow the model, so a relationship deleted in the tree leaves the list at once.
- The Java app has a tab named Analysis; here it is a section of APP-02's inspector (D-12).
- Opening a view means showing it in the view area, by selecting it in the sidebar (APP-01); the Java app opens a tab.
- *Assumed:* until the canvas can select (CNV-01), a double click on a view only opens it. Dragging relationships onto a view is CNV-07.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- A section Analysis in APP-02's inspector, after Properties as in the Java app's order of tabs, with two standard lists under the headings "Used in Views" and "Model Relations". An empty list shows the heading and nothing below it.
- A row has the icon APP-01 draws for a view or for the relationship's type, and its text. The tip is the standard help tag.
- A double click, or Return on a selected row, opens or selects. The same action is in the row's context menu as "Open View" and "Show in Model Tree".
- Accessibility: the lists are reachable with the keyboard; VoiceOver reads a row's text and offers the action by its name. An italic row says "not used in a view".

## 6. Automation

None.

## 7. File compatibility

Reads the model only. Nothing is written.

## 8. Localization

New strings in the String Catalog: Analysis, "Used in Views", "Model Relations", "Open View", "Show in Model Tree", "not used in a view" (shared with TRE-02 if that is built). The pattern "%1$@ (%2$@ - %3$@)" for a relationship row is one string, so a translation can reorder it.

## 9. Tests

The Java project tests the lookups (`tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/DiagramModelUtilsTests.java`: `findReferencedDiagramsForArchimateConcept`), which belong to MDL-03, and has no test for the two sections.

- **L1 Unit.** The rows of both lists for "Handle Claim" and "Customer" in `Archisurance`: content, text and order. A relationship without a name shows its type's name. A view below a folder with a label expression, with the setting on and off. A concept on no view. The tip, short and cut at 120 characters.
- **L3 UI.** Select an element and read both lists; double-click a view and a relationship and check what opened and what the tree selected. The inspector section passes the accessibility audit in light and dark, with full lists and with empty ones.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
