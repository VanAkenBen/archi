# RND-16 The other shared shapes, gradient and images

Milestone: M2 · Depends on: RND-03 · Introduces: the box, cylinder, parallelogram, process and service shapes; the gradient; the place of a user's image on an object

## 1. Goal

The figure base of RND-03 gets the rest of what figures share. Five more outline shapes, which element figures use as their alternate shape: box, cylinder, parallelogram, process and service. The gradient, which shades a fill towards white. And the user's image on an object: its own or its specialization's, at one of nine positions or filling the object. RND-04 to RND-08 build on this.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter SharedShapeTests`. It passes and prints pairs of paths: our picture and the Java app's.
2. Open the pair for the view "Shapes and images" of the model `figures`: `.derived/pictures/RND-16/shapes-and-images.png` and the picture in `native/Reference/5.12.1/figures/views/`. Both show, at the same places:
   - a box with a darker top and side, a lying cylinder, a parallelogram with and without a slash, a process arrow, and a service with round ends;
   - four rectangles that shade to white from the top, the left, the right and the bottom, and the five shapes shading from the top;
   - ten rectangles with a small image: one for each of the nine positions from top left to bottom right, and one that the image fills;
   - the five shapes with the image at the top right and at the bottom left of their image area;
   - one object with the image of its specialization.
3. Flip between the two in Preview. Nothing jumps.
4. Open `.derived/pictures/RND-16/model_zipped-view1.png` next to `native/Reference/5.12.1/model_zipped/views/id-9e7f2e0dbf484497b1e0f3937033e5cb.png` ("View1"). Two boxes, each filled by the same black and white drawing, scaled to cover the box and cut off at its edges. They are notes: ours lack the cut corner at the bottom right until RND-08.
5. Open `.derived/pictures/RND-16/Archisurance-3893.png` next to `native/Reference/5.12.1/Archisurance/views/3893.png` ("Technical Infrastructure View"). "Mainframe", "Unix Server Farm" and the two "Firewall" nodes are boxes with a darker top and side, and their names stand below the top face. The other objects are plain outlines until RND-06. For the pictures of steps 4 and 5 the test itself picks the rectangle for a note and the box for a node of type 1; `FigureFactory` is still empty.

## 3. Data model

In `ArchimateRendering`:

- `FigureShape` gains five shapes: box, cylinder, parallelogram with or without slash, process and service. Each gives its fill and outline, its label box, and the area for a user's image.
- `FigureStyle` gains the gradient and which image an object shows.
- `ImagePlacement`: from a position, an area, the bounds, the image's size and four offsets, the rectangle the image is drawn in.
- A figure is handed its image as a `CGImage`. Assumed: reading it from the model's image store and decoding it is for the spec that draws whole views (EXP-01); the tests here decode the image of `figures` themselves.

No corpus model is added: the view "Shapes and images" is in `figures` (RND-03).

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/`, `M/` for `com.archimatetool.model/src/com/archimatetool/model/`.

- `F/elements/BoxFigureDelegate.java`, `F/elements/CylinderFigureDelegate.java`, `F/elements/ParallelogramFigureDelegate.java`, `F/elements/ProcessFigureDelegate.java`, `F/elements/ServiceFigureDelegate.java`: the shapes.
- `F/FigureUtils.java` (`createGradient`, `Direction`) and `F/AbstractDiagramModelObjectFigure.java` (`applyGradientPattern`, `drawIconImage`, `hasIconImage`, `getDefaultSize`).
- `F/IconicDelegate.java`: which image, and where.
- `M/IDiagramModelObject.java` (gradient), `M/IIconic.java` (positions), `M/IDiagramModelArchimateObject.java` (`imageSource`), `M/impl/ArchimateConcept.java` (`getPrimaryProfile`).

Shapes, on the inset rectangle (x, y, w, h) of RND-03. Divisions are whole-number divisions, as in Java. All five are always inset and always stroked with a solid line: they ignore the line style. Each is drawn in the order fill, user image, outline.

- Box, edge 14:
  - The hexagon (x, y + 14), (x + 14, y), (x + w, y), (x + w, y + h − 14), (x + w − 14, y + h), (x, y + h) in the darker fill (× 0.9).
  - The front (x, y + 14, w − 14, h − 14) in the fill.
  - Stroked: the hexagon; the edge from (x, y + 14) to (x + w − 14, y + 14) and on to (x + w, y); and the edge from (x + w − 14, y + 14) down to (x + w − 14, y + h).
  - Label box, on the bounds, with o the figure's icon offset when its icon is visible, else 0: y + 14 for text at the top, y + 7 at the centre. Centred text: at the top, x + o and width − 2 o − 15; else width − 15. Right-aligned text: at the top, width − o − 7; else width − 15. Left-aligned: no change.
  - Image area: the front.
