# RND-08 Group, note, view reference, image, sketch and canvas figures

Milestone: M2 · Depends on: RND-16, MDL-06 · Introduces: the non-ArchiMate figures

## 1. Goal

The objects on a view that are not ArchiMate elements get their figures: group, note, view reference and image on any view; sticky and actor on a sketch view; block, sticky and image on a canvas view. With RND-04 to RND-07 every object a model file can put on a view can then be drawn. The legend, a note of its own kind, is RND-14.

## 2. Click-through test

1. Run `scripts/reference.sh --model objects`. Windows of the Java app may flash by. `git status` shows no change: `native/Reference/5.12.1/objects/` already holds this output, with three pictures.
2. Run `swift test --package-path native/Packages/ArchimateKit --filter OtherFigureTests`. It passes and prints pairs of paths.
3. Open the three pairs for the model `objects`: views "Objects", "Sketch" and "Canvas". No picture holds text. Flip between ours and the Java app's in Preview: groups with and without tab, notes with a dog-ear, a plain border and none, view references with three different icons, an image and an empty image box, stickies, actors, blocks and canvas stickies are the same and nothing jumps.
4. Open `.derived/pictures/RND-08/reports-test-sketch.png` next to `native/Reference/5.12.1/reports-test/views/ef92f44c-4a53-42d8-86f1-02b43da4f95b.png` ("New Sketch"). A grey group with its tab, a yellow sticky inside it, a green sticky, and a stick figure with "Actor" under it. Both pictures have a white background. The connection is missing (RND-09, RND-10).
5. Open `.derived/pictures/RND-08/canvas-swot.png` next to `native/Reference/5.12.1/canvas-swot/views/id-1f41bdbdbe974e769743703fe0c9a431.png`. Four blocks with a black border and their name at the top; four stickies that shade from left to right, with a lighter top and right edge. The file asks for Segoe UI, which this Mac lacks, so the labels are in the system font at the stored size (RND-01).
6. Open `.derived/pictures/RND-08/Archisurance-3641.png` next to `native/Reference/5.12.1/Archisurance/views/3641.png` ("Archimate View"). Twelve view references: pale boxes with the small diagram icon at the top right and the name of the view they point to.

## 3. Data model

In `ArchimateRendering`, one `Figure` per Java figure class, with the same name: `GroupFigure`, `NoteFigure`, `DiagramModelReferenceFigure`, `DiagramImageFigure`, `StickyFigure`, `SketchActorFigure`, `CanvasBlockFigure`, `CanvasStickyFigure`, `EmptyFigure`. Three icon functions for the kinds of view. This spec adds its objects to the `FigureFactory` of RND-03; an object no spec knows gets the `EmptyFigure`. Nothing is added to the model: group, note, image and view reference are MDL-08, the sketch and canvas objects MDL-06.

New corpus model `objects`, written by `scripts/generate-objects-model.py`, as `large` is. The corpus has no note with border 1 or 2, no group without tab and no image on an ArchiMate view, and its pictures of these objects hold text. No object in `objects` has a name or a text:

