# RND-09 Connection lines and ends

Milestone: M2 · Depends on: RND-01 · Introduces: line style and ends per relationship; rounded bends; line jumps

## 1. Goal

A connection is drawn from a list of points: the line in the style of its relationship, the right end on each side, its bends rounded, and a small hop where it crosses another line. This spec draws a connection whose points it is given. Where those points lie is RND-10 and RND-11 (anchors, bendpoints, routers); the label is RND-13.

## 2. Click-through test

1. Run `scripts/reference.sh --model connections`. Windows of the Java app may flash by. `git status` shows no change: `native/Reference/5.12.1/connections/` already holds this output, with three pictures.
2. Run `swift test --package-path native/Packages/ArchimateKit --filter ConnectionFigureTests`. It passes and prints pairs of paths.
3. Open `.derived/pictures/RND-09/relationships.png` next to the Java app's picture of the view "Relationships" of `connections`. Eleven level lines, in the order of the table in section 4. Zoom in on both: each line has the same dashes and the same ends, in shape and in size.
4. Open `.derived/pictures/RND-09/variants.png` next to the picture of the view "Variants". The four kinds of access, the directed association, lines of width 2 and 3, a coloured line, the ends that a junction hides, and the plain connections with each kind of arrow and dash: the same in both.
5. Open `.derived/pictures/RND-09/bends-and-crossings.png` next to the picture of the view "Bends and crossings". Corners are rounded, less so between two short stretches. Where an upright line crosses a level one, the upright line makes a half circle to the right and the level line runs straight.
6. In steps 3 to 5 our lines need not start and end at the same pixel as the Java app's: the test places them by hand until RND-10.
7. Open `native/Reference/5.12.1/Archisurance/views/3761.png` ("Business Process View") as a check on a real view: the ball and filled triangle of an assignment, the hollow diamond of an aggregation, the dotted access with its open arrow, the hollow triangle of a realization.

## 3. Data model

In `ArchimateRendering`:

- `LineEnd`: none, filled triangle, hollow triangle, open arrow, half arrow, filled diamond, hollow diamond, ball; each with its size.
- `ConnectionStyle`: the dash and the two ends of a connection, worked out from its relationship or, for a plain connection, from its `type`.
- `ConnectionLine`: from the points of a connection and the points of the other connections of the view, the points to stroke: bends rounded and hops added.

Two switches go in with every drawing: rounded bends and line jumps. Both are on, as in the Java app. Assumed: they cannot be changed yet; a setting is for APP-04.

New corpus model `connections`, written by `scripts/generate-connections-model.py`, as `large` is. The corpus has no junction, no directed association, no access of kind 2 or 3 and few plain connections. Nothing in it has a name:

