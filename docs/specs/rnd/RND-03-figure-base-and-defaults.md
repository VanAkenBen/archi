# RND-03 Figure base and defaults

Milestone: M2 · Depends on: RND-02, MDL-05 · Introduces: the figure protocol; the values a figure draws with; the outline inset and line styles; the rectangle and rounded rectangle; the label box; defaults per type (size, colours, alignment); the corpus model `figures` and the picture comparison

## 1. Goal

A figure draws one diagram object inside its bounds. This spec builds the base all figures share: the values a figure draws with, the inset of an outline, the rectangle and the rounded rectangle, the box of the label, and the defaults of the 61 element types. It also adds a model to the corpus that shows every element type without text, and the comparison of our drawing with the Java app's pictures that every figure spec uses. The other five shared shapes, the gradient and the user's image are RND-16; the figures of the element types are RND-04 to RND-07.

## 2. Click-through test

1. Run `scripts/reference.sh --model figures`. Windows of the Java app may flash by. `git status` shows no change: `native/Reference/5.12.1/figures/` already holds this output, with six pictures.
2. Run `swift test --package-path native/Packages/ArchimateKit --filter FigureBaseTests`. It passes and prints pairs of paths: our picture and the Java app's.
3. Open the pair for the view "Base": `.derived/pictures/RND-03/base.png` and the picture in `native/Reference/5.12.1/figures/views/`. Both show the same boxes at the same places: a rectangle and a rounded rectangle; rectangles with a solid, a dashed, a dotted and no outline; with a line width of 1, 2 and 3; one half see-through; one in a fill colour of its own, one with a line colour of its own; and one of 4 by 4.
4. Flip between the two in Preview. Nothing jumps. A slightly lighter or darker pixel on an edge is accepted (P4).
5. Open `.derived/pictures/RND-03/Archisurance-4025.png` next to `native/Reference/5.12.1/Archisurance/views/4025.png` ("Service Realisation View"). Same boxes, same colours, same rounded corners, labels inside in the system font. The small icons at the top right and the connections are missing: RND-04 and RND-09. For this picture the test itself picks the rectangle for the role and the rounded rectangle for services and processes; `FigureFactory` is still empty.

## 3. Data model

In `ArchimateRendering`:

- `Figure`: a protocol. A figure is made from a diagram object and its bounds in view units. It draws itself into a `Graphics`, and gives the box of its label and its default size.
- `FigureStyle`: the values of section 4, worked out once per object.
- `FigureShape`: a shared shape. It gives its fill and outline for a rectangle and its label box. This spec has two: rectangle and rounded rectangle.
- `FigureDefaults`: per element type the default size, fill, line colour, alignment, position and line style.
- `FigureFactory`: gives the figure of a diagram object. It starts empty; RND-04 to RND-08 add their objects.

New corpus model `figures`. The pictures of the corpus show 37 of the 61 types, 8 of them as an alternate figure, and all with text in them. Assumed: one model for RND-03 to RND-07 and RND-16, so those specs do not each run the Java app.

- Written by `scripts/generate-figures-model.py`, as `large` is. An archive file with one 32 by 32 image.
- No object has a name, so the Java app's pictures hold no text and can be compared. Objects stand 20 apart, none nested, no connections.
- View "Base", for this spec. A rectangle and a rounded rectangle, through a business actor and a business process with the icon hidden (`iconVisible` 2). Then rectangles with line style 0 to 3, a rounded rectangle with line style 1 and 3, line width 1 to 3, alpha 100 with line alpha 50, a fill colour, a line colour that is not derived, and one object of 4 by 4.
- View "Shapes and images", for RND-16:
  - the five other shapes, through a node, a business role, a requirement, a constraint, a business process and a business service of type 1;
  - a rectangle with gradient 0 to 3, and each of the five shapes with gradient 0;
  - rectangles with the image at positions 0 to 9, each of the five shapes with it at 2 and at 6, and a rounded rectangle with it at 9; these have `imageSource` 1;
  - one object whose element has a specialization with the image.
- Views "Business", "Application, strategy and implementation", "Technology and physical", "Motivation and other": every type of RND-04, 05, 06 and 07, in both variants, at 120 by 55 and at 90 by 130.

