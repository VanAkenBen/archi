# INS-03 Specializations and images

Milestone: M3 · Depends on: INS-01 · Introduces: specialization section and manager; Image Manager

## 1. Goal

A specialization is a name the user gives to a kind of element or relationship, such as "Key Client" for a business actor, optionally with an image of its own. The model holds the list; a concept carries at most one. This spec adds the field in the inspector that sets it, the Specializations Manager that edits the model's list, and the Image Manager that picks an image from the model or from a file. Later specs use the same Image Manager for images on objects in a view (CNV-12).

## 2. Click-through test

Use copies of `Archisurance.archimate` and `model_zipped.archimate` from `native/Reference/corpus/`, and the image files in `tests/com.archimatetool.editor.tests/testdata/img/`.

1. Open Archisurance. Select Business > Actors > "Client". Specialization says "(none)". Click the button next to it: the Specializations Manager opens with an empty list.
2. Click New. A row "Specialization 1" appears, restricted to Business Actor, with its name ready to type. Call it "Key Client". Click New again and set Restricted To of the new row to Node.
3. Select "Key Client" and choose Image > Choose Image…. The Image Manager shows no images. Choose a file, `img3.png`. The manager shows the image as the row's preview. Select the Node row: Image is offered. Set its Restricted To to "Serving relation": Image is no longer offered. Click OK.
4. Back in the inspector choose "Key Client" for "Client". The Edit menu says "Undo Set Specialization". Select "Client" and the business role "Customer" together and look at the list: it holds the specializations for a business actor. Choose "(none)", then undo.
5. Open the manager again: Key Client has 1 instance and its Restricted To cannot be changed. Rename it to "VIP Client" and click OK. "Client" now carries "VIP Client". One undo brings the old name back.
6. In the manager delete "VIP Client", confirm, click OK: "Client" has no specialization. Undo: it has it again.
7. Save. `unzip -l` on the file lists `model.xml` and one file under `images/`. Open it in the Java app: its Specializations Manager shows the same two rows and the image.
8. Open `model_zipped.archimate`, open the manager, make a specialization and choose its image: the Image Manager shows the model's two images, the smaller first. Pick one. Then choose the file `img2.png`, which is the same picture as one of them. Save: the archive still holds two images.

## 3. Data model

New in `ArchimateModel`, each a `Command` of EDT-01:

- `SetProfileCommand`: gives a concept one specialization, or none.
- `AddListMemberCommand`, `RemoveListMemberCommand`: add to and remove from a list of the model, with the position for undo.
- `ChangeProfileCommand`, `DeleteProfileCommand`: for the manager, as in section 4.

