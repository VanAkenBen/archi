# APP-05 Export As Image and Copy As Image

Milestone: M2 · Depends on: APP-01, EXP-02 · Introduces: Export As Image for the view in front, with the save panel, the formats and the scale; Copy As Image

## 1. Goal

The view in front of the document window can be saved as a picture and copied as a picture, as in the Java app. Export As Image writes a PNG, a PDF or an SVG file where the user says; Copy As Image puts the picture on the clipboard, ready to paste into a document or a mail. Both make the picture from the whole view with the code of EXP-01 and EXP-02, whatever part of it the window shows. They are the first two commands of the app that give something to another app.

## 2. Click-through test

1. Run the app, open `native/Reference/corpus/Archisurance.archimate` and select Views → "Layered View". Zoom in to 200 % and scroll to a corner.
2. Choose File → Export → View As Image. A save panel opens as a sheet, with the name "Layered View", a Format pop-up on PNG and a Scale field at 100 %.
3. Save on the Desktop. The picture is the whole view, 1460 by 2480 pixels, not the part the window showed.
4. In the Java app open the same view and choose File → Export → View As Image, PNG Image, scale 100. The two pictures have the same size and the same boxes and lines; the text differs (D-12).
5. Export again with the scale at 50 %: 730 by 1240 pixels.
6. Export again and choose PDF in the Format pop-up: the Scale field goes away and the name ends in `.pdf`. Then SVG. Open the two in Preview and Safari: the same picture, sharp at any size.
7. Save under a name that exists: the panel asks before it replaces the file.
8. Open the panel once more: Format and Scale are as they were left.
9. Choose Edit → Copy As Image (Shift-Command-C). In Preview choose File → New from Clipboard: the same picture as the PNG of step 3.
10. Open `native/Reference/corpus/reports-test.archimate`, select the sketch view "New Sketch", which lies on brown paper, and export it as PNG: the picture has a white ground, in both apps.
11. Select an element, so that the view stays but the focus is in the sidebar: both commands still work. Open a model and select no view: both are dimmed.
12. With VoiceOver on, open the panel: the Scale field is read with its name, its value and "percent".

## 3. Data model

- `ImageExportFormat` (app): PNG, PDF or SVG, with its file type and its name in the panel.
- Kept in the app's settings, not in a model file: the format and the scale used last.
- One function (package, no UI) that turns a view's name into a file name.

Nothing is added to the model.

## 4. Java reference

