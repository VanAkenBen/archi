# INS-03 Specializations

Milestone: M3 · Depends on: INS-01 · Introduces: specialization field in the inspector; Specializations Manager

## 1. Goal

A specialization is a name the user gives to a kind of element or relationship, such as "Key Client" for a business actor. The model holds the list; a concept carries at most one. This spec adds the field in the inspector that sets a concept's specialization and the Specializations Manager that edits the model's list: new, rename, another type, delete. A specialization can also have an image; choosing one is INS-05.

## 2. Click-through test

Use a copy of `native/Reference/corpus/Archisurance.archimate`, with the Java app beside it on a second copy.

1. Select Business > Actors > "Client". Specialization says "(none)". Click Manage… next to it: the Specializations Manager opens with an empty list.
2. Click New. A row "Specialization 1" appears, restricted to Business Actor, with its name ready to type. Call it "Key Client". Click New again: "Specialization 1" again. Set its Restricted To to Node.
3. Click New a third time and try to call the row "KEY CLIENT": the name is not taken, because a business actor's specialization of that name exists. Call the Node row "key client": that is taken, the type differs. Delete the third row, confirm, and click OK.
4. Back in the inspector choose "Key Client" for "Client". The Edit menu says "Undo Set Specialization". Select "Client" and the business role "Customer" together and look at the list: it holds the specializations for a business actor. Choose "(none)", then undo.
5. Right-click the folder "Actors" and look at New (TRE-01): "Key Client" is an entry after the element types.
6. Open the manager again from Tools > Specializations Manager: Key Client has 1 instance and its Restricted To cannot be changed. Rename it to "VIP Client" and click OK. "Client" now carries "VIP Client". One undo brings the old name back.
7. In the manager delete "VIP Client", confirm and click OK: "Client" has no specialization. Undo: it has it again.
8. Save and open the file in the Java app: its Specializations Manager shows the same two rows, and "Client" carries its specialization.

## 3. Data model

New in `ArchimateModel`, each a `Command` of EDT-01:

- `SetProfileCommand`: gives a concept one specialization, or none.
- `ChangeProfileCommand`, `DeleteProfileCommand`: for the manager, as in section 4. Adding and removing in the model's list are EDT-01's `AddListMemberCommand` and `RemoveListMemberCommand`.

Profiles exist since MDL-05. Nothing new is stored.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/propertysections/SpecializationSection.java`, `E/model/commands/SetProfileCommand.java`
- `E/tools/ProfilesManagerDialog.java`, `E/actions/ShowProfilesManagerHandler.java`
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java`: the profile lookups (MDL-05).

**The field, must match**

- It shows for an element and for a relationship. The list holds "(none)" and the model's specializations for the type of the first selected object, sorted by name. It shows the object's first specialization.
- Choosing one runs "Set Specialization": the concept's specializations are emptied and the chosen one is added; "(none)" only empties. Undo puts back what was there.
- The command does not run when: "(none)" is chosen and the concept has none; the specialization is for another type; the concept already has it. With several objects selected it runs for each object that allows it, as one undo step.
- A button beside the field opens the Specializations Manager with the selected object's type as the type for new rows.

**The Specializations Manager, must match**

- It works on a copy of the model's list, sorted by name. The columns are the type's icon, Name, Restricted To and Instances, the number of concepts that carry it, empty when none does. The numbers are those of the moment the manager opens.
- New adds a row for the default type, Business Actor when the manager was opened from the menu, with the name "Specialization" and the first number that is free for that type. Its name is ready to type. A double click on the empty part of the list does the same.
- A name is accepted when it is not blank and no other row has the same name, without regard to case, for the same type. The same name with only its case changed is accepted. The field drops the characters EDT-01 names.
- Restricted To can be changed only while nothing carries the specialization, to any element type, relationship type or junction, listed by name, and only when name and type stay unique.
- A specialization for a relationship type or a junction has no image: changing Restricted To to one of these removes an image the row had.
- Delete asks "Are you sure you want to delete these entries?" and takes the rows off the list.
- OK makes one command, "Change Specializations". A changed row replaces the original in the model's list and in every concept that carries it. A new row is added to the model's list. A row that is gone is first taken from every concept that carries it and then from the model. Undo reverses each. Cancel changes nothing.
- Tools > Specializations Manager opens it for the model in front.

**Different on purpose**

- In the Java app the manager is a dialog over the whole app; here it is a sheet on the model's window (D-12).
- The manager's Image button and its preview are INS-05. Until then a specialization that came with an image from a file keeps it, untouched, through every change here except the one to a relationship type or junction.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Specialization is a pop-up button in the inspector, after the fields of INS-01 as on the Java app's Main tab, with a button "Manage…" beside it.
- The Specializations Manager is a sheet: a standard table whose Name is edited in the row and whose Restricted To is a pop-up button in the row; buttons New and Delete; Cancel and OK. The delete question is a standard confirmation. A name that is not accepted leaves the old name in the row.
- Tools > Specializations Manager opens the same sheet. The Tools menu is added by whichever of INS-02, INS-03 and VAL-01 is built first.
- Accessibility: the table works with the keyboard; VoiceOver reads a row as name, type and number of instances, and says when Restricted To cannot be changed.

## 6. Automation

None.

## 7. File compatibility

Writes `<profile name="…" id="…" conceptType="…"/>` in the model and the `profiles` attribute on a concept, as FMT-02 does; an `imagePath` that was there stays. No corpus model has a specialization: unless an earlier spec added one, this spec adds `specializations.archimate` (a few elements, two specializations, one with an image, one concept carrying each) to the corpus and reruns `scripts/reference.sh`.

## 8. Localization

New strings in the String Catalog: Specialization, "(none)", Manage…, Specializations Manager and its explanation "Create and Edit Specializations in '%@'.", Name, Restricted To, Instances, New, Delete, "Specialization %lld", the delete question, the command labels "Set Specialization" and "Change Specializations".

## 9. Tests

The Java project has no test for the field, the manager or their commands. The profile lookups are tested in `tests/com.archimatetool.model.tests/src/com/archimatetool/model/util/ArchimateModelUtilsTests.java` and belong to MDL-05.

- **L1 Unit.** `SetProfileCommand`: each case in which it does not run, and undo with a concept that had a specialization. The manager's command for a change, an addition and a removal together, with undo and redo, on a model where two concepts carry the changed one. The name rule and the free number for a new name. A change of type to a relationship removes the image path; any other change keeps it.
- **L2 Parity.** The new corpus model reads and saves to the bytes of `saved.archimate`. Set a specialization and undo, save: the same bytes. Rename a specialization, save and read again: the integrity check (MDL-07) passes, which also checks that a specialization's type fits its concept.
- **L3 UI.** Make a specialization, set it on an element, rename it in the manager, delete it. The inspector field and the sheet pass the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
