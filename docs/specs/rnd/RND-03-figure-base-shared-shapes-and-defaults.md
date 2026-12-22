# RND-03 Figure base, shared shapes and defaults

Milestone: M2 · Depends on: RND-02, MDL-05 · Introduces: the figure protocol; the seven shared shapes; gradient, line styles, custom image placement; defaults per type (size, colours, alignment)

## 1. Goal

A figure draws one diagram object inside its bounds. This spec builds what all figures share: the values a figure draws with, the shared outline shapes, the gradient, the place of a user's image, the box of the label, and the defaults of the 61 element types. It also adds a model to the corpus that shows every element type without text, so that this spec and RND-04 to RND-07 can compare their drawing with the Java app's pictures. The figures of the element types themselves are RND-04 to RND-07.

## 2. Click-through test

1. Run `scripts/reference.sh --model figures`. Windows of the Java app may flash by. `git status` shows no change: `native/Reference/5.12.1/figures/` already holds this output, with five pictures.
2. Run `swift test --package-path native/Packages/ArchimateKit --filter FigureBaseTests`. It passes and prints pairs of paths: our picture and the Java app's.
3. Open the pair for the view "Shapes": `.derived/pictures/RND-03/shapes.png` and the picture in `native/Reference/5.12.1/figures/views/`. Both show the same shapes at the same places: rectangle, rounded rectangle, box, cylinder, parallelogram with and without slash, process arrow, service. Below them rectangles with each line style, line width, gradient direction and opacity, and ten with a small image, one per position.
4. Flip between the two in Preview. Nothing jumps. A slightly lighter or darker pixel on an edge is accepted (P4).
5. Open `.derived/pictures/RND-03/Archisurance-4025.png` next to `native/Reference/5.12.1/Archisurance/views/4025.png` ("Service Realisation View"). Same boxes, same colours, same rounded corners, labels inside in the system font. The small icons at the top right and the connections are missing: RND-04 and RND-09.

## 3. Data model

In `ArchimateRendering`:

- `Figure`: a protocol. A figure is made from a diagram object and its bounds in view units. It draws itself into a `Graphics`, and gives the box of its label and its default size. A user's image is handed to it as a `CGImage`; reading it from the model is for the spec that draws whole views (EXP-01).
- `FigureStyle`: the values of section 4, worked out once per object. `ImagePlacement`: where a user's image goes.
- `FigureShape`: the shared shapes. Each gives its fill and outline for a rectangle, its label box and its image area.
- `FigureDefaults`: per element type the default size, fill, line colour, alignment, position and line style.

New corpus model `figures`. The pictures of the corpus show 37 of the 61 types, 8 of them as an alternate figure, and all with text in them. Assumed: one model for RND-03 to RND-07, so the four figure specs do not each run the Java app.

