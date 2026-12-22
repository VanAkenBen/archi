# FMT-03 Archive files and images

Milestone: M1 · Depends on: FMT-02 · Introduces: Zip library; image store; the folder layout for images

## 1. Goal

A model with images can be read and saved. The Java app saves such a model as a zip under the same `.archimate` extension, with the XML in `model.xml` and the pictures in `images/`. This spec reads that archive, keeps the bytes of the images with the model, and writes the archive back when the model uses images, or a plain file when it does not. It also covers the Java app's second layout, where the images sit in a folder beside a plain model file.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateIOTests`. It passes.
2. The parity test read and saved `model_zipped`, `canvas-bmc`, `canvas-cjc` and `canvas-notation-overview`. For each, the result is a zip whose `model.xml` is byte for byte the one inside `saved.archimate`, with the same image entries holding the same bytes. `model_zipped` has two images, `canvas-cjc` twelve.
3. The test that removes the only image from a model saved it as plain XML, not as a zip.

## 3. Data model

- `ImageStore` in `ArchimateModel`: image bytes by path (`images/_F9Ip0Jb1EeOiBL92y1mEug.jpg`). `Model` gains `images`. The path is what a diagram object's `imagePath` holds.
- `ModelFile` in `ArchimateIO`:
  - Read: takes the bytes of a file, sees whether it is an archive, and gives the model with its images and the `LoadReport` of FMT-01.
  - Write: gives the bytes to save, an archive or plain XML.
  - For the folder layout: read the images a model uses from a folder, and bring a folder in line with a model.
- A third-party package. Assumed: ZIPFoundation (`github.com/weichsel/ZIPFoundation`, MIT licence), the one the research names. It reads and writes a zip in memory, which the sandboxed app needs. `ArchimateIO` depends on it.

## 4. Java reference

- `com.archimatetool.editor/src/com/archimatetool/editor/model/IArchiveManager.java`: `FACTORY.isArchiveFile`.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/ArchiveManager.java`: loading and saving, both layouts, new image names.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/ByteArrayStorage.java`: the bytes by path.
- `com.archimatetool.model/src/com/archimatetool/model/IDiagramModelImageProvider.java`: what can have an `imagePath`.

What must match:

- **An archive** is a file that opens as a zip and has an entry named `model.xml`. Any other file is read as XML.
- **Reading an archive.** The model comes from `model.xml` (FMT-01). Every entry whose name starts with `images/` goes into the store under its entry name. Other entries are ignored.
- **The store** keeps equal bytes once: a second path with the same bytes refers to the bytes already there.
- **Paths in use** are the `imagePath` of every object that can have one: a profile, an ArchiMate object, a group, a note, an image, a view reference, a sketch sticky, a canvas block, a canvas sticky and a canvas image. Each path counts once.
- **A model has images** when at least one path in use has bytes in the store.
- **Saving.** A model that has images is saved as an archive, any other as plain XML (FMT-02), also when the file was an archive before.
- **Writing an archive.** `model.xml` first, with the bytes of FMT-02, then one entry per path in use that has bytes in the store. A path in use without bytes gets no entry and stays in the XML as it is. Bytes in the store that nothing uses are not written. Entries are deflated.
- **The folder layout.** When the folder that holds the model file also holds a folder named `.git`, the Java app does not write an archive. It writes plain XML and keeps the images in a folder `images` beside the file.
  - Saving: a file in `images` is deleted when the model no longer uses its path and the store holds that path, which shows it was one of the model's own. For each path in use, the file is written when it is not there yet.
  - Reading: for a file that is not an archive, when an `images` folder is beside it, each file in it whose path the model uses is loaded. Other files are left alone.
- **Adding an image.** When the same bytes are in the store, the answer is the path they have. Otherwise the bytes must be a picture the system can read, or the add is refused. The new path is `images/`, a new name, and the extension of the original file in lower case.
- **Adding bytes under a given path,** as when an object is pasted from another model: the same bytes give the path they already have; a free path is used as given; a path that is taken by other bytes gives a new name.
- **A new name** in the Java app is `_` and 22 characters out of A to Z, a to z, 0 to 9, `-` and `_`, made by EMF. Assumed: ours is `_` and the 22 characters of 16 random bytes in the URL-safe base64 alphabet, which has the same shape.

Different on purpose:

- **The zip is not compared byte for byte.** The Java app stamps every entry with the time of saving, so two saves of its own differ, and the compressed bytes depend on the compression library. Assumed: for an archive, "the same as the Java app" (P3) means `model.xml` first, the same entry names and the same bytes in every entry.
- **Order of the image entries.** The Java app writes them in the order a hash set happens to give. Assumed: we write them sorted by path.
- **Other entries** of an archive are not kept. The Java app drops them too, and the current one writes none.
- **The sandbox (D-11).** A document in the sandboxed app gets one file, not the folder around it, so the app can neither look for `.git` nor reach `images` beside the file. `ModelFile` therefore takes the folder from its caller. The command-line tool, which is not sandboxed, passes it (CLI-01). What the app does for a model in such a folder is left to APP-01 and EDT-01.
- Pictures are not decoded here except to check that an added one can be read, with ImageIO. Drawing them is RND-08 and RND-16.

## 5. UI on macOS

None.

## 6. Automation

None. CLI-01's `--loadModel` and `--saveModel` use this spec.

## 7. File compatibility

Reads and writes both forms of `.archimate`: plain XML and the archive. The Java app opens an archive we wrote: it needs a zip with `model.xml` and the `images/` entries, and nothing about their order or compression. An image keeps its path and its bytes, so a file that goes back and forth does not grow or change. In the folder layout only files under `images` that belong to the model are written or deleted.

## 8. Localization

Two strings in the `ArchimateIO` catalog: not a picture that can be read; the archive has no `model.xml` that can be read.

## 9. Tests

- L1 Unit, in `ArchimateIOTests`, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/`:
  - `impl/ArchiveManagerTests.java`: `testAddImageFromFile`, `testAddImageFromFile_Exception`, `testAddImageFromFile_WrongFileFormat`, `testGetImagePaths`, `testLoadImages`, `testLoadImagesFromModelFile`, `testHasImages`, `testSaveModel`, `testSaveModelAsNonArchiveFormat`. They use the pictures in `tests/com.archimatetool.editor.tests/testdata/img/`.
  - `impl/ByteArrayStorageTests.java`: equal bytes from two files are kept once.
  - `IArchiveManagerTests.java`: `testFactory_isArchiveFile`.
  - Not carried over: the tests of SWT images and of EMF's archive addresses.
- New: a path in use without bytes stays in the XML; an unused image is not written; a zip without `model.xml` is read as XML and refused as such.
- L2 Parity, against `native/Reference/5.12.1/<model>/saved.archimate` for `model_zipped`, `canvas-bmc`, `canvas-cjc`, `canvas-notation-overview`: `model.xml` byte for byte, after the id replacement of FMT-02; the same image entry names; the same bytes per entry.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
