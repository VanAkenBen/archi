# INS-05 The Image Manager

Milestone: M3 · Depends on: INS-03 · Introduces: Image Manager; the image of a specialization

## 1. Goal

A model can hold images: on a specialization, and later on objects in a view. The Image Manager is the one place to pick such an image, either from the images the model already uses or from a file, and it takes care that the same picture is stored only once. This spec builds it and puts it to its first use, the image of a specialization in the Specializations Manager (INS-03). CNV-12 uses the same Image Manager for images on objects in a view.

## 2. Click-through test

Use copies of `Archisurance.archimate` and `model_zipped.archimate` from `native/Reference/corpus/`, and the image files in `tests/com.archimatetool.editor.tests/testdata/img/`.

1. Open Archisurance and open the Specializations Manager. Make "Key Client" for Business Actor and a second specialization for "Serving relation" (INS-03).
2. Select "Key Client" and choose Image > Choose Image…. The Image Manager shows no images. Click Choose File… and pick `img3.png`. Back in the manager the row's preview shows the picture.
3. Select the row for "Serving relation": Image is greyed out. Select both rows: Choose Image… is greyed out, Remove Image is not.
4. Click OK and set "Key Client" on the actor "Client". Save. `unzip -l` on the file lists `model.xml` and one file under `images/`. Open the file in the Java app: its Specializations Manager shows the image.
5. Undo back past "Change Specializations" and save: the file is plain XML again, with no image in it.
6. Open the manager, choose the file `img1.png` for a new specialization and click Cancel in the manager. Save: the file holds no image.
7. Open `model_zipped.archimate` and its Specializations Manager, make a specialization and choose Image > Choose Image…: the Image Manager shows the model's two images, the smaller first. Pick one with a double click and click OK. Open the manager again, select the row and choose the file `img2.png`, which is the same picture as one of the two. Click OK and save: the archive still holds two images.
8. In the manager choose Remove Image for the row and click OK: the preview is empty and one undo brings the image back.

## 3. Data model

No new command: an image is set on a row of the Specializations Manager's copy and reaches the model through INS-03's "Change Specializations".

New in the package beside the image store of FMT-03, where that does not have them yet: adding an image from a file's bytes, which gives back the name it is stored under, and the list of image names the model uses, ordered by size.

Nothing new is stored: a specialization's image is its `imagePath`, which exists since MDL-05.

## 4. Java reference

`E/` is `com.archimatetool.editor/src/com/archimatetool/editor/`.

- `E/propertysections/ImageManagerDialog.java`: the Image Manager.
- `E/tools/ProfilesManagerDialog.java`: `chooseImage`, `clearImages`, `canHaveImage`, `updateImagePreview`.
- `E/model/IArchiveManager.java`, `E/model/impl/ArchiveManager.java`: `addImageFromFile`, `addByteContentEntry`, `getImagePaths`, `saveImagesToArchiveFile`.
- `E/model/impl/ByteArrayStorage.java`: `getKey`, the name under which given bytes are already stored.

**The Image Manager, must match**

- It shows the images that the model uses (`getImagePaths`: an image that some object or specialization points to), ordered by size in bytes, smallest first, with the current image selected. A double click or Return picks; Escape cancels.
- It can take a file instead. The Java dialog offers `png`, `jpg`, `jpeg`, `gif`, `tif`, `tiff`, `bmp`, `ico` and `svg`, or any file.
- A file's bytes go into the model's image store under `images/` with a new unique name and the file's extension in lower case, as FMT-03 names images (`addImageFromFile`). Bytes that are already in the store are not stored twice: the existing name is given back (`addByteContentEntry`). A file that is not an image is refused with a message.
- An image that nothing points to at the next save is not written (`saveImagesToArchiveFile`). So choosing a file and then cancelling leaves no trace in the file.

**The image of a specialization, must match** (`ProfilesManagerDialog`)

- The Specializations Manager has a button Image with Choose Image… and Remove Image. Choose Image… is enabled when rows are selected and every one of them may have an image; Remove Image when one of them has an image.
- A specialization may have an image unless it is for a relationship type or a junction (`canHaveImage`).
- Choose Image… opens the Image Manager with the first selected row's image selected, and sets the picked image on every selected row. Remove Image clears it on every selected row.
- The first selected row's image shows as a preview, scaled to fit a square of 100 points and centred. A double click on the preview is Choose Image….
- The model changes only with the manager's OK (INS-03). A file's bytes are put in the image store at once, when the file is picked.

**Different on purpose**

- *Assumed:* the Image Manager shows the images of this model only. The Java app also lists every other open model that has images and copies from there; with one window per model (D-7) that needs another document's data. A picture from another model can still be chosen as a file.
- A file is chosen with the system's open panel (D-11). The Java app's slider for the size of the thumbnails is left out.
- Which files count as images is what FMT-03's image store can read, not the Java dialog's list of extensions.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The Image Manager is a sheet: a grid of the model's images, each a button with the image, the picked one marked as selected; a button Choose File…; Cancel and Select. With no image in the model the grid says so in one line.
- Choose File… opens the standard open panel for image files.
- The Specializations Manager's sheet (INS-03) gets a menu button Image with Choose Image… and Remove Image, the same two items in the table's context menu, and the preview beside the table.
- Accessibility: an image in the grid is named for VoiceOver by its position and size ("Image 2 of 5, 120 by 80"), since images have no names. The grid works with the arrow keys and Return. The preview is described as "Image of Key Client", or "No image".

## 6. Automation

None.

## 7. File compatibility

Writes the `imagePath` attribute of a `<profile>` and the image files in the archive, as FMT-02 and FMT-03 do. A model that gets its first image becomes an archive at the next save; one that loses its last becomes plain XML again. The Java app shows the image in its Specializations Manager and, with its setting on, as the icon in its Models tree.

## 8. Localization

New strings in the String Catalog: Image, Choose Image…, Remove Image, Choose an Image, Choose File…, Select, the line for a model without images, the message for a file that is not an image, the VoiceOver name of an image and the two descriptions of the preview.

## 9. Tests

`T/` is `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/`.

- **L1 Unit.** Carried over, unless FMT-03 already has them: `testAddImageFromFile`, `testAddImageFromFile_Exception` and `testAddImageFromFile_WrongFileFormat` from `T/model/impl/ArchiveManagerTests.java`, with the images in `tests/com.archimatetool.editor.tests/testdata/img/` (`img1.png` and `img1-copy.png` hold the same bytes). Our own: the same bytes added twice give one name; the list of used images ordered by size; which rows may have an image; Choose Image… and Remove Image on several rows; an image picked and then cancelled is not written by a save.
- **L2 Parity.** On `model_zipped`: set an existing image on a new specialization and undo, save: the bytes of `saved.archimate`. Set it, save and read again: the archive holds the same two images and the integrity check (MDL-07) passes.
- **L3 UI.** Choose an image from the model's grid with the keyboard; remove it; undo. The Image Manager and the Specializations Manager with its preview pass the accessibility audit in light and dark. The open panel is the system's and is not driven by the test: the test hands the file in.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