- View "Objects": a group with border 0 and 1; a note with border 0, 1 and 2, and one with line style 3; a view reference to each of the three views; an image, an image with a border colour, and an image object without an image.
- Sketch view "Sketch": stickies in two colours; actors with line width 1 and 3, one in a colour; a group; a view reference.
- Canvas view "Canvas": a block with and without border colour, one with a 300 by 200 image; a sticky with and without border colour; a canvas image.

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/`, `C/` for `com.archimatetool.canvas/src/com/archimatetool/canvas/`, `U/` for `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/`.

| Object | Java figure | Provider | Default size | Default fill |
|---|---|---|---|---|
| Group | `F/figures/diagram/GroupFigure.java` | `U/diagram/GroupUIProvider.java` | 400 by 140 | (210, 215, 215) |
| Note | `F/figures/diagram/NoteFigure.java` | `U/diagram/NoteUIProvider.java` | 185 by 80 | white |
| View reference | `F/figures/diagram/DiagramModelReferenceFigure.java` | `U/diagram/DiagramModelReferenceUIProvider.java` | 120 by 55 | (220, 235, 235) |
| Image | `F/figures/diagram/DiagramImageFigure.java` | `U/diagram/DiagramImageUIProvider.java` | the image's size, else 200 by 150 | white |
| Sketch sticky | `F/sketch/figures/StickyFigure.java` | `U/sketch/SketchStickyUIProvider.java` | 135 by 70 | white |
| Sketch actor | `F/sketch/figures/SketchActorFigure.java` | `U/sketch/SketchActorUIProvider.java` | 75 by 100 | black |
| Canvas block | `C/figures/CanvasBlockFigure.java` | `C/factory/CanvasBlockUIProvider.java` | 200 by 200 | white |
| Canvas sticky | `C/figures/CanvasStickyFigure.java` | `C/factory/CanvasStickyUIProvider.java` | 75 by 63 | white |
| Canvas image | `F/figures/diagram/DiagramImageFigure.java` | `C/factory/CanvasImageUIProvider.java` | the image's size, else 200 by 150 | white |

- `F/sketch/editparts/SketchEditPartFactory.java` and `C/editparts/CanvasModelEditPartFactory.java`: a group and a view reference on a sketch or canvas view use the figures above. An object with no figure gets `F/figures/diagram/EmptyFigure.java`: a white rectangle with an outline.
- Values, outline inset, line colour (the fill × 0.7 by default) and label box are those of RND-03; gradient and user image those of RND-16.

Group:

- `borderType` 0, the default, is tabbed; 1 is a plain rectangle.
- Tabbed is as the grouping of RND-07, with two differences: the tab is w / 2 wide, cut, and it is filled with the darker fill (× 0.9), without gradient. The main rectangle has the fill and the gradient.
- When the text is at the top: tab width = min(max(w / 2, width of the text on one line + 8), w), tab height = max(18, height of the font). Label box: y + 1 − max(3, leading of the font).

Note:

- `borderType` 0, the default: a corner of 13 cut off at the bottom right: (x, y), (x + w, y), (x + w, y + h − 13), (x + w − 13, y + h), (x, y + h). 1: a rectangle. 2: a rectangle without outline.
- Line style 3 also drops the outline. Only border 0 takes the gradient.
- The label is the note's `content`. Margins: those of Draw2D's grid layout, which is not in this repository. Assumed: 5 and 5.

View reference:

- The rectangle shape, then the icon of the kind of view it points to, with its origin 18 + line width left of the right edge and 6 below the top. Inset 22.
- The label is the name of the view it points to.
- Icons, each with fixed colours of its own, not the icon colour: `F/figures/diagram/ArchimateDiagramModelIconDelegate.java`, `F/sketch/figures/SketchModelIconDelegate.java`, `C/figures/CanvasModelIconDelegate.java`.

Image:

- The image is stretched to the rectangle, without keeping its proportions, at the object's alpha.
- An outline only when the object has a `borderColor` and the line style is not 3: in that colour, at the line alpha.
- Without an image: a white rectangle. The Java app also draws a 16-pixel bitmap in its middle. Assumed: left out; the app has none of the Java app's bitmaps.

Sketch sticky: a rectangle with fill, gradient, user image and outline. The label is its `content`, with margins of 10 and 4.

Sketch actor:

- Stroked in the fill colour at the fill's alpha, with a line width one more than the object's. The bounds are first shrunk by half that width.
- The name stands under it on one line, centred, in a strip as high as one line of its font. The figure uses the height above the strip.
- With d = min(w, h) / 3 and mid = x + w / 2: a head of diameter d at (mid − d / 2, y + 1); a body from y + d to y + h − h / 3; arms across at y + d + h / 8 from mid − d to mid + d; legs from the end of the body to (mid ± d, y + h).

Canvas block: a rectangle in the fill, no gradient. A border only when it has a `borderColor` and the line style is not 3, in that colour. The label is its `content`, with the note's margins. A user's image is at most 100 by 100, keeping its proportions (`ImageFactory.getScaledSize` in `com.archimatetool.editor/src/com/archimatetool/editor/ui/ImageFactory.java`).

Canvas sticky:

- Filled from the fill at the left to the lighter fill (÷ 0.9) at the right.
- A border only when it has a `borderColor`: the top and right edges in the lighter border colour (÷ 0.82), the left and bottom edges in the border colour. The line style is ignored.
- The label is its `content`, with the note's margins; a user's image as for the block.

Different on purpose:

- Labels (D-12, D-14; RND-02). The group's tab is sized from text in the system font, so it can differ in width from the Java app's ([text-layout.md](../../research/text-layout.md) §2, point 7).
- The background of a sketch view (brown paper, cork or none; `F/sketch/BackgroundImageLayer.java`) is not a figure and is not in the Java app's exported pictures. It is not in this spec: APP-01 draws it on screen.

## 5. UI on macOS

None: no screen.

## 6. Automation

`scripts/generate-objects-model.py [output file]`: writes the corpus model `objects`.

## 7. File compatibility

Nothing is written. A `borderType` this spec does not know draws as the Java app draws it: a group as a rectangle, a note as a rectangle with outline. The Java app opens `objects.archimate` as any model.

## 8. Localization

None.

## 9. Tests

- L1 Unit, carried over:
  - From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/factory/`: `GroupUIProviderTests.java`, `NoteUIProviderTests.java`, `DiagramModelReferenceUIProviderTests.java`, `DiagramModelImageUIProviderTests.java`, `SketchActorUIProviderTests.java`, `SketchStickyUIProviderTests.java`: the default sizes and fills of the table.
  - From `tests/com.archimatetool.canvas.tests/src/com/archimatetool/canvas/factory/`: `CanvasBlockUIProviderTests.java` and `CanvasStickyUIProviderTests.java`: the same for the canvas.
  - From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/ImageFactoryTests.java`: `getScaledSize` (800 by 600 at 400 gives 400 by 300; 790 by 600 at 60 gives 60 by 46; 20 by 20 at 60 stays 20 by 20).
  - From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/diagram/DiagramImageFigureTests.java`: the default size is the image's size; the border colour.
- L1 Unit, new: the group's tab for a short and a long name; the note's corner; the actor's lines for 75 by 100.
- L2 Parity, with `FigureSheet` (RND-03): every piece of the three views of `objects` against ours, within RND-03's limit.
- Not compared: the corpus views with text (`reports-test`, the four `canvas-` models, `model_zipped`, `Archisurance`); they are looked at in the click-through only.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code, the model `objects` and its reference output are merged to `dev`, and the click-through passes.
