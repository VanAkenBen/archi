# EXP-01 Whole-view rendering and PNG

Milestone: M2 · Depends on: RND-11, RND-13, RND-14, RND-15, FMT-03 · Introduces: whole-view rendering; the extent of a view; PNG data; the image map; the picture and bounds parity tests for whole views

## 1. Goal

Until now each rendering spec drew its own part. This spec puts the parts together: one call draws a whole view, with every object, connection, label and legend in the Java app's order, into the drawing interface of RND-01. From that it makes a PNG picture of a view. It also brings the test that the whole milestone leans on: every view of the corpus is compared with the Java app's picture and bounds. Since D-12 the text in the two pictures differs, so the test compares everything except the text. SVG, PDF and the command-line option are EXP-02; the window is APP-01.

## 2. Click-through test

There is no window and no command-line option yet. The parity test writes our picture of every view.

1. Run `swift test --package-path native/Packages/ArchimateKit --filter WholeViewParityTests`. It passes, prints per view the share of pixels outside the text that differ from the Java picture, and writes `.derived/pictures/EXP-01/<model>/<view id>.png`.
2. Open `.derived/pictures/EXP-01/Archisurance/4165.png` next to `native/Reference/5.12.1/Archisurance/views/4165.png`. Same size in pixels. Every box, icon, colour, line, line end and line jump is at the same place. The text is in the system font and can break at other places (D-12).
3. Do the same for `4056.png` (Layered View, 37 objects) and `3641.png` (12 view references).
4. Open `.derived/pictures/EXP-01/Archisurance/4165-mask.png`. It is the Java picture with the places the test did not look at in grey, and the pixels that differ in red. The grey is where text is; the red is a few pixels on edges.
5. Open `testmodel1/17cdf396.png`, an empty view: a white picture of 200 by 200 pixels.
6. Open `reports-test/ef92f44c-4a53-42d8-86f1-02b43da4f95b.png`, a sketch view: white ground, as in the Java picture. The brown paper is not part of a picture.
7. Open `model_zipped/id-9e7f2e0dbf484497b1e0f3937033e5cb.png`: the notes show their pictures from the archive.

## 3. Data model

In `ArchimateRendering`:

- `ViewRenderer`: for a view, its extent (a rectangle in view coordinates) and a function that draws it into a `Graphics` (RND-01). One switch leaves all text out; only the parity test uses it.
- `ViewExport`: the PNG data of a view at a scale. EXP-02 adds PDF and SVG.
- A function that gives, for a view and a scale, the id and bounds of every object in picture pixels: the image map. The parity test uses it now, the HTML report later (RPT-01).

## 4. Java reference

Under `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`:

- `util/DiagramImageFactory.java`: the extent, the margin, the scale, the empty view.
- `ImageExportProvider.java`: the PNG of Export As Image.
- `figures/connections/RoundedPolylineConnection.java`: the bounds of a connection.
- `figures/IconicDelegate.java` (`updateImage`): an object's picture is read from the model's image store.
- `sketch/SketchEditor.java`: the paper of a sketch view is a layer of the editor, not of the picture.

In `com.archimatetool.reports/src/com/archimatetool/reports/html/`: `HTMLReportExporter.java` and `BoundsWithAbsolutePosition.java`, which made the reference pictures and bounds. Draw2D's `Figure.paintClientArea` was read in the compiled classes of the installed Java app.

**Order of drawing**

1. Objects, in the order of their list; each object before its children. A child is cut off at its parent's bounds.
2. Then every connection, above all objects, in the order of RND-10: its line, its line ends, its label.
3. Only what RND-15 lets through is drawn, and what it marks as ghosted is drawn so.
4. The label of an object is its label expression with the name as default (RND-12); for a note the default is its text.
5. Nothing is drawn behind the objects. A sketch view's paper or cork is not in a picture; APP-01 draws it on screen.

**Pictures on objects.** Which picture an object shows, its own or its specialization's, is RND-16's rule. This spec reads that picture from the model's image store (FMT-03), decodes it once per view and hands it to the figure, as RND-16 and RND-14 expect. A path that is not in the store, or a picture that cannot be decoded, gives no picture, as in the Java app, which logs the error and draws the object without it.

**Extent**

- The union of the bounds of the top-level objects and of every drawn connection, grown by a margin of 10 on every side.
- A connection's bounds: the box around its points, which Draw2D makes one unit wider and taller than the distance between the outermost points; grown by half its line width (rounded down); joined with the bounds of its line ends and of its label; then grown by 10 on every side, because line jumps are on (`RoundedPolylineConnection.getBounds`).
- Checked by hand on `testmodel1`, view `09cc5e51`: its one bendpoint lies at (588, 336), which gives the extent (12, 24, 587, 323) that the Java test `testGetDiagramExtents_WithConnections` expects, and with the margin the 1214 by 686 pixels of the reference picture.
- In every other picture of FND-02's corpus the objects alone set the extent: the outermost objects are 20 pixels from each edge.
- A view with nothing on it: (0, 0, 100, 100), with no margin.
- The extent's corner can be negative. The picture starts at that corner.

