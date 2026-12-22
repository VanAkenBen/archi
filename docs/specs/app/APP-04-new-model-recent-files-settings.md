# APP-04 New model, recent files, settings

Milestone: M3 · Depends on: EDT-01 · Introduces: new model; recent files; Settings window with the first pages

## 1. Goal

Three things a document app needs before it can be used from an empty desk. File > New makes a model with the Java app's starting content, so work can begin without a file from somewhere else. File > Open Recent brings back the files worked on before. And a Settings window holds the switches that the specs built so far read, which until now only had their defaults.

## 2. Click-through test

1. Press ⌘N. A window "Untitled" opens. The tree has the folders Strategy, Business, Application, Technology & Physical, Motivation, Implementation & Migration, Other, Relations and Views, in that order. Views holds "Default View", which is open and empty. The inspector shows the model with the name "(new model)".
2. Close the window: it closes without a question, nothing was changed.
3. Press ⌘N again. Name the model "Test", add a business actor (TRE-01) and press ⌘S. The save panel asks for a place; save as `test.archimate` on the Desktop.
4. Open `test.archimate` in the Java app: it opens without a message and shows the same folders, the actor and "Default View".
5. Close the window in our app. File > Open Recent lists `test.archimate` first; choose it and it opens. Quit and start the app again: Open Recent still lists it and opens it. Clear Menu empties the list.
6. Press ⌘,. Settings opens with one page, General, and the seven switches of section 4, set as their defaults say.
7. With a model open beside Settings, turn off "Display unused concepts in italics": the italics in the tree go at once. Turn off "Always warn when deleting objects" and delete an element that is on no view: no question. Quit and start again: both switches are still off. Turn them on again.
8. Start the Java app and look at its Preferences: nothing there changed.

## 3. Data model

New in `ArchimateModel`: a function that makes the new model of section 4.

The settings are values in the app's own defaults, inside its sandbox, under the names the Java app uses for them (`IPreferenceConstants`). No type is needed for them. Nothing of this goes into a model file.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/actions/NewArchimateModelAction.java`, `E/model/impl/EditorModelManager.java` (`createNewModel`), `com.archimatetool.model/src/com/archimatetool/model/impl/ArchimateModel.java` (`addDefaultFolders`)
- `E/actions/MRUMenuManager.java`: Open Recent.
- `E/preferences/IPreferenceConstants.java`, `E/preferences/PreferenceInitializer.java`: the names and the defaults.
- `E/preferences/GeneralPreferencePage.java`, `E/preferences/DiagramPreferencePage.java`: the pages the first switches come from.
- `E/preferences/FontsPreferencePage.java`, `E/preferences/DiagramAppearancePreferencePage.java`: the two text settings at the end of this section.

**New model, must match** (`createNewModel`)

- The model is called "(new model)". It has the nine top-level folders in the order of step 1, with those names, and in Views one ArchiMate view called "Default View". Every object has a new id (MDL-01). It has no file and no unsaved changes.
- The Java app opens the Default View and starts renaming the model in the tree. The first save asks for a file (EDT-01).
- The shortcut is ⌘N, as in the Java app.

**Recent files, must match in effect** (`MRUMenuManager`)

- A file is on the list once its model was opened or saved, the most recent first. Choosing a file opens it, or brings its window to the front when it is open. The list ends with Clear Menu and survives a restart.

**Settings, must match**

- A setting holds for the whole app, is remembered, and open windows follow a change (`TreeModelView.applicationPreferencesChanged`).
- The first page, General, has these switches. The text, the name and the default are the Java app's.

| Group | Switch | Name | Default | Read by |
|---|---|---|---|---|
| Model Tree | Display unused concepts in italics | `highlightUnusedElementsInModelTree` | on | TRE-02, INS-04 |
| Model Tree | Update search results as you type | `treeSearchAuto` | on | TRE-02 |
| Model Tree | Always warn when deleting objects | `showWarningOnDeleteFromTree` | on | TRE-01 |
| Model Tree | Show Specializations in "New" menu | `showSpecializationsInModelTreeMenu` | on | TRE-01 |
| Model Tree | Show Specialization icons in Model Tree | `showSpecializationIconsInModelTree` | off | TRE-02 |
| Model Tree | Grey out disallowed concepts in the Model Tree | `viewpointsFilterModelTree` | on | TRE-02 |
| Label Expressions | Use for View names in Analysis table | `useLabelExpressionInAnalysisTable` | on | INS-04 |

