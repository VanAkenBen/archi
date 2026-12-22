# RND-10 Anchors, bendpoints and the fan router

Milestone: M2 · Depends on: RND-03, RND-09 · Introduces: anchors; relative bendpoints; the fan router; self-connections; connection to connection

## 1. Goal

For every connection on a view that uses the bendpoint router, which is the default, work out the points its line runs through: where it leaves the source, each bendpoint, where it reaches the target. The file stores only the bendpoints, as offsets. Everything else is computed, by Draw2D code that is not in this repository. This spec ports that code, so a line runs where the Java app draws it. Connections between the same two objects fan out, a connection can start or end on another connection, and a connection from an object to itself runs through its stored bendpoints. Drawing the line is RND-09. The Manhattan router is RND-11.

## 2. Click-through test

There is no window yet. The spec's picture test draws our routes in magenta, one pixel wide, on top of the Java app's pictures.

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ConnectionRoutePictureTests`. It passes and writes pictures to `.derived/pictures/RND-10/<model>/<view id>.png`.
2. Open `.derived/pictures/RND-10/Archisurance/4165.png` (Actor Cooperation view, 13 connections with bendpoints). Every magenta line lies on a line of the Java app from end to end, apart from the rounded bends and the line jumps.
3. Open `large/id-51ea41ae36fc07eaee9750b25ef9857b.png` (View 02). Three pairs of objects are joined by more than one connection: the later ones bend away from the first, on the same side as in the Java picture.
4. Open `testCopySnapshot/fc8a98df.png`. The connections that end on another connection end at the middle of that connection.
5. Open the views of the new model `routes`: a connection from an object to itself makes a loop to the right and below, and lines meet rounded shapes and the junction on their outline.

## 3. Data model

In `ArchimateRendering`. All coordinates are integers in view coordinates: a nested object's position is added to its parents'.

- `ConnectionAnchor`: where a connection meets its end. Three kinds: orthogonal (a box and its corner size), ellipse (a box), connection midpoint (the points of the other connection). It gives a reference point, and a location for a reference point.
- `RelativeBendpoint`: the two stored offsets and a weight; gives its location for the two reference points.
- `BendpointRouter` and `FanRouter`: the two steps that turn a view's connections into routes.
- `ConnectionRoute`: a connection and its list of points.
- A function that returns the three bendpoints of a new self-connection, for CNV-05 and CNV-21.

## 4. Java reference

**Source read.** Archi builds against a fork of GEF (`com.archimatetool.editor.product/archi.target`, `p2-gef/archi-3.29`). The Draw2D classes were read in the public `eclipse-gef/gef-classic` repository at commit `7568567bac6441a77ac6b4bfeb3aec868a191f5e`, the commit named in the manifest of `org.eclipse.draw2d_3.23.100.202612081039.jar` inside the installed Archi 5.12.1, and checked against the compiled classes in that jar. Read: `BendpointConnectionRouter`, `AbstractRouter`, `AutomaticRouter`, `FanRouter`, `RelativeBendpoint`, `ChopboxAnchor`, `AbstractConnectionAnchor`, `EllipseAnchor`, `RoundedRectangleAnchor`, `geometry/PointList`, `geometry/Point`, `geometry/PrecisionPoint`. GEF's own edit part classes were not read.

Archi's classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/editparts/AbstractDiagramPart.java`: the router per view.
- `diagram/editparts/DiagramConnectionEditPart.java`: bendpoints.
- `diagram/editparts/AbstractConnectedEditPart.java`, `LeafEditPart.java`, `ArchimateRelationshipEditPart.java`: which anchor.
- `diagram/editparts/OrthogonalAnchor.java`, `LineConnectionAnchor.java`.
- `diagram/figures/elements/JunctionFigure.java`, `diagram/figures/RoundedRectangleFigureDelegate.java`, `diagram/figures/connections/RoundedPolylineConnection.java`.
- `diagram/commands/CreateDiagramConnectionCommand.java`: self-connections.
- `preferences/PreferenceInitializer.java`: the defaults.

**Which router.** `connectionRouterType` 2 is the Manhattan router (RND-11). Every other value gives a `FanRouter` in front of a `BendpointConnectionRouter`.

**Which anchor.** `USE_ORTHOGONAL_ANCHOR` is on by default, so the reference pictures use it:

- Every object uses `OrthogonalAnchor`, at both ends.
- A junction uses `EllipseAnchor` (`LeafEditPart.canUseOrthogonalAnchor()` is false).
- A connection that is an end uses `LineConnectionAnchor`. Only ArchiMate connections can be an end.

