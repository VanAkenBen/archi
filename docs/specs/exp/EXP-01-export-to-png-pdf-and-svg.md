# EXP-01 Export to PNG, PDF and SVG

Milestone: M2 · Depends on: RND-11, RND-13, RND-14, RND-15, CLI-01 · Introduces: whole-view rendering; the SVG back end; the export option on the command line; picture and bounds parity tests for whole views

## 1. Goal

Until now each rendering spec drew its own part. This spec puts the parts together: one call draws a whole view, with every object, connection, label and legend in the Java app's order, into any drawing back end. On top of that it exports a view as a PNG, a PDF or an SVG file, and the command-line tool gets an option that does so for every view of a model. It also brings the test that the whole milestone leans on: every view of the corpus is compared with the Java app's picture and bounds. Since D-12 the text in the two pictures differs, so the test compares everything except the text.

## 2. Click-through test

1. Run `swift run --package-path native/Packages/ArchimateKit archimate --loadModel native/Reference/corpus/Archisurance.archimate --image.export .derived/export/Archisurance`. It prints one line per view and writes 17 PNG files named `<view id>.png`.
2. Open `.derived/export/Archisurance/4165.png` next to `native/Reference/5.12.1/Archisurance/views/4165.png`. Same size in pixels. Every box, icon, colour, line, line end and line jump is at the same place. The text is in the system font and can break at other places (D-12).
3. Do the same for `4056.png` (Layered View, 37 objects) and `3641.png` (12 view references).
4. Run the command again with `--image.exportFormat svg`, and once more with `pdf`. Open `4165.svg` in Safari and `4165.pdf` in Preview. Both show the same picture as the PNG, and stay sharp when zoomed to 800 %.
5. Run it for `native/Reference/corpus/testmodel1.archimate`. The empty view `17cdf396` gives a white picture of 200 by 200 pixels.
6. Run `swift test --package-path native/Packages/ArchimateKit --filter WholeViewParityTests`. It passes and prints, per view, the share of pixels outside the text that differ from the Java picture.

## 3. Data model

In `ArchimateRendering`:

- `ViewRenderer`: for a view, its extent (a rectangle in view coordinates) and a function that draws it into a drawing interface (RND-01).
- `SVGDrawing`: the second back end of the drawing interface. It writes SVG text.
- `ViewExport`: PNG, PDF or SVG data for a view. PNG takes a scale.
- A function that gives, for a view and a scale, the id and bounds of every object in picture pixels: the image map. The parity test uses it now, the HTML report later (RPT-01).

## 4. Java reference

Under `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`:

- `util/DiagramImageFactory.java`: the extent, the margin, the scale, the empty view.
- `ImageExportProvider.java`, `wizard/ExportAsImagePage.java`, `wizard/ExportAsImageWizard.java`: Export As Image, for PNG, JPG and BMP.
- `figures/connections/RoundedPolylineConnection.java`: the bounds of a connection.

In `com.archimatetool.export.svg/src/com/archimatetool/export/svg/`: `AbstractExportProvider.java`, `SVGExportProvider.java`, `PDFExportProvider.java`, `PreferenceInitializer.java`. In `com.archimatetool.reports/src/com/archimatetool/reports/html/`: `HTMLReportExporter.java` and `BoundsWithAbsolutePosition.java`, which made the reference pictures and bounds.

**Order of drawing**

1. Objects, in the order of their list; each object before its children. A child is cut off at its parent's bounds.
2. Then every connection, above all objects, in the order of RND-10: its line, its line ends, its label.
3. Only what RND-15 lets through is drawn. The label of an object is its label expression with the name as default (RND-12); for a note the default is its text.

**Extent**

- The union of the bounds of the top-level objects and of every drawn connection, grown by a margin of 10 on every side.
- A connection's bounds: the box around its points, which Draw2D makes one unit wider and taller than the distance between the outermost points; grown by half its line width (rounded down); joined with the bounds of its line ends and of its label; then grown by 10 on every side, because line jumps are on (`RoundedPolylineConnection.getBounds`).
- Checked by hand on `testmodel1`, view `09cc5e51`: its one bendpoint lies at (588, 336), which gives the extent (12, 24, 587, 323) that the Java test `testGetDiagramExtents_WithConnections` expects, and with the margin the 1214 by 686 pixels of the reference picture.
- In every other reference picture the objects alone set the extent: the outermost objects are 20 pixels from each edge.
- A view with nothing on it: (0, 0, 100, 100), with no margin.
- The extent's corner can be negative. The picture starts at that corner.

**PNG.** `width = (int)(extent.width * scale)`, likewise the height. The picture is white where nothing is drawn. The Java app multiplies its scale (25 to 400 %) by the screen's factor, which is 2 on this Mac; the reference pictures were made at 100 % and so have 2 pixels per unit.

**SVG.** The root has `width` and `height`, the extent's size, and `viewBox="0 0 <width> <height>"`. The Java app turns text into shapes by default and embeds no fonts.

**PDF.** One page of the extent's size, drawn as vectors. The Java app makes it from the SVG.