What is carried over is where the two commands are and what they give (D-12). Under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/actions/ExportAsImageAction.java`, `diagram/wizard/ExportAsImageWizard.java`, `diagram/wizard/ExportAsImagePage.java`: Export As Image and its dialog.
- `diagram/ImageExportProvider.java`, `diagram/ImageExportProviderManager.java`: the bitmap formats, the scale, the list of formats.
- `diagram/actions/ExportAsImageToClipboardAction.java`, `ui/ClipboardImageTransfer.java`: Copy As Image.
- `diagram/AbstractDiagramEditorActionBarContributor.java`, `diagram/AbstractDiagramEditorContextMenuProvider.java`: the menus.
- `com.archimatetool.editor/plugin.xml` and `com.archimatetool.export.svg/plugin.xml`: the formats and the shortcut.

**Export As Image**

- File → Export → "View As Image...", and the same in an Export submenu of the view's context menu. It works on the view of the editor in front.
- A dialog, "Export the View as an Image", with a File field, a "Choose..." button, a Format list, a Settings box and a Save button.
- The file starts as the view's name, or "Image" when the name is blank, in the folder used last, else the home folder.
- Formats, sorted by name: BMP Image, JPEG Image, PDF Image, PNG Image, SVG Image. The first time the first one is chosen, later the one used last. Choosing a format changes the file's extension.
- The bitmap formats have one setting, "Scale (25-400%)", 100 at first and remembered. SVG and PDF have their own settings (EXP-02).
- The picture is made from a fresh drawing of the whole view at 100 %, not from what the editor shows.
- Its size: the view's extent with a margin of 10 pixels on every side, times the scale, times the screen's factor, which is 2 on this Mac. The Java test `ImageExportProviderTests` draws a box of 128 by 52 and expects 148 by 72 at 100 % and 276 by 124 at 200 %, each times that factor.
- A file that exists asks: "'<file>' already exists. Are you sure you want to overwrite it?" A name that is not a valid path gives "The file name is incorrect". A failure gives "Error exporting image:" and the reason.

**Copy As Image.** Edit → "Copy As Image to Clipboard", right after Copy, with Shift-Command-C, and at the same place in the view's context menu. It puts one bitmap on the system's clipboard: the whole view at 100 % with a margin of 10, times the screen's factor. A failure gives the same error as the export.

**A sketch view.** Its paper or cork is not in either picture (EXP-01).

**Different on purpose**

- The system's save panel takes the place of the dialog: the sandbox (D-11) lets the app write only where the user saved in that panel. The panel has its own file field, its own question for a file that exists and its own memory of the last folder, so those three are not built.
- PNG, PDF and SVG only (DESIGN.md §2). The settings of the Java app's SVG and PDF export are not carried over (EXP-02).
- *Assumed:* 100 % is 2 pixels per unit on every Mac, the default of EXP-01, so one view gives one picture whatever the screen. The Java app follows the screen's factor.
- The margin is 10 units at every scale (EXP-01). At 100 % that is the Java app's margin; at another scale the Java app keeps 10 pixels, so its picture is a little smaller or larger than ours at the edges.
- *Assumed:* the first format offered is PNG. The Java app's first is BMP, which is left out.
- *Assumed:* Copy As Image keeps the Java app's shortcut, Shift-Command-C. Several Mac apps use it for Show Colors; CNV-11, which brings the colour panel, looks at it again.
- The clipboard gets a PNG, a format other Mac apps take. The Java app hands a bitmap to its toolkit, which chooses the clipboard's format.
- The two commands in the view's context menu come with that menu, in CNV-19.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog.

- **Menus.** File gets an Export submenu with "View As Image…"; later specs add their exports to it. Edit gets "Copy As Image" right under Copy, with Shift-Command-C. Both act on the view shown in the window in front, wherever the focus is, and are disabled while that window shows no view.
- **Export panel.** The system's save panel, as a sheet on the window. Its own format pop-up offers PNG, PDF and SVG and sets the extension. The name is the view's name with characters a file name cannot hold replaced, or "Image" when it is blank. Under it one accessory control, shown for PNG only: "Scale", a number field with a stepper from 25 to 400, followed by "%". A value outside the range is brought back into it. The format and the scale used last come back the next time.
- **Writing.** PNG at the scale, where 100 % is 2 pixels per unit; PDF and SVG as EXP-02 makes them. The file is written in one go, so a failure leaves no half file. A failure is a standard alert, "The picture could not be exported", with the system's reason.
- **Copy As Image.** Puts the PNG of the view at 100 % on the general pasteboard. No panel and no message; a failure gives the same alert.
- **Sandbox** (D-11). The app writes only to the place the user chose in the save panel. FND-01 gave it that right.
- **Accessibility.** The Scale field has its label and its unit, and the stepper can be worked with the arrow keys. Both commands are in the menus and have no other way in, so the keyboard reaches them.

## 6. Automation

None. Pictures from the command line are EXP-02.

## 7. File compatibility

Reads the open model; writes pictures only, to files of the user's choosing. The model file is not touched, and nothing about the export is stored in it.

## 8. Localization

Into the app's String Catalog: Export, "View As Image…", "Copy As Image", the three format names, "Scale" and its percent sign, the default name "Image", the alert and the spoken description of the Scale field.

## 9. Tests

- L1 Unit, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/ImageExportProviderTests.java`: `testPNGExport` at 100 % (a box of 128 by 52 gives 148 by 72 units, so 296 by 144 pixels); `testSavePreferences` and `testPreferencesWereLoaded` (the scale is kept and comes back). Its 200 % case is not carried over: the margin differs there on purpose. `testBMPExport` and `testJPEGExport` have no counterpart. `ImageExportProviderManagerTests.java` tests the Java app's plug-in list.
- L1 Unit, new: the file name for a view with a name, with a blank name, with a slash and with a colon in its name; the pixels per unit for 25, 100 and 400 %; a scale typed as 10 or 900 is brought to 25 or 400; the extension per format.
- L2 Parity: none new. One test checks that the bytes written for PNG, PDF and SVG are those `ViewExport` gives (EXP-01, EXP-02).
- L3 UI, on `Archisurance`: both commands are disabled with no view shown and enabled with "Layered View"; the panel opens with the name, PNG and 100; choosing PDF hides the Scale field; saving as PNG leaves a file of 1460 by 2480 pixels; Copy As Image leaves a PNG of that size on the pasteboard. On `reports-test`: the corner pixel of the exported sketch view is white.
- Apple's accessibility audit runs on the window with the save panel open, for the Scale field, in the light and in the dark appearance (CLAUDE.md). An issue the system's own panel raises may be ignored, with a comment that says so.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
