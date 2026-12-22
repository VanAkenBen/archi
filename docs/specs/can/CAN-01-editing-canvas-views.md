# CAN-01 Editing canvas views

Milestone: M5 · Depends on: CNV-13, TPL-01 · Introduces: canvas palette and objects; `.archicanvas`

## 1. Goal

A canvas view is a board of blocks, sticky notes and images, used for things like a Business Model Canvas or a SWOT analysis. Canvas views are read, drawn and saved since M1 and M2. This spec makes them editable on the canvas of CNV-01: a palette of their own, a blank canvas or one from a template, the fields only canvas objects have, and the template file `.archicanvas`, which is the Java app's.

## 2. Click-through test

1. Copy `native/Reference/corpus/reports-test.archimate` to a scratch folder and open the copy. Open the view New Canvas: the palette shows Block, Image, four connections and eleven coloured stickies.
2. In the tree, on the Views folder choose New > Canvas From Template…. The chooser shows four built-in templates with their pictures. Choose Business Model Canvas: a canvas view is added with the template's blocks, their texts and icons.
3. Click a sticky in the palette and then inside the block Key Partnerships: a sticky of 75 by 63 appears in the block and its text is being edited. Type and click away. Move the block: the sticky moves with it.
4. Drag a PNG file from Finder onto the view: an image object of the picture's size appears. Save: the file is now an archive (zip) that holds the picture.
5. Select a block and turn Locked on in the inspector: it can no longer be moved, resized, deleted or edited in place. Turn it off.
6. Select the block Key Partnerships and open the Hints panel (HLP-01): it shows the block's own hint, titled Key Partnerships. Change Hint Title in the inspector: the panel follows.
7. On the Views folder choose New > Blank Canvas: an empty view "New Canvas".
8. On the canvas of step 2 choose Save Canvas as Template… in the tree's context menu, name it and save it to the Desktop with "Add to My Templates" on. It is in the chooser of step 2 afterwards.
9. In the Java app, on a Views folder choose New > Canvas From Template…, Open…, and pick the file from the Desktop: same canvas. Open the model saved in step 4 in the Java app: the canvas views look the same and can be edited.
10. File > New > Model With Canvas…, choose SWOT: a new untitled window with the model "(new model)" and the SWOT canvas open.

## 3. Data model

None new in the model: the types are MDL-06's (canvas view, block, sticky, image, connection).

- A palette definition for canvas views, next to those of CNV-03 and SKT-01.
- `CanvasModelFactory` in `ArchimateCanvas`: makes a new block, sticky, image or connection with the defaults below.
- `CanvasTemplate` in `ArchimateIO`: TPL-01's template file with the type `canvas`. TPL-01's `TemplateManager` keeps the user's canvas templates in a second folder, `CanvasTemplates/`.
- Resources of the app: the four files of `com.archimatetool.canvas/templates/`, unchanged.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.canvas/src/com/archimatetool/canvas/`: `CanvasEditorPalette.java`, `CanvasModelFactory.java`, `CanvasEditor.java`, `NewCanvasExtensionContributionFactory.java`, `NewModelWithCanvasExtensionContributionFactory.java`, `SaveAsCanvasExtensionContributionFactory.java`, `editparts/CanvasBlockEditPart.java`, `CanvasStickyEditPart.java`, `CanvasDiagramPart.java`, `policies/CanvasDNDEditPolicy.java`, `CanvasConnectionPolicy.java`, `CanvasBlockLayoutPolicy.java`, `factory/CanvasBlockUIProvider.java`, `CanvasStickyUIProvider.java`, `CanvasImageUIProvider.java`, `propertysections/HintContentSection.java`, `NotesSection.java`, `preferences/CanvasPreferencePage.java`, `templates/model/CanvasTemplateManager.java`, `CanvasModelTemplate.java`, `templates/wizard/NewCanvasFromTemplateWizard.java`, `SaveCanvasAsTemplateWizard.java`. The metamodel is `com.archimatetool.canvas/model/canvas.ecore`.

Behaviour that must match:

- **Palette.** The tools every view has. Then Elements: Block, Image, Line Connection, Arrow Connection, Dashed Connection, Dotted Connection. Then Stickies, eleven entries named Sticky: (255, 255, 255), (255, 255, 149), (213, 255, 149), (198, 249, 198), (198, 249, 247), (198, 216, 250), (196, 196, 248), (238, 200, 251), (247, 196, 196), (248, 196, 145), (255, 160, 147).
- **New block:** 200 by 200, text aligned left, border colour `#000000`. **New sticky:** 75 by 63, text position centre, border colour `#C0C0C0`, the fill colour stored unless it is white. **New image:** 200 by 150, border colour `#000000`, no picture yet. **New connection:** a canvas connection with `type` 0, 1, 3 or 5, as in SKT-01.
- **Containers.** A block holds blocks, stickies, images and view references. A sticky and an image hold nothing. Children are not kept inside the block's edges (the Java limit exists in code and is switched off).
- **Connecting.** Any object to any other, with no rule.
- **Editing in place.** A block and a sticky edit their text (`content`) on several lines. Not while locked.
- **Lock.** A block, sticky, image and connection can be locked: no move, resize, delete or in-place edit (the lock of CNV-14).
- **Dropping files.** Picture files (`.png`, `.bmp`, `.gif`, `.jpg`, `.jpeg`, `.tif`, `.tiff`, `.ico`, `.svg`) dropped on the view or on a block: each is added to the model's image store and becomes an image object named "Image" at the picture's own size. They are laid out in a row from the drop point with 10 between them; when the row passes 1000 from the start, the next one starts a new row below. One undo step, "Add Images".
- **From the tree.** Only views can be dropped, as view references, laid out as in SKT-01.
- **Fields of their own.** A canvas view and a block have a hint title and a hint content in HTML, which the Hints panel shows in place of the standard hint. A sticky has notes. Blocks and stickies have properties, an icon picture with a position, a border colour and a text position.
- **New.** On the Views folder, a sub-folder of it or a view: New > Blank Canvas (a view named "New Canvas") and New > Canvas From Template…. In the File menu: New > Model With Canvas…. On a canvas view in the tree: Save Canvas as Template….
- **`.archicanvas`** is TPL-01's file with `type="canvas"` in the manifest and at most one thumbnail, `Thumbnails/1.png`, of the canvas. A file with another type is refused.
- **Saving a template.** `model.archimate` is a model named "Canvas Template" with only the Views folder, holding a copy of the canvas with new ids. View references in the copy, and the connections on them, are removed first: they would point nowhere. The model is an archive when the canvas has pictures. The screen asks for file, name, description, "Include thumbnail" and whether to add it to the user's collection.
- **Canvas from a template.** `model.archimate` is loaded as a model, with the repairs for old models; a model that cannot be loaded gives "Cannot open '…'. This model is incompatible." The first view of its Views folder is taken, every object in it gets a new id, the template's pictures are added to the model's image store, and the view is added to the chosen folder as one undo step, "New Canvas from Template".
- **Model with canvas.** The template's `model.archimate` becomes a new model named "(new model)" with the current version, no file and new ids; its canvas opens. The missing top-level folders are added on load, as for any model.
- **Built-in templates:** ArchiMate 3.0 Notation Overview, Business Model Canvas, Customer Journey Canvas, SWOT.

