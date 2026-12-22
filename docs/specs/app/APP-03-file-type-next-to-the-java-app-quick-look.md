# APP-03 File type next to the Java app; Quick Look

Milestone: M2 · Depends on: APP-01, EXP-02 · Introduces: the file type declaration; the Quick Look preview and thumbnails

## 1. Goal

Finder learns what a `.archimate` file is, without taking it away from the Java app. Both apps are on the same Mac and both open the same files (DESIGN.md §4). This spec finishes the type declaration that APP-01 started, so the app is offered under Open With, files have a kind, and the Java app stays what a double-click opens. It also adds two things the Java app does not have: pressing Space on a model in Finder shows its views, and Finder shows a small picture of a model in place of a plain document icon.

## 2. Click-through test

Archi 5.12.1 is installed in `/Applications` (FND-02). Run the app once from Xcode, so the system knows its file type and extensions, then quit it.

1. In Finder open `native/Reference/corpus/`. Select `Archisurance.archimate` and press Space. Quick Look shows the view "Actor Cooperation view"; scrolling goes through all 17 views, in the order of the app's sidebar.
2. Switch the Finder window to icons, at the largest size. The model's icon is a small picture of its first view. If it stays the plain document icon, run `qlmanage -r` in Terminal and look again.
3. Choose File → Get Info on the file. Kind reads "ArchiMate Model".
4. Control-click the file and choose Open With. Both Archi and Archimate are listed, Archi as the default. Double-click the file: it opens in Archi, as before this spec.
5. Choose Open With → Archimate: it opens in a window of the app. Drag the file on the app's icon in the Dock: the same.
6. Press Space on `model_zipped.archimate` (an archive with images): its two views are shown, with their pictures.
7. Press Space on `compatibility_test2.archimate`, which no app can read: Finder shows its plain preview, and nothing crashes.
8. In Terminal run `mdls -name kMDItemContentType native/Reference/corpus/Archisurance.archimate`. It prints `io.github.vanakenben.archimate.model`.
9. Turn on VoiceOver in the Quick Look window: it reads the text of the view.

## 3. Data model

None in the model. Added to the Xcode project:

- The app's `Info.plist`: one exported type and one document type (section 5).
- Two app extension targets in `native/App/Archimate.xcodeproj`: `ArchimateQuickLook` (preview) and `ArchimateThumbnail`. Both use `ArchimateIO` and `ArchimateRendering` from the package and nothing of the app.
- One function in `ArchimateRendering`, used by both: the views of a model in the order of the sidebar (APP-01), depth first through the Views folder.

## 4. Java reference

The Java Mac app's declaration is not in this repository; it is made when the product is built. It was read in the installed Archi 5.12.1, `/Applications/Archi.app/Contents/Info.plist`:

- Bundle identifier `com.archimatetool.editor`.
- One document type: extension `archimate`, name "Archi Model", icon `archi_file.icns`, role Editor, `LSHandlerRank` Owner, `LSIsAppleDefaultForType` true.
- No type identifier: it declares neither an exported nor an imported type. *Checked on this Mac:* `mdls` gives a `.archimate` file the made-up type `dyn.ah62d4rv4ge80c6xdrby042pyqy`, which conforms to `public.data` only.
- No Quick Look: Finder shows the Java app's document icon and, on Space, that icon with the file's name and size.

In this repository, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `model/IEditorModelManager.java`: the extension `.archimate`.
- `actions/OpenModelAction.java`: the open dialog offers `*.archimate`, `*.xml` and all files. The content decides, not the name.
- `OpenDocumentHandler.java`: files handed over by Finder are opened one by one.
- One extension holds two formats: plain XML, or a zip archive when the model has images (FMT-03).

**Different on purpose**

