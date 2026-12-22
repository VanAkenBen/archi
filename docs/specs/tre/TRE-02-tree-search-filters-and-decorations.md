# TRE-02 Tree search, filters and decorations

Milestone: M3 · Depends on: APP-01 · Introduces: search and filters; hidden folders; decorations

## 1. Goal

In a large model the tree has to help find things. This spec adds the Java app's search to the sidebar: a text that is looked for in names, documentation and property values, and filters on type, specialization and views. It lets the user hide top-level folders. And it gives rows the Java app's marks: italic for a concept on no view, bold for a search hit, dimmed for a concept the active view's viewpoint does not allow, the image of a specialization, and the text a folder's label expression makes.

## 2. Click-through test

Open `native/Reference/corpus/Archisurance.archimate` in our app and in the Java app. In the Java app, show the search bar with the magnifier button of the Models tree.

1. Without searching: the same rows are italic in both apps. They are the concepts that are on no view.
2. Press ⌥⌘F and type "claim". After a moment the tree shows only the rows with "claim" in their name, in bold, under their folders, with every folder open. The Java app shows the same rows.
3. In the filter menu tick Business > Business Process: only business processes with "claim" are left. Clear the text: all business processes show.
4. Tick Match Regular Expression and type `^C.*t$`: the same rows as in the Java app. Type `(`: the field says the expression is not valid and no row shows.
5. Choose Reset Filters and clear the text. The tree is open and selected as it was before step 2.
6. Open `Archisurance-exchange.archimate`. Choose Properties… in the filter menu, tick "Property3" and confirm, with no search text: the business actor "Archisurance" is the only row. Tick Property Value and type "another": no row is left, because the value of Property3 does not contain it. Type "value of": the row is back.
7. Tick Show All Folders while a filter is on: folders without a hit stay in the tree.
8. Choose View > Visible Folders > Relations. The Relations folder is gone in every open window, and still gone after quitting and starting the app again. Show All brings it back.
9. In Archisurance open "Organisation Structure View" (viewpoint Organization). The application and technology elements in the tree are dimmed, as in the Java app. Open "Archimate View", which has no viewpoint: nothing is dimmed.

## 3. Data model

New in `ArchimateModel`:

- `SearchFilter`: the search text; whether it is looked for in the name, the documentation and the property values; a set of property keys; a set of concept types; a set of specializations; views only; show all folders; match case; regular expression. Functions: `isFiltering`, `matches(_:)` for one object and `isVisible(_:)` for an object with what is below it.

Settings, with the Java app's names and defaults. Read here: `highlightUnusedElementsInModelTree` (on), `viewpointsFilterModelTree` (on), `showSpecializationIconsInModelTree` (off), `treeSearchAuto` (on); their switches come with APP-04. Written here: `searchFilterName` (on), `searchFilterDocumentation`, `searchFilterPropertyValues`, `searchFilterViews`, `searchFilterShowAllFolders`, `searchFilterMatchCase`, `searchFilterUseRegex` (all off), and `modelTreeFolderHidden_<folder type>` (off) for each of the nine top-level folders. Nothing goes into a model file.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/views/tree/search/SearchFilter.java`, `E/views/tree/search/SearchWidget.java`
- `E/ui/dialog/UserPropertiesKeySelectionDialog.java`: the list of property keys to tick.
- `E/views/tree/TreeModelView.java`: `makeLocalMenuActions` (Visible Folders).
- `E/views/tree/TreeModelViewer.java`: the label provider (text, font, image, colour).
- `E/views/tree/TreeViewpointFilterProvider.java`
- `E/ui/textrender/TextRenderer.java`: `getFormatExpressionFromAncestorFolder`.

**The filter, must match** (`SearchFilter.matchesFilter`)

- Two groups, both of which an object must pass.
  - Kind, when a type, a specialization or Views is ticked: the object's type is ticked, or it has a ticked specialization (same name without regard to case, same concept type), or Views is ticked and it is a view.
  - Text, when there is a text and Name, Documentation or Property Value is ticked, or when property keys are ticked: the name matches, or the documentation matches (for the model its purpose), or a property matches.
- A property matches like this. With keys ticked, the first property of the object that has a ticked key decides: it matches when Property Value is off, or when its value matches the text. Without keys, any property value that matches the text will do. So ticked keys filter even when the text is empty.
- A text matches a string that is not empty and contains it, without regard to case unless Match Case is on. With Match Regular Expression the string must contain a match of the expression. An expression that is not valid matches nothing.
- A folder shows when something below it shows, or Show All Folders is on, or it matches itself (`isElementVisible`).
- While a filter is on, the whole tree is open and every row that itself matches is bold. When the filter ends, the tree is open as it was before and the selection is kept.
- With `treeSearchAuto` on the tree follows the text 600 ms after the last key; with it off, on Return.

