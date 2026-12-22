# RND-02 Text layout

Milestone: M2 · Depends on: RND-01, FND-03 · Introduces: text laid out by the system, with its own line breaks (D-12); alignment and text position

## 1. Goal

A label is laid out by Core Text. The system breaks the lines; this spec puts the block of lines in the label's box with the object's alignment (left, centre, right) and position (top, centre, bottom), and draws it through the drawing interface of RND-01. It also measures one line of text, which the group tab, the sketch actor, the connection labels and the legend need later. Draw2D's wrapping rules are not ported (D-12), which keeps this spec small.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter TextLayoutTests`. It passes and prints the paths of three pictures.
2. Open `.derived/pictures/RND-02/positions.png`. Nine boxes of 120 by 55 hold the label "Customer Information Service": left, centre and right across, top, centre and bottom down. In each the text keeps 4 units from the edges and breaks between words.
3. Open `.derived/pictures/RND-02/Archisurance-3999.png` next to `native/Reference/5.12.1/Archisurance/views/3999.png` ("Business Product View"). The test drew only a thin outline of each object's box and its label.
   - The boxes are where the Java app has them.
   - The labels are in the system font and break between words. The Java app cuts "Customer Information Service" inside "Information"; this picture does not. That is as decided (D-12).
4. Open `.derived/pictures/RND-02/Archisurance-3965.png` next to `native/Reference/5.12.1/Archisurance/views/3965.png` ("Organisation Tree View"). The thirteen labels are in Arial 8, the font the file gives them, and smaller than the labels of step 3.

## 3. Data model

In `ArchimateRendering`:

- `TextLayout`: made from a text, a `ViewFont`, a box, the two margins, an alignment and a position. It gives the lines, each with its text and baseline point, and the size of the block. It draws itself into a `Graphics` in an `RGB`, clipped to the box.
- `TextLayout` also gives the width of a text on one line.
- `ViewFont` gains its line height and its leading.

Alignment and position are the values the model already holds (MDL-02); nothing is added to the model.

## 4. Java reference

- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/AbstractTextControlContainerFigure.java`: the label of a figure is a Draw2D `TextFlow` in a `FlowPage`, in a wrapper with a grid layout. Margins from `getTextControlMarginWidth()` and `getTextControlMarginHeight()`, both 4. The box from `calculateTextControlBounds()`; without one, the whole figure.
- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/TextPositionDelegate.java`: turns the position and the alignment into the place of the page in its grid cell.
- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/AbstractLabelFigure.java`: a Draw2D `Label`, one line, used by the sketch actor.
- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/diagram/NoteFigure.java`, `com.archimatetool.canvas/src/com/archimatetool/canvas/figures/CanvasBlockFigure.java` and `com.archimatetool.canvas/src/com/archimatetool/canvas/figures/CanvasStickyFigure.java`: the same `TextFlow`, with another wrap style.
- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/diagram/GroupFigure.java`: asks for the width of the text on one line (`FigureUtilities.getTextExtents`) and for the font's height and leading.
- `com.archimatetool.model/src/com/archimatetool/model/ITextAlignment.java`: left 1, centre 2, right 4. `com.archimatetool.model/src/com/archimatetool/model/ITextPosition.java`: top 0, centre 1, bottom 2.
- `com.archimatetool.editor/src/com/archimatetool/editor/preferences/PreferenceInitializer.java`: `archimateFigureWordWrapStyle`, default 1.
- Draw2D's text classes and its grid layout are not in this repository.

Behaviour that must match:

- The text lies in the box minus the margin on each of the four sides.
- Alignment places every line left, centred or right in that area.
- Position places the block of lines at the top, in the middle or at the bottom of that area.
- A line break in the text starts a new line.
- Text is drawn in the object's font colour, and in black when it has none (`setFontColor`), also in the dark appearance.
- Text is clipped to its box. A block taller than the area starts at the top, whatever the position. Assumed from Draw2D's grid layout, which gives a child no more than its cell and never a negative offset; it is not in this repository.
- An empty text draws nothing and has no size.

Different on purpose:

- Where lines break (D-12). Core Text breaks between words, and inside a word only when the word alone is wider than the area. The Java app's three wrap styles are not built, nor is its setting; [text-layout.md](../../research/text-layout.md) §7 leaves the setting to APP-04.
- The font and its size (RND-01; D-12, D-14).
- So a label can take a line more or less than in the Java app, and a long label can be clipped where the Java app shows it whole, or the other way round. Boxes come from the file and do not change (text-layout.md §2, point 7).

## 5. UI on macOS

None: no screen.

## 6. Automation

None.

## 7. File compatibility

Nothing is read or written. The text, the font string, the alignment and the position stay in the model as they were read.

## 8. Localization

None.

## 9. Tests

- L1 Unit, `TextLayoutTests`, with a font every Mac has (Helvetica 12), so the numbers hold on any machine:
  - a short text is one line; the same text in a narrow box is two;
  - the nine combinations of alignment and position put the block where section 4 says, to within half a unit;
  - margins of 4 and of 10;
  - a line break in the text; an empty text; a box narrower than its margins;
  - a block taller than its box starts at the top and is clipped;
  - the width of one line grows with its text.
- No Java test is carried over: the Java tests of text controls test Draw2D objects.
- L2 Parity: none. Where the Java app breaks a label is not followed (D-12), so label text is never compared with the reference pictures, in this spec or in a later one. What stays comparable is the box of each label, which comes from the file.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