- Written by `scripts/generate-figures-model.py`, as `large` is. An archive file with one 32 by 32 image.
- No object has a name, so the Java app's pictures hold no text and can be compared. Objects stand 20 apart, none nested, no connections.
- View "Shapes": each shared shape, through an element type with its icon hidden (`iconVisible` 2); then rectangles with line style 0 to 3, line width 1 to 3, gradient 0 to 3, alpha 100 with line alpha 50, a fill colour, a line colour that is not derived, the image at positions 0 to 9, and one object of 4 by 4.
- Views "Business", "Application and strategy", "Technology and physical", "Motivation, implementation, other": every type of RND-04, 05, 06 and 07, in both variants, at 120 by 55 and at 90 by 130.

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/`, `U/` for `com.archimatetool.editor/src/com/archimatetool/editor/ui/`.

- `F/AbstractDiagramModelObjectFigure.java`: the values, the outline inset, line styles, default size.
- `F/AbstractContainerFigure.java`: default size from children. `F/AbstractTextControlContainerFigure.java`: label box, place of an alternate shape.
- `F/RectangleFigureDelegate.java`, `F/RoundedRectangleFigureDelegate.java`, `F/EllipseFigureDelegate.java`, `F/elements/BoxFigureDelegate.java`, `F/elements/CylinderFigureDelegate.java`, `F/elements/ParallelogramFigureDelegate.java`, `F/elements/ProcessFigureDelegate.java`, `F/elements/ServiceFigureDelegate.java`: the shapes.
- `F/FigureUtils.java`: the gradient. `F/IconicDelegate.java`: the user's image.
- `U/factory/AbstractGraphicalObjectUIProvider.java`, `U/factory/elements/AbstractArchimateElementUIProvider.java` and the 61 providers in its folder; `U/ColorFactory.java`: the defaults.
- `com.archimatetool.model/src/com/archimatetool/model/IDiagramModelObject.java` and `com.archimatetool.model/src/com/archimatetool/model/IIconic.java`: the constants.

Values (`AbstractDiagramModelObjectFigure`):

- Fill: the object's `fillColor`; without one, the default of its type.
- Line: with `deriveElementLineColor` on, which is the default, the fill × 0.7. Else the object's `lineColor`; without one, the default line colour.
- `alpha` and `lineAlpha` default 255; `lineWidth` 1.
- `gradient`: −1 none (default), 0 top, 1 left, 2 right, 3 bottom.
- `lineStyle`: −1 the type's default; 0 solid; 1 dashed {8, 4}; 2 dotted {2, 4}; 3 no outline.
- `iconVisible`: 0 only when there is no user image (default), 1 always, 2 never. `iconColor`: black when empty.

Outline inset (`applyLineWidthOffset`). Draw2D strokes the centre line of a rectangle, so Java shrinks it first:

- Width 1 at scale 1: one unit off width and height. Even width: half the width off every side. Other odd cases: the width off width and height, and the drawing moved by half the width (rounded down at scale 1). Bounds under 5 wide or high: no inset. Below scale 1 an odd width loses one unit more. In SVG nothing comes off.
- At scale 2, the scale of the reference pictures, each of the first three puts the centre line half a line width inside the bounds. Assumed: that one rule here, at every zoom and in every output, with the fill on the same rectangle. Bounds under 5 get no inset, as in Java. The extra unit below scale 1 is a workaround for clipping and is left out, and so is the SVG exception.

Order: fill, user image, outline, built-in icon (RND-04 to 07), label, nested objects.

Shapes, on the inset rectangle (x, y, w, h); divisions are whole-number divisions as in Java:

- Rectangle, and rounded rectangle with a corner ellipse of 20 by 20. With line style 3 the full bounds are filled and nothing is stroked.
- Box: edge 14. The whole hexagon in the darker fill (× 0.9), the front (x, y + 14, w − 14, h − 14) in the fill, then the hexagon and the three inner edges. Label box: y + 14 for text at the top, y + 7 at the centre; centred text loses 15 of the width, right-aligned text 7 at the top and 15 elsewhere.
- Cylinder: left half-ellipse and right half-ellipse, each w / 4 wide and h high, closed; then the left half of the right ellipse.
- Parallelogram: flange 16: (x + 16, y), (x + w, y), (x + w − 16, y + h), (x, y + h). With slash: (x + 36, y) to (x + 20, y + h).
- Process: an arrow. Shaft from y + h / 5 to y + h − h / 5; head from x + 0.7 w to the tip (x + w, y + h / 2), its two corners half a line width inside the top and bottom. Label box: y + h / 5 for text at the top. Image offsets: top h / 5 + 1, right −0.2 w, bottom −(h / 5 + 1).
- Service: a round rectangle whose corner ellipse is min(h, w × 8 / 10) wide and h high.
- Image area: the front for the box; the rectangle less a sixth of the corner ellipse on each side for the service; the inset rectangle for the rectangle; the bounds for the others.
- Box, cylinder, parallelogram, process and service ignore the line style and always stroke.
- The ellipse shape: no figure in the Java app uses `EllipseFigureDelegate`. Assumed: not built, so seven shapes, not the eight of the plan.

Gradient (`FigureUtils.createGradient`): from the fill to white, both at the fill's alpha. Top: from (x, y) to (x, y + h + 0.15 h, cut). Left, right and bottom alike from their own edge.

User's image (`IconicDelegate`):

- Which: for an ArchiMate object with `imageSource` 0 (default) the image of the element's first specialization; else the object's own `imagePath`.
- Positions 0 to 8 are top left to bottom right, at the image's own size, one pixel per unit, in the shape's image area. Centred positions use (area − size) / 2. A figure can shift each side by an offset. Default 2, top right.
- Position 9 fills: the image is scaled to cover the bounds, centred.
- Always clipped to the bounds and drawn at full opacity.

Label and alternate shape (`AbstractTextControlContainerFigure`):

- Label box (`calculateTextControlBounds`): the shape's own box, else the bounds; margins 4 and 4. With a visible built-in icon and the text at the top, o = the figure's icon offset − 4: centred text loses o on both sides, right-aligned text loses o on the right.
- Place of an alternate shape (`getFigurePositionFromTextPosition(rect, ratio)`): the largest area of that width-to-height ratio inside rect. If width is left over, it sits right for left-aligned text, left for right-aligned, else centred. If height is left over, it sits at the bottom for text at the top, at the top for text at the bottom, else centred.

Defaults per type:

- Size 120 by 55. Grouping 400 by 140. Junction 15 by 15. The alternate figure of a function or a principle 55 by 55.
- Fill: business (255, 255, 181); application (181, 255, 255); technology and physical (201, 231, 183); motivation (204, 204, 255); strategy (245, 222, 170); implementation and migration (255, 224, 224); location (237, 207, 226); grouping white; junction black.
- Line (92, 92, 92); junction black. Text centred at the top; grouping left. Line solid; grouping dashed.
- A width or height of −1 means the default size. For a container it is at least each child's right and bottom edge plus 10. With a filling image and no children it is the image's size.

Different on purpose:

- The text of a label (D-12, D-14): RND-02 lays it out. The label is the object's name until RND-12.
- The Java app's settings for default size, alignment, fill and line colour and gradient are not read. Assumed: built-in defaults only; whether the app gets such settings is for APP-04.
- Not built here: the ghosted look (RND-15), anchors (RND-10), drop feedback and tooltips (CNV-01).

## 5. UI on macOS

None: no screen.

## 6. Automation

`scripts/generate-figures-model.py [output file]`: writes the corpus model `figures`.

## 7. File compatibility

Nothing is written. Values a figure does not understand (an unreadable colour, a gradient above 3) fall back to the default and stay in the model. The Java app opens `figures.archimate` as any model.

## 8. Localization

None.

## 9. Tests

- L1 Unit, carried over:
  - `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AbstractDiagramModelObjectFigureTests.java`: fill, line and font colour, alpha, gradient, icon colour, line style (grouping dashed), line width, line alpha, default size.
  - `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AbstractContainerFigureTests.java`: `testGetPreferredSize` (children give 610 by 610, then 610 by 810, then 810 by 810).
  - `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/factory/AllArchiMateElementUIProviderTests.java` and `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/factory/AbstractGraphicalObjectUIProviderTests.java`: default colour, line colour, size, alignment, position and line style of all 61 types. The cases that set a user preference are dropped.
- L1 Unit, new: each shape's points for 120 by 55; the inset for widths 1, 2 and 3; the gradient's end points; the image's rectangle for the ten positions; the label box with an icon; the alternate area for both leftovers.
- L2 Parity, `FigureSheet` in the test target: it draws every object of a view at its bounds, 2 pixels per unit, and cuts the Java picture into one piece per object with `views/<view id>.json`.
  - Bounds: every object of `figures` and of `Archisurance` has the size the json gives, halved, and the same place relative to the other objects of its view.
  - Pictures: each piece of "Shapes" against ours. Assumed: a piece passes when at most 1% of its pixels differ by more than 8 in 255 on a channel; the limit lives in `FigureSheet` and RND-04 to RND-08 reuse it.
  - Not compared: any picture with text in it.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code, the model `figures` and its reference output are merged to `dev`, and the click-through passes.
