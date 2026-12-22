# INS-02 Properties and the Properties Manager

Milestone: M3 · Depends on: INS-01 · Introduces: properties table; Properties Manager

## 1. Goal

Every object in a model can carry properties: a list of names with values that the user makes up. This spec adds the table in the inspector that shows and edits them, for one object or for several at once, and the Properties Manager that renames or removes a property name everywhere in the model. Every change is a command (EDT-01), and the order of the properties in the file is the order in the table.

## 2. Click-through test

Use a copy of `native/Reference/corpus/Archisurance-exchange.archimate`, with the Java app beside it on a second copy.

1. Select Business > Actors > "Archisurance". The Properties table shows Property1, Property2 and Property3 with their values, in that order.
2. Click +. An empty row appears and its name is ready to type; the field offers the names already used in the model. Type "Owner", press Tab, type `https://www.archimatetool.com` and press Return. The row has a link that opens the page in the browser.
3. Drag Property3 to the top. Undo puts it back. Choose Sort by Name: the rows are sorted. Undo.
4. Select the actor "Archisurance" and, with ⌘, the business role "Customer". The table is empty: they have no property name in common.
5. Choose New Multiple…, tick "Property1" and "F1" and click Add Unique. The table shows F1 with an empty value and Property1 with "(multiple values)". Give Property1 the value "x": both objects have it. One undo takes it back for both.
6. Select the row F1 and click –. It is gone from both objects; one undo brings both back.
7. Choose Tools > Properties Manager. The sheet lists every property name of the model with the number of times it is used. Change "Property2" to "Prop 2", delete "P1" and click OK. Every Property2 in the model is now Prop 2, and the note and the group in "A View" lost their P1. One undo restores everything.
8. Save and open the file in the Java app: the same properties, in the same order, on the same objects.

## 3. Data model

New in `ArchimateModel`, each a `Command` of EDT-01:

- `NewPropertyCommand` (at a position, or at the end), `RemovePropertyCommand`, `MovePropertyCommand`, `SortPropertiesCommand`. Setting a name or a value is EDT-01's `SetValueCommand`.
- Functions: the property names of a model, the values used with one name, and the properties that several objects have in common.

The properties themselves exist since MDL-05. Nothing new is stored.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/propertysections/UserPropertiesSection.java`: the table, its buttons and its commands.
- `E/propertysections/UserPropertiesManagerDialog.java`: the Properties Manager.
- `E/ui/dialog/UserPropertiesKeySelectionDialog.java`: the list of names to tick, used by New Multiple.
- `E/actions/ShowPropertiesManagerHandler.java`: Tools > Properties Manager.
- `E/utils/HTMLUtils.java`: `HTML_LINK_REGEX`, what counts as a link.

**The table, must match**

- It shows for every object that has properties. In the tree these are the model, a folder, an element, a relationship and a view.
- Two columns, Name and Value, in the stored order. Names may repeat. An empty name shows as "(blank)".
- New adds a property with an empty name and value below the selected row, or at the end when no row is selected, and its name is ready to type. The command is "New Property".
- New Multiple… lists every name in the model that is not blank, sorted without regard to case. Add Selected adds each ticked name with an empty value at the end; Add Unique skips a name the object already has. One undo step, "Add Properties".
- Remove takes out the selected rows: "Remove Properties".
- A name and a value are edited in the row. The name field offers every name in the model, the value field every value used with that name, both sorted without regard to case and not more than 20,000. The commands are "Set Property Name" and "Set Property Value"; an unchanged text is no command. The fields drop the characters EDT-01 names.
- Rows are moved by dragging: "Move Properties", or "Move Property" for one row. Sorting orders the rows by name with the system's collation and changes the stored order: "Sort Properties". It is not offered when the order would not change.
- A value that contains a link (`http`, `https`, `ftp`, `ftps` or `file`, as in `HTML_LINK_REGEX`) is shown as a link, and the first link in it can be opened.

**Several objects selected, must match** (`getCommonProperties`)

- The table shows the names that every selected object has, each once. For an object that has a name twice only the first property counts.
- The value shows when it is the same in all of them, otherwise "(multiple values)". Editing starts with an empty field then.
- Changing a name or a value changes the first property with that name in every selected object; Remove removes it from every one. One undo step.
- New adds an empty property at the end of every selected object. New Multiple adds to every one, and Add Unique looks at each object on its own.
- Moving and sorting are not offered.

**The Properties Manager, must match**

- It lists every property name in the whole model, objects in views included, sorted without regard to case, with a New Name and the number of times it is used.
- Delete takes the selected names off the list. Rename lets the New Name be typed; a changed one is marked. OK can be chosen only after a change.
- OK makes one command, "Change Properties": every property whose name got a new name is renamed, and every property whose name is no longer on the list is removed. Undo puts each removed property back at its position. Cancel changes nothing.

**Different on purpose**

- Sorting is a menu item, not a click on the Name header: on a Mac a header click sorts what is shown, not what is stored (D-12).
- A link is opened from the row with one click, where the Java app wants a double-click on an icon.
- The Java app disables the table for a locked object. Only objects in a view can be locked; that comes with CNV-14.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- A section Properties in APP-02's inspector, after the fields of INS-01: a standard table with the columns Name and Value, rows that can be selected, edited in place and dragged.
- Under the table the Mac's own + and – buttons, and a menu button with New Multiple…, Sort by Name and Manage…. The same items are in the table's context menu.
- The name and value fields offer their suggestions the way a standard text field does.
- New Multiple… is the sheet with tick boxes that TRE-02 describes, with the buttons Add Selected, Add Unique and Cancel; whichever of the two specs is built first builds the sheet.
- The Properties Manager is a sheet on the document window: a table with Property, New Name and Used, the buttons Delete and Rename, Cancel and OK. It opens from Manage… and from Tools > Properties Manager. The Tools menu is added by whichever of INS-02, INS-03 and VAL-01 is built first.
- Accessibility: rows can be moved with a Move Up and Move Down action for VoiceOver and the keyboard, since dragging is not possible for everyone. A changed name in the manager is marked with words, not only with colour.

## 6. Automation

None.

## 7. File compatibility

Writes `<property key="…" value="…"/>` elements under their object, in the table's order, as FMT-02 does. An empty name or value is a default and is not written: a new property with only a name is `<property key="Owner"/>`. The Java app shows the same rows in the same order.

## 8. Localization

New strings in the String Catalog: Properties, Name, Value, New, New Multiple…, Remove, Sort by Name, Manage…, "(blank)", "(multiple values)", Add Selected, Add Unique, the sheet's titles and explanations, Properties Manager, Property, New Name, Used, Delete, Rename, the command labels of section 4, Move Up, Move Down.

## 9. Tests

The Java project has no test for the table or the manager.

- **L1 Unit.** The common properties of two and three objects, with a name twice in one object; "(multiple values)"; a change through several objects reaches the first property of each; New at a position and at the end; Add Unique; moving several rows up and down keeps their order; sorting and its undo; the manager's command with a rename and a removal together, and its undo; the names and values offered.
- **L2 Parity.** On `Archisurance-exchange` and `modelimporter-test`: move a row and undo, save: the bytes of `saved.archimate`. Move a row, save, read again: the order holds and the integrity check (MDL-07) passes.
- **L3 UI.** Add a property and type its name and value; remove it; move a row with the keyboard action; a change with two objects selected; the manager's rename and delete. The inspector section and both sheets pass the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
