# CAN-01 Editing canvas views

Milestone: M5 · Depends on: CNV-13, CNV-14 · Introduces: canvas palette and objects; blank canvas; hint and notes fields

## 1. Goal

A canvas view is a board of blocks, sticky notes and images, used for things like a Business Model Canvas or a SWOT analysis. Canvas views are read, drawn and saved since M1 and M2. This spec makes them editable on the canvas of CNV-01: a palette of their own, a new blank canvas, pictures dropped from Finder, and the fields only canvas objects have. Starting a canvas from a template and saving one as a template come with CAN-02.

## 2. Click-through test

1. Copy `native/Reference/corpus/reports-test.archimate` to a scratch folder and open the copy. Open the view New Canvas: the palette shows Block, Image, four connections and eleven coloured stickies, and no ArchiMate elements.
2. In the tree, on the Views folder choose New > Blank Canvas: an empty view "New Canvas" is added and opens.
3. Click Block in the palette and then the view: a block of 200 by 200. Click a sticky in the palette and then inside the block: a sticky of 75 by 63 appears in the block and its text is being edited. Type and click away. Move the block: the sticky moves with it.
4. Add a second block and draw an Arrow Connection from the sticky to it: an arrow, with no question about a relationship type.
5. Drag a PNG file from Finder onto the view: an image object of the picture's size appears. Save: the file is now an archive (zip) that holds the picture.
6. Select the first block and turn Locked on in the inspector: it can no longer be moved, resized, deleted or edited in place. Turn it off.
7. With the block selected, type a Hint Title and a Hint Content in the inspector. Select the sticky and type Notes.
8. Drag the view Default View from the tree onto the canvas: a view reference appears. Drag an element from the tree: it is refused.
9. Undo back to step 2 and redo everything. Save.
10. Open the saved file in the Java app: the canvas looks the same and can be edited. Select the block there: the Java Hints view shows the title and content of step 7.

## 3. Data model

None new in the model: the types are MDL-06's (canvas view, block, sticky, image, connection).

- A palette definition for canvas views, next to those of CNV-03 and SKT-01.
- `CanvasModelFactory` in `ArchimateCanvas`: makes a new block, sticky, image or connection with the defaults below.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.canvas/src/com/archimatetool/canvas/`: `CanvasEditorPalette.java`, `CanvasModelFactory.java`, `CanvasEditor.java`, `NewCanvasExtensionContributionFactory.java` (the blank canvas), `editparts/CanvasBlockEditPart.java`, `CanvasStickyEditPart.java`, `CanvasDiagramPart.java`, `policies/CanvasDNDEditPolicy.java`, `CanvasConnectionPolicy.java`, `CanvasBlockLayoutPolicy.java`, `factory/CanvasBlockUIProvider.java`, `CanvasStickyUIProvider.java`, `CanvasImageUIProvider.java`, `propertysections/HintContentSection.java`, `NotesSection.java`, `preferences/CanvasPreferencePage.java`. The metamodel is `com.archimatetool.canvas/model/canvas.ecore`.

Behaviour that must match:

- **Palette.** The tools every view has. Then Elements: Block, Image, Line Connection, Arrow Connection, Dashed Connection, Dotted Connection. Then Stickies, eleven entries named Sticky: (255, 255, 255), (255, 255, 149), (213, 255, 149), (198, 249, 198), (198, 249, 247), (198, 216, 250), (196, 196, 248), (238, 200, 251), (247, 196, 196), (248, 196, 145), (255, 160, 147). A connection tool is put away after one use.
- **New block:** 200 by 200, text aligned left, border colour `#000000`.
- **New sticky:** 75 by 63, text position centre, border colour `#C0C0C0`, the fill colour stored unless it is white.
- **New image:** 200 by 150, border colour `#000000`, no picture yet.
- **New connection:** a canvas connection with `type` 0 (line), 1 (arrow), 3 (arrow and dashed) or 5 (arrow and dotted), as in SKT-01.
- **Containers.** A block holds blocks, stickies, images and view references. A sticky and an image hold nothing. Children are not kept inside the block's edges (the Java limit exists in code and is switched off).
- **Connecting.** Any object to any other, with no rule.
- **Editing in place.** A block and a sticky edit their text (`content`) on several lines, with the editor of CNV-20. Not while locked.
- **Lock.** A block, sticky, image and connection can be locked, with the Lock command and the Locked checkbox of CNV-14: no move, resize, delete or in-place edit. A locked block still takes new children.
- **Dropping files.** Picture files (`.png`, `.bmp`, `.gif`, `.jpg`, `.jpeg`, `.tif`, `.tiff`, `.ico`, `.svg`) dropped on the view or on a block: each is added to the model's image store and becomes an image object named "Image" at the picture's own size. They are laid out in a row from the drop point with 10 between them; when the row passes 1000 from the start, the next one starts a new row below. One undo step, "Add Images". A file that cannot be read as a picture is skipped.
- **From the tree.** Only views can be dropped, as view references, laid out as in SKT-01. One undo step, "Add Elements".
- **Fields of their own.** A canvas view and a block have a hint title and a hint content in HTML, which the Hints panel (HLP-01) shows in place of the standard hint. A sticky has notes. Blocks and stickies have properties, an icon picture with a position, a border colour and a text position.
- **New blank canvas.** New > Blank Canvas is offered on the Views folder, on a sub-folder of it and on a view. The view is named "New Canvas", is added to that folder as one undo step, "New Canvas", and opens.

