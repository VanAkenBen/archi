# RND-01 Drawing interface, colours and fonts

Milestone: M2 · Depends on: MDL-08, FND-04 · Introduces: the drawing interface; the Core Graphics back end; colour values; the font to draw with: the system font by default, a file's own font as stored (D-12)

## 1. Goal

Everything that draws a view draws through one small interface: figures, connections, labels and the legend. The screen and PNG (EXP-01), and later PDF and SVG (EXP-02), then come from the same code. This spec defines that interface and its Core Graphics back end, and adds the two values every figure needs: a colour, with the Java app's colour arithmetic, and the font a label is drawn with. No figure is drawn yet; RND-02 and RND-03 build on this.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateRenderingTests`. It passes and prints the path of one picture.
2. Open `.derived/pictures/RND-01/sample.png`. On a white background it shows:
   - three squares with a solid, a dashed and a dotted outline;
   - a square filled from yellow at the top to white at the bottom;
   - a blue square at half opacity over a black bar, which shows through it;
   - a red circle cut off by a square clip;
   - one line of text in the system font and one in Arial 8 bold.
3. Zoom in in Preview. Lines and text are sharp: the picture has 2 pixels per unit, as the Java app's reference pictures have.
4. Read the test's output for the fonts of two corpus models. `Archisurance`: Arial 8 and Arial 14 are used as stored. `canvas-swot`: Segoe UI at 11.25 and 9.75 is not on this Mac and is reported as the system font at 11.25 and 9.75 points.

Nothing of the Java app can be put beside this yet. The first comparison is in RND-03.

## 3. Data model

In the `ArchimateRendering` target, which uses Core Graphics and Core Text and neither AppKit nor SwiftUI:

- `Graphics`: the drawing interface, named after Draw2D's. Coordinates are view units, origin at the top left, y going down. Its operations:
  - save and restore the state (clip and translation), and translate;
  - clip to a path;
  - fill a path with an `RGB` or with a linear gradient (two points, two colours), at an alpha of 0 to 255;
  - stroke a path with an `RGB`, an alpha, a line width that may be a fraction, a dash pattern, and a flat or a round cap;
  - draw an image (`CGImage`) into a rectangle, at an alpha;
  - draw one line of text at a baseline point, in a `ViewFont` and an `RGB`.
- Paths are `CGPath`. One helper adds an arc the way SWT's `Path.addArc` does (section 4).
- `CGGraphics`: the back end, drawing into a `CGContext`: a bitmap, a PDF page or a view's own context.
- `RGB`: red, green and blue, each 0 to 255. It reads and writes `#rrggbb` and gives the darker, lighter and derived line colour.
- `ViewFont`: the font a label is drawn with, made from the `FontString` of a diagram object or connection (`ArchimateModel`, FND-03), or from none.

Pictures that tests write go to `.derived/pictures/<spec id>/` (Assumed: `.derived/` is already ignored by git and cleaned by `/clean`).

## 4. Java reference

- `com.archimatetool.editor/src/com/archimatetool/editor/ui/ColorFactory.java`: colour strings and colour arithmetic.
- `com.archimatetool.editor/src/com/archimatetool/editor/ui/FontFactory.java`: the font of a view.
- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/FigureUtils.java`: gradients, ovals as paths, the dash scale.
- `com.archimatetool.editor/src/com/archimatetool/editor/preferences/PreferenceInitializer.java`: `antiAlias` on, `defaultViewFont` empty, `fontScaling` off.
- Draw2D's `Graphics` and SWT's `Path` are not in this repository. What Archi asks of them was counted in the figure classes under `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/`, `com.archimatetool.editor/src/com/archimatetool/editor/diagram/sketch/figures/` and `com.archimatetool.canvas/src/com/archimatetool/canvas/figures/`.

Colours that must match:

- A colour string is `#` and six hex digits, seven characters in all (`convertStringToRGB`). Anything else, a missing string included, gives no colour, and the caller uses its default.
- Written as `#` and two lowercase hex digits per channel (`convertRGBToString`).
- Darker (`getDarkerColor`): each channel × 0.9, cut to a whole number. (10, 100, 200) gives (9, 90, 180). A factor below 0 or above 1 counts as 1.
- Lighter (`getLighterColor`): each channel ÷ the factor, cut, at most 255 and at least 2. (10, 100, 200) at 0.9 gives (11, 111, 222).
- Derived line colour (`getDerivedLineColor`): each channel × 0.7, cut.
- Java computes these in 32-bit floats. Use `Float`, so a value is cut the same way.
- Alpha is 0 to 255, set apart for a fill and for a line.