- Cylinder: the left half of an ellipse w / 4 wide and h high at the left edge, joined to the right half of such an ellipse at the right edge, closed. Then the left half of the right ellipse is stroked.
- Parallelogram, flange 16: (x + 16, y), (x + w, y), (x + w − 16, y + h), (x, y + h). With slash: a line from (x + 36, y) to (x + 20, y + h).
- Process: an arrow. (x, y + h / 5), across to x + 0.7 w, up to (x + 0.7 w, y + lw / 2), the tip (x + w, y + h / 2), (x + 0.7 w, y + h − lw / 2), back to (x + 0.7 w, y + h − h / 5) and (x, y + h − h / 5). lw is the line width.
  - Label box: y + h / 5 for text at the top.
  - Image offsets: top h / 5 + 1, right −0.2 w, bottom −(h / 5 + 1).
- Service: a round rectangle whose corner ellipse is min(h, w × 8 / 10) wide and h high, measured on the bounds. Image area: the inset rectangle less a sixth of that ellipse on each side.
- Image area of the cylinder, parallelogram and process: the bounds.

Gradient (`applyGradientPattern`, `FigureUtils.createGradient`):

- The value `gradient`: −1 none, the default; 1 left; 2 right; 3 bottom; any other value is top.
- It runs from the fill colour to white, both at the fill's alpha, over the rectangle the figure hands in:
  - top: from (x, y) to (x, y + h + d), with d = 0.15 h, cut;
  - left: from (x, y) to (x + w + d, y), with d = 0.15 w, cut;
  - right: from (x + w, y) to (x − d, y);
  - bottom: from (x, y + h) to (x, y − d).
- So the far side never reaches white.
- The rectangle and the rounded rectangle of RND-03 take it on their inset rectangle. The box takes it on its front only; the darker hexagon stays plain.

User's image (`IconicDelegate`):

- Which. For an ArchiMate object with `imageSource` 0, the default: the image of the element's first specialization, or none. With `imageSource` 1, and for every other object: its own `imagePath`.
- An image that cannot be read counts as none. With no image the built-in icon shows again (`iconVisible` 0, RND-03).
- Size: the image's own, one pixel per unit.
- `imagePosition` 0 to 8, with the area (ax, ay, aw, ah), the image (iw, ih) and the figure's offsets, 0 unless a figure sets them:
  - left (0, 3, 6): ax + left offset. Centre (1, 4, 7): ax + (aw − iw) / 2. Right (2, 5, 8): ax + aw − iw + right offset.
  - top (0, 1, 2): ay + top offset. Middle (3, 4, 5): ay + (ah − ih) / 2. Bottom (6, 7, 8): ay + ah − ih + bottom offset.
  - The default is 2, top right. A value outside 0 to 9 draws at (ax, ay).
- `imagePosition` 9 fills the bounds (bx, by, bw, bh), not the area. If iw / ih < bw / bh the image becomes bw wide and bw ÷ (iw / ih) high, cut; else bh high and bh × (iw / ih) wide, cut. It is centred: bx − new width / 2 + bw / 2, and the same down.
- Always clipped to the bounds and drawn at full opacity, whatever the object's alpha.
- For the rectangle shape the area and the bounds are both its inset rectangle; for the rounded rectangle both are the bounds.
- Default size (`getDefaultSize`): an object with a filling image and no children has the image's size.
- Which objects take an image: ArchiMate objects, groups, notes, view references, sketch stickies and the canvas block and sticky. Not the junction, the image object or the sketch actor.

Different on purpose: nothing in the geometry. The Java app's setting for the gradient of a new object (`defaultGradient`) is not read; it belongs to creating objects (CNV-11).

## 5. UI on macOS

None: no screen.

## 6. Automation

None.

## 7. File compatibility

Nothing is written. An `imagePath` with no image behind it draws nothing and stays in the model.

## 8. Localization

None.

## 9. Tests

- L1 Unit, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AbstractDiagramModelObjectFigureTests.java`: `testGetGradient` (−1 by default, then 2) and `testGetIconicDelegate` (a figure takes an image).
- L1 Unit, new:
  - the points of each of the five shapes for 120 by 55, and the label boxes of the box and the process;
  - the two end points of the gradient for the four directions on 120 by 55, and for a value of 7;
  - the rectangle of a 32 by 32 image for the ten positions in an area of 120 by 55, with and without offsets; the filling rectangle for an image wider and one taller than the bounds;
  - which image: own, the specialization's, none.
- L2 Parity, with `FigureSheet` (RND-03): each piece of the view "Shapes and images" of `figures` against ours, within RND-03's limit. The pieces hold no text.
- Not compared: `model_zipped` and `Archisurance`, whose objects this spec draws only in part; they are looked at in the click-through.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