**Image map.** For every object, nested ones too: `x = (int)(bounds.x * scale)` and likewise `y`, `width`, `height`; a top-level object is moved by minus the extent's corner times the scale, a nested one by its parent's result. The reference files `views/<view id>.json` hold exactly this, at scale 2.

**How whole views are compared with the Java app.** The reference pictures hold the Java app's text, in Lucida Grande 12 with its own line breaks. The comparison is in three parts, none of which looks at text.

1. Bounds. Our image map at scale 2 against the reference bounds, for the 37 models that load, the 21 old versions of Archisurance included (411 views). Every entry of a view must be equal after taking off one offset per view. That offset must be (0, 0), unless one of our connection labels comes within 8 units of the left or top edge of the extent: a label is sized from its text, and it then sets the corner.
2. Picture size. Equal to the reference picture's, unless a connection label comes within 8 units of an edge of the extent. The test lists the views it let off for that reason.
3. Pixels outside the text. Our view is drawn with its text left out; lines stay cut under their labels. In both pictures the pixels inside a mask are ignored. The mask is every place where either app can have text:
   - for an object, the rectangle its text is laid out in (RND-02), without the bounds of its children;
   - for a connection label, our rectangle grown by 8 units on every side;
   - the tab of a tabbed group or grouping, over the whole width of the object: its width follows the text;
   - the inside of a legend to the right of its first icons.
   What is left is compared: outlines, the edge of every fill, icons, images, lines, line ends, line jumps. A pixel differs when no pixel within 1 pixel of it in the other picture is within 40 levels on each colour channel. A view passes when at most 0.5 % of its unmasked pixels differ.

The two numbers of part 3 are starting values. The builder sets them once on the corpus and writes them in the test. After that a view that fails is a difference to explain, not a number to raise.

**Different on purpose**

- Text: the system font and the system's line breaks (D-12, D-14), so pictures are not compared pixel by pixel as a whole (text-layout.md §4).
- JPG and BMP are left out: DESIGN.md §2 names PNG, PDF and SVG.
- The margin is 10 view units at every scale. The Java app's bitmap export uses 10 pixels, so less in units at a higher percentage.
- The PDF is drawn directly by Core Graphics, not made from the SVG, and keeps its text as text.
- *Assumed:* in SVG text is always written as shapes, the Java default, so a file looks the same on a machine without the font. The Java dialog's options (text as shapes, embed fonts, a hand-typed viewBox, a text clipping workaround) are not carried over.
- *Assumed:* the scale of a PNG is pixels per view unit, from 0.1 to 5 as `DiagramImageFactory` limits it, default 2: what the Java app writes on this Mac at 100 %.
- The Java app has no command-line option for pictures; the HTML report is its only scripted way to get them.

## 5. UI on macOS

None in this spec. The Java app has File → Export → Export View As Image and a copy-as-image command (`ExportAsImageToClipboardAction`, Shift-Command-C); PLAN.md has no row for them yet.

## 6. Automation

Options of `archimate`, used after `--loadModel`, in the Java app's naming style:

- `--image.export <folder>`: writes one file per view, `<view id>.<extension>`, as the HTML report names its pictures. The folder is made if it is missing.
- `--image.exportFormat <png|pdf|svg>`: default `png`.
- `--image.exportScale <number>`: for PNG, default 2.
- `--image.exportView <view id>`: only that view.

*Assumed:* these names; the Java app has none to follow. A view that cannot be drawn gives an error line and, with `--abortOnException`, stops the run. No App Intents.

## 7. File compatibility

Reads a model; writes pictures only. Nothing is written to a model file. The pictures are not meant to be byte-equal to anything.

## 8. Localization

The command-line messages go in the package's String Catalog: one line per exported view, an unknown view id, an unknown format, a folder that cannot be written.

## 9. Tests

- L1 Unit, carried over. From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/util/DiagramImageFactoryTests.java`: the empty view is 100 by 100, also scaled; the size of a view of `testmodel1` with and without scale; the extents of a view. From `tests/com.archimatetool.export.svg.tests/src/com/archimatetool/export/svg/AbstractExportProviderTests.java`: `testGetViewportBounds`, `testSetViewBoxAttribute`, `testSetSizeAttributes`. The other tests in those bundles only check that a file exists or test the dialog.
- L1 Unit, new. `SVGDrawing`: one test per call of the drawing interface, with the expected SVG text: rectangle, path, fill, stroke, dash, opacity, gradient, clip, image, text as shapes. The output is well-formed XML. The image map for a nested object.
- L2 Parity: the three parts above, in `WholeViewParityTests`, on every view that has a reference picture (61) and every view that has reference bounds (411). For each failing view the test writes our picture, the mask and the differing pixels to `.derived/pictures/EXP-01/`.
- L2, PDF against PNG: the PDF of each of the 17 views of `Archisurance` is drawn back into a bitmap at scale 2 and compared with our own PNG, with the rule of part 3 and no mask.
- L4 Performance: each of the two pictured views of `large` (100 objects, 150 connections) is drawn into a bitmap at scale 2 in under 100 ms on this Mac; all 20 views are exported to PNG in under 3 s.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