**The filter menu, must match** (`SearchWidget.createToolBar`), in this order: Name, Documentation, Property Value, Properties…; Specializations as a submenu with every specialization of the model, elements before relationships, by name; one submenu each for Strategy, Business, Application, Technology & Physical, Motivation, Implementation & Migration, Other and Relations with their types to tick (MDL-03's lists; physical after technology and Junction after the Other types, each after a separator); Views; Show All Folders, Match Case, Match Regular Expression; Reset Filters.

- Properties… lists every property key in the model that is not blank, sorted without regard to case, with a tick box each, Select All and Deselect All.
- Reset Filters ticks Name, unticks Documentation, Property Value and Views, and clears the types, specializations and keys. It leaves Show All Folders, Match Case and Match Regular Expression alone.
- The seven switches of section 3 are remembered. The text, the types, the specializations and the keys are not.
- When the model's specializations change, the Specializations submenu is filled again and its ticks are cleared.

**Hidden folders, must match.** Visible Folders lists the nine top-level folders in the tree's order with a tick each, and Show All. A folder without its tick is left out of the tree. The choice is the app's, not the model's: it holds for every model and is remembered.

**Decorations, must match** (`ModelTreeViewerLabelProvider`)

- Italic: an element or relationship that no view shows, when `highlightUnusedElementsInModelTree` is on.
- Bold: a row that matches while a filter is on. Bold and italic together when both hold.
- Dimmed, when `viewpointsFilterModelTree` is on and the view in front is an ArchiMate view: an element whose type the view's viewpoint does not allow, and a relationship of which the source's or the target's type is not allowed (MDL-04). With no view open nothing is dimmed.
- Icon: an element whose specialization has an image shows that image in place of the type's icon, when `showSpecializationIconsInModelTree` is on.
- Text: an element, relationship or view below a folder with a label expression shows the text that the expression of the nearest such folder gives (RND-12), with line breaks as spaces and cut at 256 characters. An empty result leaves the normal text. The tree sorts by the text it shows.

**Different on purpose**

- The search field is always in the sidebar, as in Mac apps; the Java app shows and hides a search bar with a button (D-12).
- No Refresh in the filter menu: the tree follows the model by itself.
- Regular expressions are the system's. A pattern that only Java understands can behave differently.
- A dimmed row has the system's secondary text colour, not the Java app's fixed grey (D-12).
- Not in this spec, and in no row of PLAN.md: the Java tree's Go Into, Back and Home, its alphanumeric sorting (`treeAlphanumericSort`) and the colours a user gives to folders. Expand and Collapse are the outline's own.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The sidebar gets the standard search field. View > Filter Model Tree (⌥⌘F) puts the cursor in it. *Assumed:* this shortcut; ⌘F is Find and Replace (EDT-02), as in the Java app.
- Next to the field a standard menu button holds the filter menu of section 4, with tick marks and submenus. The type entries show the type's icon.
- Properties… is a sheet: a list of keys with tick boxes, Select All, Deselect All, Cancel and OK. INS-02 uses the same sheet; whichever of the two specs is built first builds it.
- An expression that is not valid shows "Invalid Regular Expression" under the field.
- View > Visible Folders is a submenu with the nine folders and Show All.
- Italic and bold are the row font's traits; the dimmed colour and the icon are the row's own.
- Accessibility: a mark that is only visual gets words. VoiceOver reads "not used in a view" and "not allowed in this viewpoint" after the row's name. The filter menu and the sheet work with the keyboard alone.

## 6. Automation

None.

## 7. File compatibility

Reads the model only. Filters, hidden folders and marks are never written to a file.

## 8. Localization

New strings in the String Catalog: the entries of the filter menu, "Properties…" and the sheet's texts, "Invalid Regular Expression", "Filter Model Tree", "Visible Folders", "Show All", and the two VoiceOver phrases. Folder and type names come from MDL-01.

## 9. Tests

The Java project has no test for the search filter or the tree's labels.

- **L1 Unit.** `SearchFilter` on `Archisurance` and `Archisurance-exchange`: each rule of section 4 as a test, among them: ticked keys with an empty text; the first property with a ticked key decides; an empty name never matches; a type and a text together; a specialization matched by name and type; a folder that shows because of a row three levels down; an expression that is not valid; Reset Filters. The decoration rules as functions: unused, dimmed for an element and for a relationship, the text from the nearest folder's expression.
- **L3 UI.** Type a text and count the rows; tick a type; reset; hide and show a folder; the row font of an unused concept. The sidebar with the filter menu open and the Properties… sheet pass the accessibility audit in light and dark.
- **L4 Performance.** Typing a text in `large` (2,000 elements) keeps the field responsive; the time to filter is written in the pull request.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