Different on purpose:

- A picture dragged from a web page is downloaded by the Java app from its address. Assumed: left out, because the app has no network access (D-11). A picture file dragged from Finder works.
- Assumed: the setting "Enable Canvas Modelling Toolkit", which hides the canvas commands in the Java app, is left out.
- The palette is CNV-03's native palette with other content, and the sticky entries show their colour as a swatch (D-2, D-12).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The palette of CNV-03 shows the canvas entries when the front view is a canvas. Each sticky entry's accessibility label names its colour, so the eleven are told apart without sight.
- New > Blank Canvas in the tree's context menu, next to New > ArchiMate View (TRE-01) and New > Sketch View (SKT-01).
- Inspector: a section Hint with Hint Title (one line) and Hint Content (several lines, HTML shown as text) for a canvas view and a block; Notes (several lines) for a sticky. INS-01 leaves the fields of objects in a view to the specs that make them editable; Locked, border colour, icon and text position come from CNV-11, CNV-12 and CNV-14.
- A drop from Finder shows the standard copy cursor over the view and over a block; a file type that is not accepted shows none.
- Everything else is the canvas as built in M4. ArchiMate-only commands are disabled in a canvas view, as in SKT-01.

## 6. Automation

None: the Java app has no command-line option for canvas views.

## 7. File compatibility

- Canvas objects are written into the normal model file as `canvas:CanvasModel`, `canvas:CanvasModelBlock`, `canvas:CanvasModelSticky`, `canvas:CanvasModelImage` and `canvas:CanvasModelConnection`, with `xmlns:canvas` on the root. Nothing new goes into the file, and an unchanged model saves to the same bytes (P3).
- A dropped picture goes into the model's image store (FMT-03), so the file becomes an archive, as in the Java app.
- A canvas made here opens and edits in the Java app, and the other way round.

## 8. Localization

Palette entries and their descriptions, the eleven colour names for accessibility, "Blank Canvas", "New Canvas", "Image", the Hint and Notes labels with their placeholders, and the undo names "New Canvas", "Add Images" and "Add Elements".

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.canvas.tests/src/com/archimatetool/canvas/CanvasModelFactoryTests.java` (what a new sticky, block, image and connection hold). Add: the four connection types, the sticky's stored colour for white and for a colour, the layout of several dropped pictures, a refused file type, the positions of several views dropped at once, and that an element is refused.
- **L2 Parity.** A canvas built in a test from fixed steps (one of each palette entry, a sticky in a block, two connections, a hint and notes) is saved and compared with the file the Java app saves after the same steps, made once by hand and kept as a fixture beside the test. The corpus models with canvas views (`reports-test`, `Archisurance-exchange`, the four `canvas-…` models) still save to their reference bytes after an edit and its undo.
- **L3 UI.** Steps 2 to 4 and 7 of the click-through on a test model. The accessibility audit of the window with the canvas palette shown and of the inspector's Hint and Notes fields, in the light and the dark appearance.
- **L4 Performance.** None of its own: the canvas is CNV-01's.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