Different on purpose:

- A picture dragged from a web page is downloaded by the Java app from its address. Assumed: left out, because the app has no network access (D-11). A picture file dragged from Finder works.
- Assumed: the setting "Enable Canvas Modelling Toolkit", which hides the canvas commands in the Java app, is left out.
- The user's templates are copies in the app's own folder, without categories, as in TPL-01.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The palette of CNV-03 shows the canvas entries when the front view is a canvas. Each sticky entry's accessibility label names its colour.
- The four New and Save commands sit where the Java app has them (above). Canvas From Template… and Model With Canvas… use TPL-01's chooser with two groups, Built-in and My Templates. Save Canvas as Template… uses TPL-01's sheet with one checkbox "Include thumbnail" and no key view.
- Inspector: a section Hint with Hint Title (one line) and Hint Content (several lines, HTML as text) for a canvas view and a block; Notes (several lines) for a sticky. Assumed: these three fields were left to this spec; Locked, border colour, icon and text position come from CNV-11, CNV-12 and CNV-14.
- Everything else is the canvas as built in M4. ArchiMate-only commands are disabled in a canvas view, as in SKT-01.

## 6. Automation

None: the Java app has no command-line option for canvas views or `.archicanvas` files.

## 7. File compatibility

- Canvas objects are written into the normal model file as `canvas:CanvasModel`, `canvas:CanvasModelBlock`, `canvas:CanvasModelSticky`, `canvas:CanvasModelImage` and `canvas:CanvasModelConnection`, with `xmlns:canvas` on the root. Nothing new goes into the file, and an unchanged model saves to the same bytes (P3).
- Reads and writes `.archicanvas`. The Java app opens ours and we open the Java app's, including the four built-in ones, three of which hold an archive with pictures.
- Two of the built-in templates carry a Creative Commons Attribution-Share Alike 3.0 notice in their description. They are shipped unchanged, notice included.

## 8. Localization

Palette entries, the eleven colour names for accessibility, the four commands, "New Canvas", "(new model)", "Canvas Template", "Image", the Hint and Notes labels, the undo names and the error message.

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.canvas.tests/src/com/archimatetool/canvas/CanvasModelFactoryTests.java` (what a new sticky, block, image and connection hold). Add: the layout of dropped pictures, a refused file type, the template copy without view references, new ids on a canvas from a template, and a `.archicanvas` written and read back.
- **L2 Parity.** Each of the four built-in templates is read; its model saves to the bytes of `native/Reference/5.12.1/canvas-bmc`, `canvas-cjc`, `canvas-notation-overview` and `canvas-swot` (`saved.archimate`). A canvas built in a test from fixed steps is compared with the file the Java app saves after the same steps, made once by hand and kept as a fixture beside the test.
- **L3 UI.** Steps 2, 3 and 7 of the click-through on a test model. The accessibility audit of the window with the canvas palette shown and of the inspector's Hint section, in the light and the dark appearance.
- **L4 Performance.** None of its own.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
