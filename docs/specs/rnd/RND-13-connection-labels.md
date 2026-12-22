# RND-13 Connection labels

Milestone: M2 · Depends on: RND-02, RND-10, RND-12 · Introduces: label positions and backgrounds

## 1. Goal

A connection can show a label: its name, or the result of its label expression. This spec decides what the text is, where its rectangle goes (at the middle of the line, or near the source or the target end, with an offset to one side) and how label and line go together: the line is cut out under its own label, the label gets a filled background, or the text is simply drawn over the line. The text itself is laid out by the system (RND-02, D-12), so a label can be a little wider or narrower than in the Java app. Where it is attached to the line is the same.

## 2. Click-through test

There is no window yet. The spec's picture test draws each view in a plain way: the outline of every object, every connection with its line and ends (RND-09, RND-10) and its label.

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ConnectionLabelPictureTests`. It passes and writes pictures to `.derived/pictures/RND-13/<model>/<view id>.png`.
2. Open `.derived/pictures/RND-13/Archisurance/4165.png` next to `native/Reference/5.12.1/Archisurance/views/4165.png` (Actor Cooperation view).
3. "call" and "write" sit on their lines at the left, at the same place as in the Java picture, and the line stops just before the text and goes on just after it.
4. "confirmation" and "payment", at the bottom right, sit on the bend of their line, as in the Java picture.
5. A dashed line of another connection that crosses a label is not cut.
6. Open the views of the new model `connection-labels` next to their Java pictures. Labels at the source and at the target end sit beside the end of the line on the same side as in the Java picture; labels set to above, below, left and right of the middle sit on that side; a label of two lines is centred.
7. The fonts differ from the Java pictures, and a label can be a few points wider. That is as decided (D-12).

## 3. Data model

In `ArchimateRendering`:

- `ConnectionLabel`: the text, font, colour and alignment of a connection's label and its rectangle. No label when the text is empty.
- `ConnectionLocator` and `ConnectionEndpointLocator`: the two rules that place a rectangle of a given size on a route.
- `ConnectionLabelStyle`: transparent, opaque or clipped. One switch for the whole renderer, default clipped. It goes in with every drawing, next to the two switches of RND-09 (rounded bends, line jumps).

Read from the model, nothing added: `textPosition` (0 source, 1 middle, 2 target; default 1), the features `nameVisible` (default true) and `textRelativePosition` (default 2), `textAlignment`, `font`, `fontColor`.

## 4. Java reference

Archi's classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/figures/connections/AbstractDiagramConnectionFigure.java`: text, locator, the three backgrounds.
- `diagram/figures/connections/IDiagramConnectionFigure.java`: the constants 0 transparent, 1 opaque, 2 clipped.
- `preferences/PreferenceInitializer.java`: `CONNECTION_LABEL_STRATEGY` is clipped by default.
- `com.archimatetool.model/src/com/archimatetool/model/IDiagramModelConnection.java`: positions and features.

Draw2D, read in `eclipse-gef/gef-classic` at the commit named in RND-10: `ConnectionLocator`, `ConnectionEndpointLocator`, `AbstractLocator`. `AbstractLocator.getNewBounds` was checked against the compiled class in the installed Java app.

**Text.** If `nameVisible` is false the text is empty. Otherwise it is the label expression rendered with the trimmed name as default (RND-12). An ArchiMate connection's name is its relationship's name. An empty text gives no label.

**Size.** The label does not wrap: lines break only where the text has a line break. Its size is the size of that text in its font. The font is the connection's own, else the default (RND-01); the colour is `fontColor`, else black; lines are aligned by `textAlignment`, centred by default.

**Middle** (`ConnectionLocator`, alignment middle). The reference point comes from the route's points, not from its length:

- An odd number of points: the middle point, so with one bendpoint the label sits on the bend.
- An even number: with `p1` and `p2` the two middle points, `(p1.x + (p2.x - p1.x) / 2, p1.y + (p2.y - p1.y) / 2)`, integer division.