`FigureSheet`, in the test target: it draws every object of a view at its bounds, 2 pixels per unit, with the figure `FigureFactory` gives and a plain outline where it gives none. It cuts the Java picture into one piece per object with `views/<view id>.json` and compares each piece with ours.

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/`, `U/` for `com.archimatetool.editor/src/com/archimatetool/editor/ui/`.

- `F/AbstractDiagramModelObjectFigure.java`: the values, the outline inset, line styles, default size.
- `F/AbstractContainerFigure.java`: default size from children. `F/AbstractTextControlContainerFigure.java`: label box, place of an alternate shape.
- `F/RectangleFigureDelegate.java`, `F/RoundedRectangleFigureDelegate.java`: the two shapes. `F/EllipseFigureDelegate.java`: used by no figure in the Java app, so not built.
- `U/factory/AbstractGraphicalObjectUIProvider.java`, `U/factory/elements/AbstractArchimateElementUIProvider.java` and the 61 providers in its folder; `U/ColorFactory.java`: the defaults.
- `com.archimatetool.model/src/com/archimatetool/model/IDiagramModelObject.java`: the constants.

Values (`AbstractDiagramModelObjectFigure`):

- Fill: the object's `fillColor`; without one, the default of its type.
- Line: with `deriveElementLineColor` on, which is the default, the fill × 0.7. Else the object's `lineColor`; without one, the default line colour.
- `alpha` and `lineAlpha` default 255; `lineWidth` 1.
- `lineStyle`: −1 the type's default; 0 solid; 1 dashed {8, 4}; 2 dotted {2, 4}; 3 no outline.
- `iconVisible`: 0 only when the object shows no user image (default), 1 always, 2 never. `iconColor`: black when empty.
- The font is the object's `ViewFont` (RND-01); the font colour is its `fontColor`, black without one.

Outline inset (`applyLineWidthOffset`). Draw2D strokes the centre line of a rectangle, so Java shrinks it first:

- Width 1 at scale 1: one unit off width and height. Even width: half the width off every side. Other odd cases: the width off width and height, and the drawing moved by half the width (rounded down at scale 1). Bounds under 5 wide or high: no inset. Below scale 1 an odd width loses one unit more. In SVG nothing comes off.
- At scale 2, the scale of the reference pictures, each of the first three puts the centre line half a line width inside the bounds. Assumed: that one rule here, at every zoom and in every output, with the fill on the same rectangle. Bounds under 5 get no inset, as in Java. The extra unit below scale 1 is a workaround for clipping and is left out, and so is the SVG exception.

Order of drawing: fill, user image (RND-16), outline, built-in icon (RND-04 to 07), label, nested objects.

The two shapes:

- Rectangle: the inset rectangle is filled, then stroked in the line style at the line alpha and width.
- Rounded rectangle: the same with a corner ellipse of 20 by 20, so a radius of 10.
- With line style 3 the full bounds are filled and nothing is stroked.

Label and alternate shape (`AbstractTextControlContainerFigure`):

- Label box (`calculateTextControlBounds`): the shape's own box, else the bounds; margins 4 and 4. With a visible built-in icon and the text at the top, o = the figure's icon offset − 4: centred text loses o on both sides, right-aligned text loses o on the right.
- Place of an alternate shape (`getFigurePositionFromTextPosition(rect, ratio)`): the largest area of that width-to-height ratio inside rect. If width is left over, it sits right for left-aligned text, left for right-aligned, else centred. If height is left over, it sits at the bottom for text at the top, at the top for text at the bottom, else centred.

Defaults per type:

- Size 120 by 55. Grouping 400 by 140. Junction 15 by 15. The alternate figure of a function or a principle 55 by 55.
- Fill: business (255, 255, 181); application (181, 255, 255); technology and physical (201, 231, 183); motivation (204, 204, 255); strategy (245, 222, 170); implementation and migration (255, 224, 224); location (237, 207, 226); grouping white; junction black.
- Line (92, 92, 92); junction black. Text centred at the top; grouping left. Line solid; grouping dashed.
- A width or height of −1 means the default size. For a container it is at least each child's right and bottom edge plus 10.

Different on purpose:

- The text of a label (D-12, D-14): RND-02 lays it out. The label is the object's name until RND-12.
- The Java app's settings for default size, alignment, fill and line colour are not read. Assumed: built-in defaults only; whether the app gets such settings is for APP-04.
- Not built here: the ghosted look (RND-15), anchors (RND-10), the highlight of a drop target (the canvas specs) and tooltips (CNV-19).

## 5. UI on macOS

None: no screen.

## 6. Automation

`scripts/generate-figures-model.py [output file]`: writes the corpus model `figures`.

## 7. File compatibility

Nothing is written. An unreadable colour falls back to the default, and a line style outside −1 to 3 draws a solid outline, as in the Java app; both stay in the model as read. The Java app opens `figures.archimate` as any model.

## 8. Localization

None.

## 9. Tests

- L1 Unit, carried over:
  - `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AbstractDiagramModelObjectFigureTests.java`: fill, line and font colour, alpha, icon colour, line style (grouping dashed), line width, line alpha, default size.
  - `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AbstractContainerFigureTests.java`: `testGetPreferredSize` (children give 610 by 610, then 610 by 810, then 810 by 810).
  - `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/factory/AllArchiMateElementUIProviderTests.java` and `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/factory/AbstractGraphicalObjectUIProviderTests.java`: default colour, line colour, size, alignment, position and line style of all 61 types. The cases that set a user preference are dropped.
- L1 Unit, new: the two shapes for 120 by 55; the inset for widths 1, 2 and 3 and for bounds of 4 by 4; the label box with an icon; the alternate area for both leftovers.
- L2 Parity, with `FigureSheet`:
  - Bounds: every object of `figures` and of `Archisurance` has the size the json gives, halved, and the same place relative to the other objects of its view.
  - Pictures: each piece of the view "Base" against ours. Assumed: a piece passes when at most 1% of its pixels differ by more than 8 in 255 on a channel; the limit lives in `FigureSheet`, and RND-04 to RND-08 and RND-16 reuse it.
  - Not compared: any picture with text in it.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code, the model `figures` and its reference output are merged to `dev`, and the click-through passes.