**Reference point.** Orthogonal: the centre of the owner's box, `x + width / 2`, `y + height / 2`, integer division. Ellipse and connection midpoint: the centre of the owner figure's bounds.

**Bendpoint router.** The points are: start, each bendpoint, end.

- No bendpoints: start is the source anchor's location for the target's reference point; end is the target anchor's location for the source's reference point.
- With bendpoints: start is the source anchor's location for the first bendpoint; end is the target anchor's location for the last one.

**Relative bendpoint.** For bendpoint `i` of `n`, counted from 0, the weight is `(i + 1) / (n + 1)` as a 32-bit float. With `a1` and `a2` the reference points of the source and target anchors, `d1` the stored start offset and `d2` the stored end offset, each axis is `(a1 + d1) * (1 - w) + w * (a2 + d2)` in doubles. It becomes an integer by `floor(value + 0.000000001)`.

**Orthogonal anchor**, `getLocation(reference)`:

1. `box` is the owner's bounds, `remote` the bounds of the figure at the other end. `right` is `x + width`, `bottom` is `y + height`.
2. If the reference lies in the 5 by 5 square at the centre of `remote` (`remote` shrunk by `(width - 5) / 2` and `(height - 5) / 2`), it is the other figure's centre and not a bendpoint. It is then replaced: `x = (max(remote.x, box.x) + min(remote.right, box.right)) / 2`, and the same for `y`. Two boxes that overlap on one axis are so joined by a straight horizontal or vertical line.
3. `corner` depends on the element's type and its figure type (`getCornerDimension`):
   - 20 by 20, the arc of `RoundedRectangleFigureDelegate`, for figure type 0 of every process, function, interaction, service and event, and of the capability, course of action, value stream and work package;
   - `min(height, width * 8 / 10)` by `height` for figure type 1 of a service (`ServiceFigureDelegate.getArc`);
   - the whole size for figure type 1 of a value, which is drawn as an ellipse;
   - 0 by 0 for everything else: every other type, the other figure type of the types above, and every object that is not an ArchiMate element.
4. The reference is placed on the x axis: left of the box, in the left corner (`< box.x + corner.width / 2`), middle, right corner, or right of the box. On the y axis likewise: above, top corner, centre, bottom corner, below.
5. Middle and above gives `(reference.x, box.y)`; middle and below `(reference.x, box.bottom)`; left and centre `(box.x, reference.y)`; right and centre `(box.right, reference.y)`.
6. Outside at a corner (left and above, and the three like it) gives the point at 45 degrees on the corner arc: `box.x + corner.width / 2 - (int)(cos(π/4) * corner.width / 2.0)`, and so on. With no corner that is the box's corner.
7. A corner on one axis and outside on the other follows the arc with `acos` or `asin`, as the eight cases in the source have it.
8. A reference inside the box, which is every other combination: `x` is the left edge if the reference is left of the centre, the right edge if right of it, the centre if equal; `y` likewise.

**Ellipse anchor.** `r` is the bounds moved by (-1, -1) and grown by (1, 1). `ref` is the reference minus the centre of `r`. If `ref.x` is 0 the point is `(reference.x, r.bottom or r.y)`; if `ref.y` is 0 it is `(r.right or r.x, reference.y)`. Otherwise `k = ((float)(ref.y * r.width) / (ref.x * r.height))²` and the point is the centre plus `((int)(r.width * ±0.5 / sqrt(1 + k)), (int)(r.height * ±0.5 / sqrt(1 + 1 / k)))`, the signs those of `ref`.

**Connection midpoint.** `PointList.getMidpoint()` of the other connection's points, whatever the reference: with an odd number of points the middle point, with an even number the sum of the two middle points times 0.5, rounded down. It is not the middle of the line's length. A connection is routed after the connections it ends on. The reference point of such an end is the centre of the connection figure's bounds: the box around its points, grown by half the line width, by its line ends and label, and then by 10 on every side while line jumps are on.

**Fan router.** It runs after the bendpoint router and only touches connections that came out with exactly two points.