- A type identifier of our own, because a Quick Look extension and a document type on a Mac need one, and the Java app has none to share. *Assumed:* it is exported, not imported: no other app declares a type for this extension. *Assumed:* its name is `io.github.vanakenben.archimate.model`, in line with D-10: it claims nobody else's domain.
- The type conforms to `public.data` and `public.content`, not to XML or zip: one extension holds both, and conforming to XML would hand the preview to the system's text viewer.
- *Assumed:* the handler rank is Alternate, so the Java app stays the default for a double-click while it cannot yet be replaced: this app cannot save before EDT-01. The user can choose otherwise in Finder (Get Info → Open with → Change All).
- The role is Viewer. EDT-01 makes it Editor.
- Only files with the extension `.archimate` are offered. A model saved under another name, which the Java app's "all files" filter allows, has to be renamed first.
- *Assumed:* the kind reads "ArchiMate Model". The Java app's "Archi Model" names its own product.
- Quick Look is new; there is nothing to match.

## 5. UI on macOS

**Skills:** load `apple-hig` before building or reviewing this, `ios-accessibility` for step 9 of the click-through, and `ios-localization` for the kind's name. There is no SwiftUI screen in this spec: Finder and Quick Look show everything.

- **Exported type.** Identifier `io.github.vanakenben.archimate.model`; description "ArchiMate Model"; conforms to `public.data` and `public.content`; extension `archimate`.
- **Document type.** That identifier; role Viewer; rank Alternate. No document icon of our own: Finder draws the thumbnail, and where it has none the icon it used before.
- **Preview** (`ArchimateQuickLook`). A data-based preview: the extension reads the model and answers with one PDF, made by the PDF export of EXP-02. One page per view, every kind of view, in sidebar order. Each page has the size of its view's extent. A model without views gives one page with the model's name. A file that cannot be read gives no preview, and Finder falls back to its own. A model of a later version, or with unknown content (FMT-05), is shown without asking.
- **Thumbnail** (`ArchimateThumbnail`). The first view in sidebar order, drawn by `ViewRenderer` (EXP-01) to fit the size Finder asks for, centred on white. A model without views, or one that cannot be read, gives no thumbnail.
- **Sandbox** (D-11). Both extensions run in the App Sandbox, as the system requires, with read access to the one file they are given. They write nothing.
- **Accessibility.** The PDF keeps its text as text (EXP-02), so VoiceOver can read a preview. The rest is the system's Quick Look window.
- The builder's first step is to check that Quick Look calls both extensions for the exported type on macOS 27. If it does not, stop and ask.

## 6. Automation

None. `qlmanage -p <file>` and `qlmanage -t <file>` show a preview and a thumbnail from Terminal; they are the system's.

## 7. File compatibility

Reads `.archimate` files, plain and archive; writes nothing, and stores no thumbnail in the file (P3). The Java app's own registration is not touched: it keeps the extension, its rank and its icon. Removing the app removes the type again, and the files are what they were.

## 8. Localization

One string, the kind "ArchiMate Model", in the app's `InfoPlist` String Catalog. The page for a model without views shows the model's own name and no text of ours.

## 9. Tests

- L1 Unit, in the package: the views of `Archisurance` in sidebar order (17, "Actor Cooperation view" first); of `Archisurance-exchange`, which also has a sketch and a canvas view; of `compatibility_test1`, which has none.
- L1 Unit, on the code the extensions call: the preview of `Archisurance` is a PDF of 17 pages whose page sizes are the views' extents; of `model_zipped` a PDF of 2 pages; of `compatibility_test1` one page; `compatibility_test2` gives an error. The thumbnail of `Archisurance` at 512 by 512 fits in that size, keeps the first view's proportions and is not blank.
- A check on the built app: its `Info.plist` holds the exported type and the document type of section 5, and each extension's `Info.plist` names that type in `QLSupportedContentTypes`.
- L2 Parity: none new. The pages are drawn by the code EXP-01 and EXP-02 check.
- L3 UI: none. Every screen here is Finder's or Quick Look's, so there is no screen of ours for Apple's accessibility audit; step 9 of the click-through covers VoiceOver.
- L4 Performance: the preview of `large` (20 views of 100 objects) is ready in under 2 s, its thumbnail in under 200 ms, on this Mac.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