- The rule for later specs: a spec that reads a new setting adds its switch to the page where the Java app has it and makes that page if it is not there yet. A setting that an M2 spec already reads and that is missing from the table is added the same way.

**Different on purpose**

- Open Recent is the system's menu for a document app. The Java app builds its own, shows shortened paths and has a setting for its length (`mruMax`, 3 to 15); here the system decides how the list looks and how long it is.
- The Java app opens again the models that were open when it quit; here the system restores the windows, as the user's system settings say.
- A change in Settings works at once. There is no Apply and no Restore Defaults (DESIGN.md §3).
- Of the Java app's 13 pages only what a built spec reads is here. Theme, colours and the fonts of the app's own lists are the system's (D-12). The Diagram and Connections pages come with the canvas specs that read them. The System page is not ported. Of the General page these are left out: opening views on load (the system restores a window), the backup file (EDT-01), the length of the recent list, the number of child rows shown at first (a speed measure for the Java tree), and the switches for things no row of PLAN.md builds (alphanumeric sorting, the note on a changed relation type).
- New from a template and New Canvas are TPL-01 and CAN-01.
- *Assumed:* the Java app's two text settings for views are not offered. They are the font for "Diagram objects and connections" (`defaultViewFont`, Fonts page) and "Word wrap style" with Hard, Soft and Truncated (`archimateFigureWordWrapStyle`, Diagram > Appearance). D-12 and D-14 give a label without a font of its own the system font at the system's size and let the system break its lines. A font chosen here would replace exactly that, and the three wrap styles are Draw2D's, which is not ported ([text-layout.md](../../research/text-layout.md) §7 left the choice to this spec).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md). Also `building-document-based-swiftui-applications` (installed for the owner's account) for making a new document.

- File > New and File > Open Recent are the document scene's own menu items. New makes the document with the new model; its window opens with "Default View" in front.
- *Assumed:* the inspector of the new window shows the model with the cursor in Name, where the Java app starts renaming the model in the tree.
- Settings is the standard Settings window (⌘,). The page General is a grouped form with the two groups of the table and a switch per row, with the Java app's text.
- Accessibility: every switch has its text as its label; the window works with the keyboard alone.

## 6. Automation

None. `--createEmptyModel` (CLI-01) makes the Java command line's empty model, which has no name and no view; it is not this one.

## 7. File compatibility

A new model saves as plain XML with version 5.0.0 and opens in the Java app without a message. To prove that it is written exactly as the Java app writes it, one new model saved by our app is added to the corpus as `new-model.archimate` and `scripts/reference.sh` is run for it: the Java app's `saved.archimate` must have the same bytes. Settings and the recent list are never in a model file, and the Java app's own settings in `~/Library/Application Support/Archi` are neither read nor written.

## 8. Localization

New strings in the String Catalog: "(new model)", "Default View", "General", "Model Tree", "Label Expressions" and the seven switch texts. The folder names come from MDL-01; New, Open Recent, Clear Menu and Settings are the system's.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`.

- **L1 Unit.** Carried over: `createNewModel_IsValid` from `T/model/impl/EditorModelManagerTests.java`. Our own: the nine folders, their order and names; the one view and its name; all ids different; the integrity check (MDL-07) passes; the default of every setting in the table. `T/actions/MRUMenuManagerTests.java` is not carried over: the system keeps the list.
- **L2 Parity.** `new-model.archimate` in the corpus equals the Java app's `saved.archimate` for it, byte for byte, and our read and save of it gives the same bytes again.
- **L3 UI.** ⌘N shows the nine folders and an open "Default View"; save through the panel, close, and open again from Open Recent; a switch in Settings changes an open window and is still set after a restart. The Settings window passes the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