- View "Relationships": the eleven relationships, each between two boxes on one level.
- View "Variants": access 0 to 3; a directed association; line width 2 and 3; a line colour; a junction with `hideJunctionArrows` as the end of an assignment, a flow and a triggering; plain connections of `type` 0, 1, 2, 4, 8, 16, 32, 64, 128 and 1 + 8.
- View "Bends and crossings": lines with one, two and three bendpoints, some with short stretches; a level and an upright line that cross; two slanted lines that cross; three lines through one stretch.

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/`.

- `F/connections/RoundedPolylineConnection.java`: rounded bends and line jumps. `F/PolarPoint.java`: its angles.
- `F/connections/AbstractDiagramConnectionFigure.java`: line colour and width. `F/connections/AbstractArchimateConnectionFigure.java`: the junction rule.
- The eleven figures in `F/connections/`, named in the table. `F/connections/PathDrawnPolygonDecoration.java`: the diamond.
- `F/diagram/LineConnectionFigure.java`: the plain connection, also on sketch and canvas views.
- `com.archimatetool.model/src/com/archimatetool/model/IDiagramModelConnection.java` and `com.archimatetool.model/src/com/archimatetool/model/IAccessRelationship.java`: the constants.
- `com.archimatetool.editor/src/com/archimatetool/editor/preferences/PreferenceInitializer.java`: `lineCurves` and `lineJumps`, both on.
- Draw2D's `PolylineConnection`, `PolygonDecoration` and `PolylineDecoration` are not in this repository.

| Relationship | Java figure | Dash | Source end | Target end |
|---|---|---|---|---|
| Composition | `CompositionConnectionFigure.java` | solid | filled diamond | none |
| Aggregation | `AggregationConnectionFigure.java` | solid | hollow diamond | none |
| Assignment | `AssignmentConnectionFigure.java` | solid | ball | filled triangle |
| Realization | `RealizationConnectionFigure.java` | {2} | none | hollow triangle |
| Specialization | `SpecializationConnectionFigure.java` | solid | none | hollow triangle |
| Serving | `ServingConnectionFigure.java` | solid | none | open arrow |
| Triggering | `TriggeringConnectionFigure.java` | solid | none | filled triangle |
| Flow | `FlowConnectionFigure.java` | {6, 3} | none | filled triangle |
| Influence | `InfluenceConnectionFigure.java` | {6, 3} | none | open arrow |
| Access | `AccessConnectionFigure.java` | {2} | open arrow for kind 1 and 3 | open arrow for kind 0 and 3 |
| Association | `AssociationConnectionFigure.java` | solid | none | half arrow when directed |

The line:

- Colour: the connection's `lineColor`, else black. Width: its `lineWidth`, 1 by default. Dashes are lengths in view units; {2} is 2 on, 2 off.
- Access kinds: 0 write, the default; 1 read; 2 access, with no arrow; 3 read and write.

Ends. A template of points is scaled, turned to point along the last stretch of the line, and moved so its tip is the end point of the line:

- Filled triangle: (0, 0), (−1, 1), (−1, −1) scaled by 7 and 3: 7 long, 6 wide. Filled in the line colour. Open arrow: the same three points as two strokes.
- Hollow triangle: the triangle scaled by 10 and 7, filled white, outlined.
- Diamond: (0, 0), (−2, 2), (−4, 0), (−2, −2) scaled by 5 and 3: 20 long, 12 wide. Filled in the line colour for a composition, white for an aggregation.
- Half arrow: one stroke from (0, 0) to (−1, −1), scaled by 9 and 4.
- Ball (`BallEndpoint`): a filled circle 7 across in the line colour, its centre 3 from the end point along the line.
- The line runs to its end point under the end; ends are drawn after the line.
- The scale of 7 and 3 and the triangle template are Draw2D's defaults, as are the fill of a filled end in the line colour and the rounding of the turned points to whole units. They are not in this repository: check them in the GEF 3.29 source that RND-10 reads.

The junction rule (`usePlainJunctionDecoration`): an end is left off when the object at that end is a junction with `hideJunctionArrows` on. It holds for both ends of an assignment and for the target end of access, flow, influence, realization, serving and triggering. It does not hold for composition, aggregation, specialization and association.

Plain connection (`LineConnectionFigure`), from the bits of `type`:

- Source end: 8 filled, else 128 open, else 32 hollow. Target end: 1 filled, else 64 open, else 16 hollow.
- Filled is the triangle scaled by 10 and 6; hollow by 10 and 7, white; open by 8 and 5. Dash: 2 gives {4}, else 4 gives {1, 4}, else solid.

Rounded bends (`outlineShape`), at every point but the first and last:

- r = min(14, half the stretch before, half the stretch after). The stretch before starts where the arc of the previous bend ended.
- The centre of the arc lies r from the bend, on the line that halves the angle a between the two stretches. The arc has radius r × sin(a / 2) and is drawn as five points between its two ends. Every point is rounded to whole units (`PolarPoint.toPoint`).

Line jumps (`addSegment`), for every stretch left after the bends:

- It is tested against every stretch of every other connection of the view, on their points before rounding.
- The crossing point is cut to whole units. It counts only when it is more than 5 from all four ends, and when this stretch's angle is greater than the other's, both taken modulo a half turn. So of two crossing lines one hops: an upright line over a level one.
- A hop is seven points on a half circle of radius 5 around the crossing. Several on one stretch are put in order from its start.

Different on purpose: nothing in the geometry.

- Not built here: the label and the cut in the line around it (RND-13), the influence's strength in the label (RND-13), the ghosted look (RND-15), the blue, wider line of a selected connection (CNV-01). Changing the line and arrowheads of a plain connection, or a junction's hidden ends, is CNV-11.
- The small icons in the same Java classes (`getIconDelegate`) are for the legend. Assumed: not built here.
- Not ported: the dash scale for Windows, and the grown bounds that Draw2D needs to repaint a hop.

## 5. UI on macOS

None: no screen.

## 6. Automation

`scripts/generate-connections-model.py [output file]`: writes the corpus model `connections`.

## 7. File compatibility

Nothing is written. An access kind above 3 draws as kind 0, and unknown bits of `type` are ignored, as in the Java app. The Java app opens `connections.archimate` as any model.

## 8. Localization

None.

## 9. Tests

- L1 Unit, new; the Java project has no test of a connection figure:
  - dash and ends for each of the eleven relationships, the four access kinds and a directed association;
  - the junction rule, per relationship and per end;
  - the ten `type` values of the view "Variants";
  - the points of each end for a line to the right, down and at 45°;
  - a right-angle bend with long stretches, with a stretch of 10, and a bend of 30°;
  - a level and an upright line: one hop, on the upright one, seven points; no hop within 5 of an end; two hops on one stretch in order.
- L2 Parity: no picture is compared by a test in this spec. A line can only be put where the Java app has it once the anchors exist (RND-10). The three pictures of `connections` are compared by eye in the click-through, and by EXP-01 when whole views are drawn; they hold no text.
- L4 Performance: the jumps of 3,000 straight connections, the size of FND-04's benchmark, are worked out in under 200 ms, its budget for a first draw. Assumed: that target. The Java app works them out again on every repaint.

## 10. Done when

Tested code, the model `connections` and its reference output are merged to `dev`, and the click-through passes.
