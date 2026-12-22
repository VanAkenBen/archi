# CNV-17 Print

Milestone: M4 · Depends on: CNV-01 · Introduces: printing a view

## 1. Goal

A modeller prints the view in front: the whole view, not the part the window shows, on one page or spread over several. The Java app's four ways of fitting a view to paper are kept. Everything else is the system's: the print panel with its preview, paper size, orientation, page range and Save as PDF. The view is drawn on paper by the same code that draws it on screen (EXP-01) and into a PDF (EXP-02), so the print is sharp at any size. Printing changes nothing in the model.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate` and its view "Layered View". Zoom in to 200% and scroll to a corner.
2. Choose File > Print… (⌘P). The system's print panel opens as a sheet on the window. Its preview shows the whole view at actual size, spread over several pages, not the zoomed corner. No grid and no selection handles are in it.
3. In the panel's pane named after the app, set Scaling to Fit Page: the preview is one page with the whole view on it. Fit Width: the view is as wide as the page and runs over pages downward. Fit Height: as high as the page and runs over pages to the right. Tiled: actual size again.
4. Change the orientation to landscape and the paper size: the page count follows.
5. Choose PDF > Save as PDF with Fit Page and save to the Desktop. Open the PDF in Preview and zoom to 800%: lines and text stay sharp, and text can be selected.
6. In the Java app print the same view with Fit Page to a PDF. The two pages show the same content, placed at the top left of the page; labels may wrap at other places.
7. Print one page of the Tiled version on paper and measure an object: one unit of the view is one point, so an object 120 wide in the inspector measures 42.3 mm.
8. Switch the Mac to the dark appearance and open the print panel again: the preview is the same as in the light appearance, on white.
9. Do steps 2 and 3 with the keyboard only.
10. With `native/Reference/corpus/testmodel1.archimate`, view "0 Blank View": File > Print… is disabled.

## 3. Data model

None in the model. New:

- `PrintMode` (`ArchimateRendering`): tiled, fitPage, fitWidth, fitHeight.
- `PrintLayout` (`ArchimateRendering`): from the bounds of a view's content, the printable size of a page and a mode it gives the scale, the number of pages across and down, and for each page the part of the view it shows. Plain geometry, no AppKit.
- `ViewPrintView` (app): the off-screen AppKit view the print operation draws from; it asks `PrintLayout` for its pages and draws with the whole-view drawing of EXP-01. Assumed: default P6, an AppKit view drawing with Core Graphics, until FND-04 is decided.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/actions/PrintDiagramAction.java`: the command.
- `diagram/actions/PrintModeDialog.java`: the four modes.
- `diagram/util/DiagramImageFactory.java`: the off-screen viewer that is printed, and the bounds of a view's content (`getMinimumBounds`).
- `diagram/AbstractDiagramEditor.java` (`createActions`) and `diagram/AbstractDiagramEditorActionBarContributor.java` (`declareGlobalActionKeys`): Print is the File menu's own item, taken over by the view in front.
- The printing itself is GEF's `PrintGraphicalViewerOperation` and Draw2D's `PrintFigureOperation`, which are not in this repo. What is said about them below is from GEF 3.x as known, and must be checked against the Java app in click-through steps 3, 6 and 7.

Behaviour that must match:

- **What is printed.** The whole view, from a fresh off-screen copy: the editor's zoom, scroll position and selection do not matter. Only the printable layers: objects and connections, no grid, no handles, no feedback.
- **Order of the dialogs.** First a small dialog with the four modes, Tiled chosen, then the system's print dialog. Cancel in either prints nothing.
- **The job's name** is the view's name.
- **The modes** (GEF). With `content` the bounds of the view's content and `page` the printable area of the paper:
  - Tiled: scale 1. One unit of the view is one pixel of a 72 dpi screen, so one point on paper.
  - Fit Page: scale `min(page.width / content.width, page.height / content.height)`. A small view is enlarged to the page.
  - Fit Width: scale `page.width / content.width`.
  - Fit Height: scale `page.height / content.height`.
- **Pages** (GEF). The scaled content is cut into pages of the printable size, starting at the top left of the content. Pages go from left to right, then to the next row down. The content is placed at the top left of each page; nothing is centred and nothing overlaps between pages.
- **Nothing else is printed:** no header, footer, page number, title or crop marks.

Different on purpose:

- **One panel.** The four modes are a pop-up in the system's print panel, not a dialog before it (D-2, D-12), and the panel's preview shows the result before printing.
- **Drawing.** The view is drawn as vectors by the drawing code of RND-01 and EXP-01; the Java app prints through SWT. Labels use the system font and its line breaks (D-12, D-14).
- **Paper is white.** The view is printed with the colours the Java app gives its objects (D-9), on the paper's white, whatever the Mac's appearance and whatever colour the canvas has on screen.
- **An empty view** cannot be printed: the command is disabled. The Java app sends a job with no page.
- **Sandbox (D-11).** Printing goes through the system's print panel, and the app has the printing entitlement. Save as PDF uses the system's save panel.
- Assumed: Tiled is the default each time, as in the Java app; the last choice is not remembered.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the pane's control, and `ios-localization` for the strings.

- **File > Print… (⌘P).** Enabled when the window shows a view that has content. It runs the document's print operation as a sheet on the window.
- **The print panel** is the system's, with preview, printer, copies, page range, paper size, orientation and the PDF menu. One accessory pane, named after the app, holds one labelled pop-up, Scaling, with Tiled, Fit Page, Fit Width and Fit Height. Changing it updates the preview.
- No Page Setup item: paper size and orientation are in the print panel. Paper sizes follow the user's region (DESIGN §8).
- The paper size and orientation last used are the system's to remember; nothing about printing is stored in the model file.
- **Pointer path:** File > Print…, the pop-up, Print. **Keyboard path:** ⌘P, Tab to the pop-up, the arrow keys, Return to print, Esc to cancel.
- VoiceOver reads the pop-up as "Scaling" with its value. The preview is the system's.
- If the print operation fails, the system's own alert is shown; the app adds none.

## 6. Automation

None. Export to PDF from the command line is EXP-02's.

## 7. File compatibility

None: printing reads the model and writes nothing to it. The document is not marked as changed.

## 8. Localization

New strings in the String Catalog: Scaling, Tiled, Fit Page, Fit Width, Fit Height. "Print…" is the system's File menu item.

## 9. Tests

- **L1 Unit** (`ArchimateRenderingTests`, `PrintLayoutTests`): for content of 300 by 200, 1,000 by 700 and 500 by 2,000 on a page of 559 by 783, each of the four modes: the scale, the pages across and down, and the part of the view on the first and the last page; the order of pages; content whose origin is negative; content that fits exactly gives one page, not two; Fit Page enlarges a small view. No Java test exists for printing.
- **L2 Parity:** none automated: the reference output holds no printed pages. Click-through steps 6 and 7 compare with the Java app by hand.
- **L3 UI:** with `Archisurance`, "Layered View": ⌘P opens the print sheet; the Scaling pop-up is there with four items and a label; Cancel closes it and the document is unchanged. With `testmodel1`, "0 Blank View": Print… is disabled. The accessibility audit runs with the sheet open, in the light and in the dark appearance; issues that come from the system's own panel are ignored, with a comment naming each.
- **L4 Performance:** laying out and drawing the first preview page of a view of `large` (100 objects) takes under 200 ms.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