- Two connections collide when they join the same two anchors, in either direction. Anchors are equal when they have the same owner.
- The `k`-th connection routed for a pair, counted from 1, gets one extra point. `k = 1` stays straight.
- `mid = ((start.x + end.x) / 2, (start.y + end.y) / 2)` in integers. If start equals end nothing happens.
- With `dx = start.x - end.x` and `dy = start.y - end.y`: if `|dx| > |dy|` the start is west of the end when `dx < 0`, else east; otherwise north when `dy < 0`, else south. The ray is `end - start` when south or east, else `start - end`.
- `sx = 10 * ray.x / length * (k / 2)` and `sy = 10 * ray.y / length * (k / 2)`, with `k / 2` an integer division. The separation is 10.
- The new point is `(mid.x - sy, mid.y + sx)` for even `k` and `(mid.x + sy, mid.y - sx)` for odd `k`, made integer by `floor(value + 0.000000001)`. It is inserted between start and end unless it equals `mid`.
- So the second and third connection bend 10 to either side, the fourth and fifth 20.

**Order.** `k` is the order in which the connections were first routed. *Inferred, GEF's edit parts not read:* the view's objects are walked depth first in child order; for each object its children come first, then its source connections in list order, then its target connections that do not exist yet. The reference pictures decide (section 9).

**Self-connection.** There is no special drawing. When one is created, or a connection is reconnected to its own source and has no bendpoints, three bendpoints go into the file: with `w = max(100, (int)(0.6 * source width))` and `h = max(60, (int)(0.6 * target height))`, a width of -1 counting as 100 and a height of -1 as 60, they are `(w, 0)`, `(w, h)` and `(0, h)`, each as both the start and the end offset. A self-connection without bendpoints has both ends at the centre of its box and nothing is seen.

**Different on purpose**

- Routes are computed once, at 100 %, in view coordinates; zoom only scales the drawing. The Java app computes anchors in zoomed coordinates, so its rounding changes with the zoom. The reference pictures are at 100 %.
- A view's routes are computed from scratch in the order above. Draw2D's listeners, which move a connection to the end of its group when it is routed again, are not ported.
- *Assumed:* the anchors that are only used when `USE_ORTHOGONAL_ANCHOR` is off are left out: the chop-box, the rounded rectangle, and the shifted anchors of the tabbed group and grouping (`GroupFigure`, `GroupingFigure`). Nothing in the reference output uses them.
- *Assumed:* for the reference point of an end that is a connection, the box is taken around the points only. Its label is sized from text, which differs here (D-12).
- The ported Draw2D code is under the Eclipse Public License 2.0; this repository is under the MIT licence. What that means for a ported file is a question for the owner and is not settled here. Each ported class goes in its own file with a header that names its Draw2D source.

## 5. UI on macOS

None: no screen.

## 6. Automation

None.

## 7. File compatibility

Reads bendpoints and `connectionRouterType`; writes nothing. This spec adds the corpus model `routes.archimate`, written by hand, and its reference output from `scripts/reference.sh --model routes`. Its views: objects in every relative position, also overlapping on one axis; shapes with rounded corners, a Value as an ellipse and a junction; one, two and three bendpoints; two to five connections between one pair, in both directions; a self-connection with the three bendpoints above and one without; connections that start and end on connections.

## 8. Localization

None.

## 9. Tests

- L1 Unit. The Java tests have none for anchors, bendpoints or routers. New tests with values worked out by hand from the formulas above: every placement of the orthogonal anchor, with and without a corner; the replaced reference; the ellipse anchor on and off the axes; bendpoint weights for one, two and three bendpoints and the rounding; the midpoint for two, three and four points; the fan for `k` from 1 to 5 in each of the four directions; the self-connection sizes for -1, a small and a large box. One case is confirmed by a Java test: on `testmodel1`, view `09cc5e51`, the bendpoint (516, 285 / 516, 177) between boxes at (12, 24, 120, 55) and (12, 132, 120, 55) lies at (588, 336), which is what the extent in `testGetDiagramExtents_WithConnections` (`tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/util/DiagramImageFactoryTests.java`) follows from.
- L2 Parity, the line probe. For every connection in a view, walk our route in the Java picture (2 pixels per unit) and count the sample points that have a pixel of the connection's line colour within 1 unit across the line and 3 units along it (for dashes). Samples within 14 units of a bendpoint are skipped (rounded bends). At least 95 % of a connection's samples must hit; the test lists the connections that fall short. A connection between an object and an object directly nested in it is left out: the Java app does not draw it (RND-15). Run on all 17 views of `Archisurance`, `testmodel1`, `testCopySnapshot`, `testDeleteHandler`, `testFindReplace`, `modelimporter-test`, `reports-test`, the two pictured views of `large`, `connections` (RND-09's model, which has no text) and `routes`. The same test writes the pictures of section 2.
- L4 Performance: routing the 20 views of `large` (3,000 connections) takes under 100 ms on this Mac.

The builder's first step is to read the Draw2D classes named above and to confirm the order of routing on `large` View 02 and `routes`.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