**PNG.** `width = (int)(extent.width * scale)`, likewise the height. The picture is white where nothing is drawn. The Java app multiplies its scale (25 to 400 %) by the screen's factor, which is 2 on this Mac; the reference pictures were made at 100 % and so have 2 pixels per unit.

**Image map.** For every object, nested ones too: `x = (int)(bounds.x * scale)` and likewise `y`, `width`, `height`; a top-level object is moved by minus the extent's corner times the scale, a nested one by its parent's result. The reference files `views/<view id>.json` hold exactly this, at scale 2.

**How whole views are compared with the Java app.** The reference pictures hold the Java app's text, in Lucida Grande 12 with its own line breaks. RND-03 compares single figures on a model without text. Here the comparison is in three parts, none of which looks at text.

1. Bounds. Our image map at scale 2 against the reference bounds, for every model that loads, the 21 old versions of Archisurance included (411 views in FND-02's corpus). Every entry of a view must be equal after taking off one offset per view. That offset must be (0, 0), unless one of our connection labels comes within 8 units of the left or top edge of the extent: a label is sized from its text, and it then sets the corner.
2. Picture size. Equal to the reference picture's, unless a connection label comes within 8 units of an edge of the extent. The test lists the views it let off for that reason.
3. Pixels outside the text. Our view is drawn with its text left out; lines stay cut under their labels. In both pictures the pixels inside a mask are ignored. The mask is every place where either app can have text:
   - for an object, the rectangle its text is laid out in (RND-02), without the bounds of its children;
   - for a connection label, our rectangle grown by 8 units on every side;
   - the tab of a tabbed group or grouping, over the whole width of the object: its width follows the text;
   - the inside of a legend to the right of its first icons.
   What is left is compared: outlines, the edge of every fill, icons, images, lines, line ends, line jumps. A pixel differs when no pixel within 1 pixel of it in the other picture is within 40 levels on each colour channel. A view passes when at most 0.5 % of its unmasked pixels differ.

The two numbers of part 3 are starting values, wider than RND-03's for single figures because whole views hold slanted lines and line jumps. The builder sets them once on the corpus and writes them in the test. After that a view that fails is a difference to explain, not a number to raise.

**Different on purpose**

- Text: the system font and the system's line breaks (D-12, D-14), so pictures are not compared pixel by pixel as a whole (text-layout.md §4).
- The margin is 10 view units at every scale. The Java app's bitmap export uses 10 pixels, so less in units at a higher percentage.
- *Assumed:* the scale of a PNG is pixels per view unit, default 2: what the Java app writes on this Mac at 100 %. It runs from 0.1 to 10: `DiagramImageFactory` limits its own scale to 0.1 to 5 and the screen's factor of 2 comes on top, and APP-05's 400 % needs 8.
- JPG and BMP, which the Java app also writes, are left out: DESIGN.md §2 names PNG, PDF and SVG.

## 5. UI on macOS

None: no screen. The window that shows a view is APP-01; Export As Image and Copy As Image in the app are APP-05.

## 6. Automation

None. The option that exports pictures from the command line is EXP-02.

## 7. File compatibility

Reads a model and its images; writes nothing to a model file. A picture is not meant to be byte-equal to anything.

## 8. Localization

None.

## 9. Tests

- L1 Unit, carried over. From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/util/DiagramImageFactoryTests.java`: the empty view is 100 by 100, also scaled (`testCreateImage_Model_NoChildren`, `testCreateImage_Model_NoChildren_Scaled`); the size of a view of `testmodel1` with and without scale (`testCreateImage_Model_Scaled`); the extents (`testGetDiagram_IsMinimumSize`, `testGetDiagramExtents`, `testGetDiagramExtents_WithConnections`). From `tests/com.archimatetool.export.svg.tests/src/com/archimatetool/export/svg/AbstractExportProviderTests.java`: `testGetViewportBounds`, the margin of 10. The other tests of `DiagramImageFactoryTests` build Draw2D figures by hand.
- L1 Unit, new: the image map for a nested object and for a view with a negative corner; a picture in the store reaches its figure, and a path that is not in the store gives none; the order of drawing as a list of ids.
- L2 Parity: the three parts above, in `WholeViewParityTests`, on every view that has a reference picture (61 in FND-02's corpus, and those of the models that RND-03, RND-09, RND-10, RND-11, RND-13, RND-14 and RND-15 added) and on every view that has reference bounds. The test writes our picture of every view, and for each view the mask picture of step 4, to `.derived/pictures/EXP-01/`.
- L4 Performance: each of the two pictured views of `large` (100 objects, 150 connections) is drawn into a bitmap at scale 2 in under 100 ms on this Mac.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
