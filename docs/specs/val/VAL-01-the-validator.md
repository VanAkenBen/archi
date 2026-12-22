# VAL-01 The validator

Milestone: M3 · Depends on: APP-01, APP-04, MDL-07 · Introduces: validation checks; Validator panel

## 1. Goal

The validator looks at a model as an ArchiMate modeller would and lists what is wrong or doubtful: relationships the standard does not allow, junctions with mixed relationships, concepts on no view, concepts that do not fit a view's viewpoint, possible duplicates, empty views, and nesting that no relationship backs. It is the Java app's Validator with its eight checks, and it finds the same issues. It differs from the integrity check (MDL-07), which guards the file: a model with validator issues is still a sound file.

## 2. Click-through test

Open `native/Reference/corpus/testFindReplace.archimate` in our app and in the Java app. In the Java app select the model and choose Tools > Validate Model.

1. Choose Tools > Validate Model. The Validator panel opens under the view. It shows "Warnings (4 items)" with four rows "Unused Element" for "FindMe 6", "FindMe 5", "FindMe 7" and "FindMe 8", and "Advice (2 items)" with "Empty View", "'Z View' is empty", and "Visual Nesting" for "FindMe 2" inside "FindMe 1". There is no group Errors. The Java app shows the same groups and rows.
2. Select the row for "FindMe 7". Under the list the explanation reads that the element is not used in a view and may be redundant.
3. Double-click that row: the tree selects "FindMe 7". Double-click "Empty View": "Z View" opens. Double-click "Visual Nesting": the view "FindMe 10" opens.
4. Click the column Description: the rows inside each group are sorted by it; click again and the order turns round.
5. Delete "FindMe 7" in the tree (TRE-01). The panel still shows four warnings. Click Validate: three.
6. Open Settings. A page Validator has eight switches, all on. Turn off "Unused elements" and validate: the group Warnings is gone. Turn off all eight and validate: one row, "OK", "Everything is OK". Turn them on again.
7. Open `Archisurance.archimate` in both apps and validate in both: the same groups, the same counts and the same rows.

## 3. Data model

New in `ArchimateFeatures`:

- `Issue`: its kind (error, warning or advice), a name, a description, an explanation, and the object it is about (an element, a relationship, a view, or a box in a view).
- The eight checks, each a function from the model's elements, relationships or ArchiMate views to issues.
- `Validator`: takes a model and the set of checks that are on, and returns the issues grouped as errors, warnings and advice.

Eight settings, read by the app and handed to the validator, with the Java app's names and all on by default: `checkInvalidRelations`, `checkUnusedElements`, `checkUnusedRelations`, `checkEmptyViews`, `checkViewpoint`, `checkNesting`, `checkDuplicateElements`, `checkJunctions`. Nothing is stored in a model file.

## 4. Java reference

`H/` is `com.archimatetool.hammer/src/com/archimatetool/hammer/`.

- `H/validation/Validator.java`: what is collected, the order of the checks, the grouping.
- `H/validation/checkers/InvalidRelationsChecker.java`, `H/validation/checkers/UnusedElementsChecker.java`, `H/validation/checkers/UnusedRelationsChecker.java`, `H/validation/checkers/EmptyViewsChecker.java`, `H/validation/checkers/ViewpointChecker.java`, `H/validation/checkers/NestedElementsChecker.java`, `H/validation/checkers/DuplicateElementChecker.java`, `H/validation/checkers/JunctionsChecker.java`
- `H/validation/checkers/messages.properties`, `H/validation/issues/messages.properties`: the texts.
- `H/view/ValidatorView.java`, `H/view/ValidatorViewer.java`: the panel.
- `H/preferences/ValidatorPreferencePage.java`, `H/preferences/PreferenceInitializer.java`
- `com.archimatetool.hammer/plugin.xml`: where the commands sit and their shortcut.

**What is checked, must match**

- The validator collects every element, every relationship and every ArchiMate view of the model, in the order of the file. Sketch and canvas views are not validated.
- The checks run in this order, each only when its setting is on. Inside a group the issues keep this order.

| Check | Kind | Name | An issue for |
|---|---|---|---|
| Invalid relations | Error | Illegal relation | a relationship that the matrix (MDL-04) does not allow between the types of its source and target |
| Unused elements | Warning | Unused Element | an element that no view shows |
| Unused relations | Warning | Unused Relation | a relationship that no view shows |
| Empty views | Advice | Empty View | an ArchiMate view with nothing in it |
| Viewpoint | Warning | Concept in Viewpoint | a box, at any depth, whose element type the view's viewpoint does not allow. Lines are not checked |
| Nesting | Advice | Visual Nesting | a box of an element directly inside a box of another element, see below |
| Duplicates | Warning | Possible duplicate | every element that has the same type and exactly the same name as another one. Junctions never count |
| Junctions | Error | Junction relationships | a junction whose relationships, in and out, are not all of one type |

