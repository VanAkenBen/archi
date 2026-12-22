# INS-01 Inspector: name, documentation, type fields

Milestone: M3 · Depends on: EDT-01, APP-02 · Introduces: editable main sections

## 1. Goal

The inspector that APP-02 shows read-only becomes the place to edit what is selected in the tree: its name, its documentation as Markdown text with a preview, the model's purpose, and the fields that only some types have: the access type, directed, the strength and the junction type. Every change is a command on the document's undo (EDT-01), and a change made with several objects selected goes to all of them.

## 2. Click-through test

Use copies of three corpus models from `native/Reference/corpus/`.

1. Open `Archisurance.archimate`. Select Business > Actors > "Client". In the inspector change Name to "Customer" and press Return: the tree row follows and the Edit menu says "Undo Rename".
2. Type in Documentation: `The **customer** of Archisurance.` and click in the tree. The Edit menu says "Undo Change Documentation". Switch the field to Preview: "customer" is bold. Select another element: its documentation is in Preview too. Switch back to Edit.
3. Select the model: Name, File with the path of the copy, and Purpose with "An example of a fictional Insurance company." Change the purpose and undo it.
4. Select the folder "Business": the name cannot be changed, the documentation can. Select "Actors": both can.
5. Under Relations select the Access relationship "crud": Access Type says Write. Choose Read/Write. Select an Association relationship and tick Directed. Select both relationships together: neither field shows, Name and Documentation do.
6. Select "crud" and then, with ⌘, the Access relationship "update". The field says Read/Write, the value of the first. Choose Read: both change, and one undo puts both back.
7. Open `testDeleteHandler.archimate`, select the Influence relationship between Assessment and Driver and type `++` in Strength. Open `testFindReplace.archimate`, select the junction "FindMe 8" and set Type to Or.
8. Save all three and open them in the Java app: its Properties view shows the same values. In the saved Archisurance file "crud" has `accessType="3"` and the Association has `directed="true"`.

## 3. Data model

No new type and no new field: the fields exist since MDL-01 and MDL-02, and the commands are EDT-01's `SetValueCommand` and `CompoundCommand`.

One setting, `markdownMode` (0 edit, 1 preview; default 0), with the Java app's name.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/propertysections/AbstractECorePropertySection.java`: the name and documentation controls, their commands, several objects at once.
- `E/propertysections/PropertySectionTextControl.java`: when a text becomes a command.
- `E/propertysections/AbstractNameDocumentationSection.java` with `E/propertysections/ArchimateConceptSection.java`, `E/propertysections/DiagramModelSection.java` and `E/propertysections/FolderSection.java`
- `E/propertysections/ArchimateModelSection.java`
- `E/propertysections/AccessRelationshipSection.java`, `E/propertysections/AssociationRelationshipSection.java`, `E/propertysections/InfluenceRelationshipSection.java`, `E/propertysections/JunctionTypeSection.java`
- `E/propertysections/MarkdownControl.java`
- `com.archimatetool.editor/plugin.xml`: which section is on the Main tab and for what.

**The fields, must match**

| Selected | Fields on the Main tab |
|---|---|
| The model | Name; File, read-only: the file's path, or "(not saved)"; Purpose, as Markdown |
| An element or a relationship | Name; Documentation, as Markdown |
| A folder | Name, editable only for a folder the user made; Documentation |
| A view of any kind | Name; Documentation |
| An Access relationship | also Access Type: Access, Read, Write, Read/Write, stored as 2, 1, 0 and 3. Write is the default. A stored value outside 0 to 3 shows as Write |
| An Association relationship | also Directed, a tick box, off by default |
| An Influence relationship | also Strength, any text |
| A junction | also Type: And (the default, stored as an empty value) and Or (stored as `or`) |

- Empty fields show a hint: "Add a name for this object here", "Add documentation relating to this object here", for the model "Add a name for this model here" and "Add some text describing the purpose, scope and focus of the model", for the strength "Set Strength".

**From field to command, must match**

- A text becomes a command when the field loses the keyboard, and for a one-line field also on Return, and only when it differs from the model's text (`PropertySectionTextControl.handleEvent`). A choice in a list and a tick box become a command at once.
- The text fields drop the characters EDT-01 names; Name and Strength are one line.
- The commands set one field each and are called "Rename", "Change Documentation", "Change Text" (the purpose), "Access Type", "Directed", "Strength" and "Junction Type".
- Several objects selected: a field shows when every selected object has it. That is how Eclipse's Properties view decides; Eclipse is not in this repo. The field shows the value of the first selected object. A change goes to every selected object whose value is different, as one undo step; when no object differs there is no command.
- A folder's name can be changed only when every selected folder was made by the user (`FolderSection.isNameEditable`).
- An object that was deleted while the inspector still shows it takes no command (`isAlive`).

**Markdown, must match** (`MarkdownControl`)

- Next to Documentation and Purpose sits one button that switches between the text and its rendered preview (APP-02 renders it). The mode is one setting, `markdownMode`, for every such field in every window.
- Switching to the preview takes the keyboard from the text first, so what was typed becomes a command.

**Different on purpose**

- The Java app's Properties view has tabs down its side; this is APP-02's inspector with standard controls (D-12).
- *Assumed:* the sections of the Main tab that belong to objects in a view (a note's text, a group, a plain connection, sketch objects, an image, Locked, the legend) and the view's Viewpoint are not here. They come with the specs that make those objects selectable and editable (CNV-11, CNV-13, CNV-14, SKT-01).
- The preview's menu Reload, Back and Forward belongs to the Java app's embedded browser and is not ported.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The fields are a standard form in APP-02's inspector, in the order of the table: a text field for Name and Strength with the hint as its placeholder, a text editor for Documentation and Purpose, a pop-up button for Access Type and Type, a checkbox for Directed, plain selectable text for File.
- The Edit and Preview switch is a standard segmented control above the text.
- A field that cannot be changed is disabled, not hidden.
- Undo while the cursor is in a text field first undoes the typing, as in any Mac text field; after the field gave up the keyboard it undoes the command.
- Accessibility: every control has its visible label as its accessibility label; the segmented control says which mode is on.

## 6. Automation

None.

## 7. File compatibility

Writes the attributes `name`, `accessType`, `directed`, `strength`, a junction's `type`, and the elements `documentation` and `purpose`, where and how FMT-02 writes them. A value equal to its default is not written, so choosing Write, And or an empty text again gives the file from before. Markdown is stored as the text that was typed.

## 8. Localization

New strings in the String Catalog: the labels Name, File, Purpose, Documentation, Access Type, Directed, Strength, Type; the choices Access, Read, Write, Read/Write, And, Or; "(not saved)"; the five hints; Edit and Preview; the seven command labels ("Rename" exists since EDT-01).

## 9. Tests

The Java project has no test for these sections.

- **L1 Unit.** The four access types and their stored values, and an out-of-range value; the two junction types; one command for several objects that changes only those that differ; no command for an unchanged value; the folder name rule; which fields show for each kind of selection and for mixed selections.
- **L2 Parity.** On `Archisurance`, `testDeleteHandler` and `testFindReplace`: change each field and change it back by hand, save: the bytes of `saved.archimate`. Change each field, save and read again: the value is there, and the integrity check (MDL-07) passes.
- **L3 UI.** Edit the name, the documentation and each type field; undo each; a change with two objects selected; the Preview switch. The inspector passes the accessibility audit in light and dark for each kind of selection in the table.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