Drawing that must match:

- Every call the figures make becomes a path that is filled or stroked: path fills 64 and path strokes 92, rectangles 82, lines 61, ovals 36, polygons 22, round rectangles 16.
- `Path.addArc(x, y, width, height, start, sweep)`, 55 uses: the arc of the ellipse inside that rectangle; angles in degrees, 0 at three o'clock, positive counter-clockwise as seen on screen. If the path already has a current point, a straight line joins it to the start of the arc. The cylinder and the event shape rely on that.
- A round rectangle takes the full width and height of its corner ellipse: `fillRoundRectangle(rect, 20, 20)` has corners of radius 10.
- A dash pattern is a list of lengths in view units, on then off. One value means on and off are equal. Line widths may be fractions (1.2, 1.5, 2).
- Line caps are flat unless a figure asks for round. Joins are mitred.
- A gradient (`FigureUtils.createGradient`) runs between two points, from one colour to a second, with one alpha for both.
- An image is scaled into its rectangle with high-quality interpolation.
- Antialiasing is always on: `antiAlias` is on by default and every figure turns it on itself.
- Paths are filled with the even-odd rule, SWT's default; no figure sets another. Core Graphics defaults to the other rule, so the back end asks for even-odd. SWT is not in this repository: confirm the default when building, with a path that overlaps itself.

Fonts:

- `FontFactory.getViewFont(string)`: a missing, blank or unreadable string gives the default view font; any other string gives the font it names.
- The Java default is Lucida Grande 12 on a Mac (`getDefaultViewOSFontData`), or the user's own (`defaultViewFont`). With `fontScaling` on, every height is × 96/72.
- Here (D-12, D-14, [text-layout.md](../../research/text-layout.md) §2):
  - No font string, or one that `FontString` refuses: the system font at the system's standard size, 13 points on this Mac.
  - A font string: the font of that name at the stored height in points, not scaled, bold and italic from its style.
  - A named font this Mac lacks: the system font at the stored height and style. Core Text hands back another font without saying so, so compare the family name it returns with the name asked for.
- Assumed: the system font comes from Core Text as the system UI font at its default size. If that size turns out not to follow the system's text size setting (text-layout.md §6, not checked), the app passes the size in.

Different on purpose:

- The default font and its size (D-12, D-14). No font scaling (D-14). No default font of the user's own: text-layout.md §7 leaves that to APP-04.
- Every operation carries its own colour, alpha and line settings. Draw2D keeps them as state between `pushState` and `popState`, where a figure can leave one behind.
- No colour or font registry. SWT needs them to free native resources.
- No XOR mode (the marquee, CNV-19) and no dash scale: `FigureUtils.getLineDashScale` is a Windows workaround.
- Colours inside a view are fixed values. They do not follow the dark appearance or increased contrast (D-9).

## 5. UI on macOS

None: no screen. Assumed (P6, until FND-04 is decided): the canvas view hands its own `CGContext` to `CGGraphics`, so the screen uses this back end too. If FND-04 chooses otherwise, only the back end changes.

## 6. Automation

None.

## 7. File compatibility

Nothing is read or written. Colour strings and font strings stay in the model as they were read, also when a colour is unreadable or a font is missing.

## 8. Localization

None.

## 9. Tests

A new test target `ArchimateRenderingTests`. It also uses `ArchimateIO`, to load corpus models.

- L1 Unit, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/ColorFactoryTests.java`: `testConvertStringToRGB`, `testConvertRGBToString`, `testGetDarkerColor`, `testGetLighterColor`. The tests of the colour registry and of the user's default colours are not carried over.
- L1 Unit, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/FontFactoryTests.java`: `getFont_IsDefault` and `getViewFont_Null` (no string, an empty one or a bad one gives the default font) and `getViewFont` (Arial 11 gives Arial 11). The scaling tests are dropped (D-14).
- L1 Unit, new: the six font strings of the corpus resolve as in click-through step 4; the arc helper against known points, also when the path has a current point; the back end drawn into a bitmap: the exact colour at the centre of a solid fill, an alpha blend, a clip, a dash.
- L2 Parity: none. Nothing the Java app draws is drawn yet.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