The rectangle is centred on it: `x = ref.x - width / 2`, `y = ref.y - height / 2`. Then `textRelativePosition` moves it, with a gap of 5: north (bit 1) `y -= height / 2 + 5`; south (4) `y += height / 2 + 5`; west (8) `x -= width / 2 + 5`; east (16) `x += width / 2 + 5`. North-east is 17, north-west 9, south-east 20, south-west 12. Centre is 2 and moves nothing.

**Source and target** (`ConnectionEndpointLocator`, `uDistance` 14, `vDistance` 4):

1. `p` is the end point of the route, `q` the point next to it. `B` is the bounds of the figure at that end.
2. The side of `B` that `p` is on: if `p.x` equals the centre's x, top when `p.y` is above the centre, else bottom. Otherwise compare the slope from the centre to `p` with the slope from the centre to the top-left corner: if it is not steeper, left when `p.x` is left of the centre, else right; if steeper, top or bottom.
3. For top and bottom, swap x and y of `p`, `q` and the size for the next steps, and swap back at the end.
4. `cos` is -1 for top and left, else 1. `tan = (q.y - p.y) / (q.x - p.x)`, 1 when `q.x` equals `p.x`, kept between -1 and 1.
5. The rectangle's corner is `x = p.x + 14 * cos + width * ((cos - 1) / 2)` and `y = (int)(p.y + cos * 14 * tan + 4)`.

So the label starts 14 units out from the object and 4 units beside the line.

**Background**

- Clipped: when the label has text, the connection's own line is drawn with the label's rectangle, grown by 1 to the left and to the right, cut out. The line ends are not cut. Lines of other connections are not cut.
- Opaque: the rectangle is filled before the text is drawn. *Not verified:* the fill is the colour the label inherits from the view's background; the default setting is clipped, so no reference picture shows it. *Assumed:* the view's background colour.
- Transparent: the text is drawn over the line.

The label is drawn after its own line. Connections are drawn in the order of RND-10, so a later connection's line crosses an earlier label.

**Bounds.** The rectangle is part of the connection's bounds, which EXP-01 uses for the size of a picture.

**What is still the same as in the Java app, and what is not.** The rectangle's size comes from the system's text layout and differs. What does not depend on the size is the same: for a middle label its centre, or with an offset the side that faces the reference point, 5 units from it; for an end label the corner nearest the end. Integer halving of an odd size can move these by one unit.

**Different on purpose:** the text layout and the default font (D-12, D-14). The licence question of RND-10 applies to the two locators.

## 5. UI on macOS

None: no screen. Whether a connection shows its label, and where, is edited in CNV-11. Whether the app gets a setting for the background is for APP-04, as for the switches of RND-09.

## 6. Automation

None.

## 7. File compatibility

Reads the attributes and features of section 3; writes nothing. The corpus has no connection with a label at an end or with an offset, so this spec adds the corpus model `connection-labels.archimate`, written by hand, and its reference output from `scripts/reference.sh --model connection-labels`. Its views: a label at the source and at the target for a line leaving each of the four sides of a box, straight and at a slant; the nine relative positions on a straight line and on a line with one and with two bendpoints; a label of two lines with each alignment; a label with its own font and colour; a connection with `nameVisible` false; a label set by a label expression.

## 8. Localization

None.

## 9. Tests

- L1 Unit. The Java tests have none for label placement. New tests with rectangles worked out by hand for fixed sizes (40 by 16 and 41 by 17): the middle reference point for two, three and four points; the nine relative positions; the end locator for each side of a box, for `tan` of 0, 0.5, 1 and above 1, at the source and at the target; the text for a hidden name, a blank name and an expression; the cut-out rectangle.
- L2 Parity. Text cannot be compared with the Java pictures (text-layout.md §4). The line probe of RND-10 runs again on `Archisurance` 4165 and on `connection-labels` with the clipping on, skipping samples inside our label rectangles grown by 8 units: the line outside the labels must still be there.
- The pictures of section 2 come from the same test run.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