Profiles, their images and the image store exist since MDL-05 and FMT-03. Nothing new is stored.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/propertysections/SpecializationSection.java`, `E/model/commands/SetProfileCommand.java`
- `E/tools/ProfilesManagerDialog.java`, `E/actions/ShowProfilesManagerHandler.java`
- `E/model/commands/AddListMemberCommand.java`, `E/model/commands/RemoveListMemberCommand.java`
- `E/propertysections/ImageManagerDialog.java`
- `E/model/impl/ArchiveManager.java`: `addImageFromFile`, `addByteContentEntry`, `getImagePaths`.
- `com.archimatetool.model/src/com/archimatetool/model/util/ArchimateModelUtils.java`: the profile lookups (MDL-05).

**The field, must match**

- It shows for an element and for a relationship. The list holds "(none)" and the model's specializations for the type of the first selected object, sorted by name. It shows the object's first specialization.
- Choosing one runs "Set Specialization": the concept's specializations are emptied and the chosen one is added; "(none)" only empties. Undo puts back what was there.
- The command does not run when: "(none)" is chosen and the concept has none; the specialization is for another type; the concept already has it. With several objects selected it runs for each object that allows it, as one undo step.
- A button beside the field opens the Specializations Manager with the selected object's type as the type for new rows.

**The Specializations Manager, must match**

- It works on a copy of the model's list, sorted by name. The columns are the type's icon, Name, Restricted To and Instances, the number of concepts that carry it, empty when none does.
- New adds a row for the default type, Business Actor when the manager was opened from the menu, with the name "Specialization" and the first number that is free for that type. Its name is ready to type.
- A name is accepted when it is not blank and no other row has the same name, without regard to case, for the same type.
- Restricted To can be changed only while nothing carries the specialization, to any element type, relationship type or junction, listed by name, and only when name and type stay unique. A relationship type or junction cannot have an image: changing to one removes the image.
- Delete asks "Are you sure you want to delete these entries?" and takes the rows off the list.
- Choose Image… opens the Image Manager and sets the picked image on every selected row that may have one; Remove Image clears it. The first selected row's image shows as a preview.
- OK makes one command, "Change Specializations". A changed row replaces the original in the model's list and in every concept that carries it. A new row is added to the model's list. A row that is gone is first taken from every concept that carries it and then from the model. Undo reverses each. Cancel changes nothing in the model.

**The Image Manager, must match**

- It shows the images that the model uses (`getImagePaths`: an image that some object or specialization points to), ordered by size in bytes, smallest first, with the current image selected. A double click or Return picks.
- It can take a file instead. The file's bytes go into the model's image store under `images/` with a new unique name and the file's extension in lower case, as FMT-03 names images. Bytes that are already in the store are not stored twice: the existing name is used. A file that is not an image is refused.
- An image that nothing points to at the next save is not written (`saveImagesToArchiveFile`). So choosing a file and then cancelling leaves no trace in the file.

**Different on purpose**

- *Assumed:* the Image Manager shows the images of this model only. The Java app also lists every other open model that has images and copies from there; with one window per model (D-7) that needs another document's data. A picture from another model can still be chosen as a file.
- A file is chosen with the system's open panel (D-11). The Java app's size slider for the thumbnails is left out.
- In the Java app the manager is a dialog over the whole app; here it is a sheet on the model's window.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Specialization is a pop-up button in the inspector, after the fields of INS-01 as on the Java app's Main tab, with a button "Manage…" beside it.
- The Specializations Manager is a sheet: a standard table whose Name is edited in the row and whose Restricted To is a pop-up button in the row; buttons New and Delete; a menu button Image with Choose Image… and Remove Image; the preview; Cancel and OK. The delete question is a standard confirmation. It also opens from Tools > Specializations Manager.
- The Image Manager is a sheet over it: a grid of the model's images, each a button with the image, a button Choose File…, Cancel and Select. Choose File… opens the standard open panel for image files.
- Accessibility: an image in the grid is named for VoiceOver by its position and size ("Image 2 of 5, 120 by 80"), since images have no names. The grid works with the arrow keys and Return.

## 6. Automation

None.

## 7. File compatibility

Writes `<profile name="…" id="…" conceptType="…" imagePath="…"/>` in the model and the `profiles` attribute on a concept, as FMT-02 does, and image files in the archive as FMT-03 does. A model that gets its first image becomes an archive at the next save; one that loses its last becomes plain XML again. No corpus model has a specialization: unless an earlier spec added one, this spec adds `specializations.archimate` (a few elements, two specializations, one with an image, one concept carrying each) to the corpus and reruns `scripts/reference.sh`.

## 8. Localization

New strings in the String Catalog: Specialization, "(none)", Manage…, Specializations Manager and its explanation "Create and Edit Specializations in '%@'.", Name, Restricted To, Instances, New, Delete, Image, Choose Image…, Remove Image, "Specialization %lld", the delete question, Choose an Image, Choose File…, Select, the VoiceOver name of an image, the command labels "Set Specialization" and "Change Specializations".

## 9. Tests

The Java project has no test for the field, the managers or their commands. The profile lookups are tested in `tests/com.archimatetool.model.tests/src/com/archimatetool/model/util/ArchimateModelUtilsTests.java` and belong to MDL-05.

- **L1 Unit.** `SetProfileCommand`: each case in which it does not run, and undo with a concept that had a specialization. The manager's command for a change, an addition and a removal together, with undo and redo, on a model where two concepts carry the changed one. The name rule and the free number for a new name. An image added twice by its bytes gets one name.
- **L2 Parity.** The new corpus model reads and saves to the bytes of `saved.archimate`. Set a specialization and undo, save: the same bytes. A model that got an image, saved and read again, passes the integrity check (MDL-07), which also checks that a specialization's type fits its concept.
- **L3 UI.** Make a specialization, give it an image from a file, set it on an element, rename it in the manager, delete it. The inspector field and both sheets pass the accessibility audit in light and dark.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
