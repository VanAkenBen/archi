# RND-11 The Manhattan router

Milestone: M2 · Depends on: RND-10 · Introduces: the Manhattan router

## 1. Goal

A view can ask for the Manhattan router instead of the bendpoint router. Its connections then run in horizontal and vertical pieces only, and lines that would lie on top of each other are moved two units apart. Nothing of such a route is stored in the file: it is computed every time, by a Draw2D class that is not in this repository. This spec ports that class, so the lines of such a view run where the Java app draws them.

## 2. Click-through test

There is no window yet. As in RND-10, the picture test draws our routes in magenta on top of the Java app's pictures.

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ManhattanRoutePictureTests`. It passes and writes pictures to `.derived/pictures/RND-11/manhattan/<view id>.png`.
2. Open the picture of the view "Directions". Every magenta line is made of horizontal and vertical pieces and lies on the Java app's line, apart from the rounded bends and the line jumps.
3. Open the picture of the view "Shared rows". Where several connections run between the same two columns of objects, their middle pieces are two units apart, in the same order as in the Java picture.
4. Open the picture of the view "Bendpoints ignored". The connection that has bendpoints in the file runs as if it had none.

## 3. Data model

In `ArchimateRendering`:

- `ManhattanRouter`: routes the connections of one view, one after the other. It keeps the rows and columns that earlier connections took, so it lives for one pass over a view. It returns the `ConnectionRoute` of RND-10.

## 4. Java reference

**Source read.** `org.eclipse.draw2d.ManhattanConnectionRouter`, with `AbstractRouter` and `geometry/Vector`, in the public `eclipse-gef/gef-classic` repository at commit `7568567bac6441a77ac6b4bfeb3aec868a191f5e` (see RND-10 for why that commit), checked against the compiled class in the Draw2D jar of the installed Archi 5.12.1.

Archi's side, under `com.archimatetool.editor/src/com/archimatetool/editor/diagram/editparts/`:

- `AbstractDiagramPart.java`: `connectionRouterType` 2 (`IDiagramModel.CONNECTION_ROUTER_MANHATTAN`) puts one `ManhattanConnectionRouter` on the view's connection layer.
- `DiagramConnectionEditPart.java`: under this router the stored bendpoints are not read, and they stay in the file.

**Ends.** The anchors are those of RND-10. The start is the source anchor's location for the target anchor's reference point; the end is the target anchor's location for the source's reference point.

**Direction at an end**, `getDirection(rect, p)`, with `rect` the bounds of the anchor's owner and `p` the end point:

1. Start with left and `distance = |rect.x - p.x|`.
2. If `|rect.y - p.y| <= distance`: up, and that becomes the distance.
3. If `|rect.bottom - p.y| <= distance`: down, and that becomes the distance.
4. If `|rect.right - p.x| < distance`: right.

So on a tie up wins over left, down over up, and right only wins when it is strictly nearer.

**Positions.** `S` and `E` are the start and end, `A` their average, `D = E - S`, `sN` and `eN` the two directions as unit vectors; all in doubles. "Out from S" below means `|sN · (S + 10 * sN)|`: the coordinate ten units from the start along its direction. It is an absolute value, so it is wrong for negative coordinates; that is ported as it is. "The average" means `A.y` when the next piece is horizontal and `A.x` when it is vertical.

The list starts with `S.y` if `sN` is horizontal, else `S.x`. Then:

- `sN` and `eN` at right angles (`sN · eN = 0`): if `sN · D >= 0` and `eN · D <= 0`, nothing is added and the line has one bend. Otherwise two positions: first out from S if `sN · D < 0`, else the average; then out from E if `eN · D > 0`, else the average.
- Same direction (`sN · eN > 0`): one position, out from S if `sN · D >= 0`, else out from E.
- Opposite directions (`sN · eN < 0`): if `sN · D < 0`, three positions: out from S, the average, out from E. Otherwise only the average.

The list ends with `E.y` if the next piece is horizontal, else `E.x`. Horizontal and vertical alternate with every position added.

**From positions to points**, `processPositions`. The positions become integers by cutting off the fraction. With `pos` the list with the start's other coordinate in front and the end's other coordinate behind, the points are `S`, then for `i` from 2 to the last but one a point `(pos[i - 1], pos[i])` or `(pos[i], pos[i - 1])` in turn, then `E`. Every `pos[i]` except the last one used is first moved to a free row or column:

- `getRowNear(r, n, x)`, with `n = pos[i - 2]` and `x = pos[i + 2]`. `min` and `max` are the smaller and larger of `n` and `x`. If `min > r` then `max = min` and `min = r - (min - r)`. If `max < r` then `min = max` and `max = r + (r - max)`.
- If `r` is odd, `r` becomes `r - 1`: rows are even numbers.
- Try `r`, then `r + 2`, `r - 2`, `r + 4`, `r - 4` and so on, while the step is smaller than `r`. A row that no connection has taken is taken and returned. A taken row at or below `min` returns that row plus 2, one at or above `max` returns it minus 2, both without taking anything.
- If nothing was returned, `r` itself is returned and not taken. That is always the case for `r <= 0`.
- Columns work the same way, with their own set.

**State and order.** The taken rows and columns belong to the router of one view and are shared by all its connections. A connection routed earlier keeps its row. The order is the one of RND-10, section 4; the reference pictures decide.

**Not checked:** a connection from an object to itself, and a connection that ends on a connection, under this router. For an end that is a connection, `rect` is the connection figure's bounds; RND-10's assumption about those bounds applies.

**Different on purpose**

- Routes are computed at 100 %, in view coordinates, as in RND-10.
- All connections of a view are routed in one pass with an empty set of rows and columns. The Java app frees and takes rows again whenever one connection is routed again, so after editing its rows can differ from a fresh load. The reference pictures are of a fresh load.
- The licence question of RND-10 applies to this class too.

## 5. UI on macOS

None: no screen. Choosing the router for a view is CNV-06.

## 6. Automation

None.

## 7. File compatibility

Reads `connectionRouterType`; writes nothing. No model in the corpus uses the Manhattan router, so this spec adds the corpus model `manhattan.archimate`, written by hand, and its reference output from `scripts/reference.sh --model manhattan`. Every view has `connectionRouterType="2"`:

- "Directions": pairs of objects that give each of the cases above: at right angles with one bend and with three, same direction, opposite directions with one position and with three.
- "Shared rows": six connections between two columns of three objects, and four between two rows.
- "Bendpoints ignored": one connection with two bendpoints.
- "Negative": objects at negative coordinates.

## 8. Localization

None.

## 9. Tests

- L1 Unit. The Java tests have none for this router. New tests with values worked out by hand: `getDirection` for a point on each side and on each tie; the position list for each case above; `getRowNear` for a free row, a taken row, an odd row, a row at `min` and at `max`, and `r <= 0`; the points for one, two and three positions.
- L2 Parity: the line probe of RND-10 on every view of `manhattan`, at 95 % per connection. Samples within 14 units of a bend are skipped, so pieces shorter than 28 units are not judged; the test lists how many pieces that is.
- L4 Performance: a copy of `large` View 01 with the router set to Manhattan, made in the test, routes its 150 connections in under 20 ms on this Mac.

The builder's first step is to read `ManhattanConnectionRouter` and to confirm the order of routing on "Shared rows".

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