- **Nesting** (`isNestedWithoutValidRelation`). A child that is a junction is never an issue. The nesting types are composition, aggregation, assignment, realization, access and specialization. First the lines in the view between the two boxes are looked at, and it is an issue when a line's relationship is not a nesting type, when it is a specialization that points at the child, or when it is another nesting type that starts at the child. Otherwise it is an issue unless the model has a relationship of a nesting type between the two elements, in either direction.
- **Texts.** The descriptions are "{type} is not allowed between '{source}' and '{target}'", "'{name}' is not used in a View", "'{view}' is empty", "'{object}' does not belong in '{view}' ({viewpoint} Viewpoint)", "'{child}' is nested inside of '{parent}' but there is a non-nesting relationship between them or no relationship.", "The name '{name}' is used more than once for the type '{type}'." and "'{junction}' has different relationship types". A name that is empty is replaced by the type's name. Each check has an explanation of one or two sentences in `checkers/messages.properties`.
- **The result.** Up to three groups in the order Errors, Warnings, Advice, each only when it has issues, with the heading "Errors (3 items)" or "(1 item)". With no issue at all there is one row: "OK", "Everything is OK", with the explanation "No problems found."

**The panel, must match**

- Columns Type (the issue's name), Description and Object (the object's label). All groups are open. A click on a column sorts the rows inside the groups by that column, first ascending, then descending; the groups stay in their order.
- The model is validated when the panel opens and when Validate is chosen. The list does not follow the model in between.
- A double click on an issue, or Reveal Object, shows its object: an element or a relationship is selected in the model tree; a view is opened; for a box its view is opened and the box selected.
- An issue's explanation can be shown; the Java app does that in its Hints view.
- Tools > Validate Model opens the panel if needed and validates. The panel has its own Validate button, and the tree's context menu has Validate Model. The panel is shown and hidden with ⇧⌘8.
- The eight switches are on a Settings page "Validator" under "Rules to check", in this order: Empty views, Invalid relations, Invalid nested elements, Unused elements, Unused relations, Invalid elements in viewpoints, Possible duplicate elements, Relations to Junctions.

**Different on purpose**

- *Assumed:* the panel is a pane under the view area of the model's window. The Java app has a view that can be docked anywhere; a Mac window has no such thing (D-12).
- *Assumed:* the explanation shows in the panel, under the list, because the Hints panel comes only with HLP-01.
- *Assumed:* until the canvas can select (CNV-01), revealing a box only opens its view.
- The Java app validates the model of the part that was last in front; a window has one model (D-7).
- The Java texts are taken over with their HTML tags turned into plain text and their two typing errors corrected.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The panel is a standard table with three sortable columns and a row that opens and closes for each group, a Validate button above it and the explanation of the selected row below it. It can be resized against the view and closed.
- Each kind has a system symbol and its word, so the kind is never told by colour alone.
- Menus: Tools > Validate Model; View > Show Validator and Hide Validator (⇧⌘8); Validate Model in the tree's context menu; Reveal Object and Validator Settings… in a row's context menu.
- Settings gets the page Validator (the rule of APP-04) with the eight switches under "Rules to check".
- Accessibility: the table is read row by row with kind, name, description and object; Return on a row reveals its object; a group says how many issues it holds.

## 6. Automation

None. The Java command line has no option that validates, so there is nothing to take over here; what CLI-02 adds is for that spec.

## 7. File compatibility

Reads the model only. Issues are not stored anywhere.

## 8. Localization

New strings in the String Catalog: Validator, Validate Model, Validate, Reveal Object, Validator Settings…, Show Validator, Hide Validator, the column titles Type, Description and Object, Errors, Warnings, Advice, "%lld items" with its plural forms, the eight names, descriptions and explanations of section 4, the three texts of OK, "Rules to check" and the eight switch texts. The type and viewpoint names come from MDL-01 and MDL-04.

## 9. Tests

`V/` is `tests/com.archimatetool.hammer.tests/src/com/archimatetool/hammer/validation/`.

- **L1 Unit.** Carried over: `V/ValidatorTests.java` (Archisurance has 120 elements, 176 relationships and 17 ArchiMate views) and the eight checker tests `V/checkers/InvalidRelationsCheckerTests.java`, `V/checkers/UnusedElementsCheckerTests.java`, `V/checkers/UnusedRelationsCheckerTests.java`, `V/checkers/EmptyViewsCheckerTests.java`, `V/checkers/ViewpointCheckerTests.java`, `V/checkers/NestedElementsCheckerTests.java`, `V/checkers/DuplicateElementCheckerTests.java` and `V/checkers/JunctionsCheckerTests.java`. The nine test classes under `V/issues/` test getters and icons and are not carried over. Our own: the issues of step 1 for `testFindReplace`, in order; every branch of the nesting rule; a check that is off gives nothing; the OK row; the plural of the heading.
- **L2 Parity.** None: the Java app cannot write its issues to a file, so there is no reference output. Step 7 compares by eye.
- **L3 UI.** Validate `testFindReplace` and read the groups and rows; reveal an element and a view; sort by a column; turn a check off in Settings and validate. The panel and the Settings page pass the accessibility audit in light and dark.
- **L4 Performance.** Validating `large` is timed and written in the pull request. The duplicate check compares every pair of elements; if the app stalls, raise it with the owner.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
