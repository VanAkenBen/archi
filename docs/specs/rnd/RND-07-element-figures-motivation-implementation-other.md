# RND-07 Element figures: motivation, implementation, other

Milestone: M2 · Depends on: RND-03, RND-04 · Introduces: figures, icons and variants of 18 types, including location, grouping and junction

## 1. Goal

The last 18 element types are drawn as the Java app draws them: ten motivation types, five implementation and migration types, and location, grouping and junction. Motivation types are a box with cut corners and an icon (figure type 0) or their alternate shape (type 1). The grouping is the one element with a tab that follows its text, and the junction is a dot or a ring with no label. With this spec all 61 element types have a figure.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter MotivationImplementationOtherFigureTests`. It passes and prints pairs of paths.
2. Open `.derived/pictures/RND-07/motivation-implementation-other.png` and the Java app's picture of the view "Motivation, implementation, other" of the model `figures` (in `native/Reference/5.12.1/figures/views/`; the test prints which). 17 types are there four times: box with icon and alternate shape, at 120 by 55 and at 90 by 130. The junction is there twice at 15 by 15: a black dot and a ring. Flip between the two pictures in Preview: shapes, icons and colours are the same and nothing jumps.
3. Open `.derived/pictures/RND-07/Archisurance-16fe3cf9.png` next to `native/Reference/5.12.1/Archisurance/views/16fe3cf9.png` ("Goal and Principle View"). The nine principles are boxes with cut corners and their icon, in the same colour and at the same places. Labels are in the system font (D-12). The three groups are plain outlines until RND-08.
4. Open `.derived/pictures/RND-07/grouping-tab.png`: three tabbed groupings of 400 by 140 named "A", "Customer Information Service" and a name wider than the box. The first tab is the box's width divided by 1.4, about 285; the second is the same or wider; the third is as wide as the box. The first two names fit in their tabs.

## 3. Data model

In `ArchimateRendering`, one `Figure` per new Java figure class, with the same name, and one icon function per icon. This spec fills the last 18 rows of the table from element type to figure. Nothing is added to the model: the junction's kind is the element's own `type` (MDL-01).

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/elements/`. Which figure a type gets is in its provider, `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/elements/<Type>UIProvider.java`. "Icon" and "inset" are as in RND-04.

| Type | Java figure | Type 0 | Type 1 | Icon | Inset |
|---|---|---|---|---|---|
| Stakeholder | `F/StakeholderFigure.java` | cut corners | cylinder shape | (20, 9) | 23 |
| Driver | `F/DriverFigure.java` | cut corners | wheel with eight spokes | (20, 6) | 23 |
| Assessment | `F/AssessmentFigure.java` | cut corners | magnifying glass | (15, 6) | 21 |
| Goal | `F/GoalFigure.java` | cut corners | target | (19, 6) | 22 |
| Outcome | `F/OutcomeFigure.java` | cut corners | target with an arrow in it | (24, 9) | 27 |
| Principle | `F/PrincipleFigure.java` | cut corners | rounded square with an exclamation mark | (20, 6) | 23 |
| Requirement | `F/RequirementFigure.java` | cut corners | parallelogram shape | (19, 8) | 22 |
| Constraint | `F/ConstraintFigure.java` | cut corners | parallelogram shape with slash | (19, 8) | 23 |
| Meaning | `F/MeaningFigure.java` | cut corners | cloud | (17, 8) | 19 |
| Value | `F/ValueFigure.java` | cut corners | ellipse | (19, 7) | 21 |
| WorkPackage | `F/WorkPackageFigure.java` | rounded rectangle | circular arrow | (17, 6) | 19 |
| Deliverable | `F/DeliverableFigure.java` | rectangle | wavy bottom | (18, 6) | 21 |
| ImplementationEvent | `F/EventFigure.java` | as in RND-04 | as in RND-04 | (20, 6) | 22 |
| Plateau | `F/PlateauFigure.java` | rectangle | three stacked bars | (20, 13) | 17 |
| Gap | `F/GapFigure.java` | rectangle | circle with two lines through it | (18, 6) | 23 |
| Location | `F/LocationFigure.java` | rectangle | map pin | (9, 20) | 16 |
| Grouping | `F/GroupingFigure.java` | rectangle | tabbed box | (17, 6) | 20 |
| Junction | `F/JunctionFigure.java` | dot or ring | none | none | none |

The rules of RND-04 hold: type 1 has no icon and an inset of 0, icons are functions with a line colour and an optional fill, and each Java method is ported line by line with its whole-number divisions and casts.

Cut corners (`F/AbstractMotivationFigure.java`), type 0 of the ten motivation types: on the inset rectangle, each corner cut by 10: (x + 10, y), (x + w − 10, y), (x + w, y + 10), and so on round. It follows the line style, as the rectangle does. Image area: 5 in on each side.

Alternate shapes, with line width lw. "Area" is the place of an alternate shape from RND-03; where a shape has one, x, y, w and h are the area's. "Shrunk" means the bounds less ⌈lw / 2⌉ on each side:

- Driver: area 1. r = min(h / 2, w / 2), made even. A circle of radius r − round(r / 10) − width / 2, stroked with a width of √(bounds width × bounds height) / 20, cut. Four lines of width 1 through the centre, each 2 r long: level, upright and both diagonals. A dot of radius round(r / 4) in the line colour.
- Assessment: area 1. r = min(round(h / 2.5), round(w / 2.5)). A circle towards the upper right and a line from it to the lower left.
- Goal: shrunk, area 1. r as the driver's. Circle r; ring round(2 r / 3 − lw / 2); dot round(ring / 3 − lw / 2) in the line colour.
- Outcome: shrunk, area 1. r = min(round(h / 2.2), round(w / 2.2)), circle towards the lower left. Rings at round(2 r / 3 − lw / 2) and round(r / 3 − lw / 2). An arrow from the upper right into the centre, with a filled head and two short lines at its tail.
- Principle: shrunk, area 1. Four cubic curves with a corner of min(w / 24, h / 24). The mark is two filled shapes in the line colour, with a unit of max(1, round((h − 2 lw) / 20)). Default size 55 by 55 (RND-03).
- Meaning: area 5 : 3, no inset. Eight cubic curves on a grid of w / 12 by h / 7, and a small bubble at the lower left.
- Value: the ellipse in the inset rectangle. A user's image in a corner is shifted in by h / 6 and w / 6.
- Work package: area 8 : 7. g = w / 8. Line width g, cut, with round caps. An arc of radius 2.5 g, cut, from −25° over 295°, then a line of 3 g to the right and a filled head 2 g long and 3 g high. All in the line colour; the fill colour is not used.
- Deliverable: on the inset rectangle, `getFigurePath(8, rect, 0)`: two quadratic curves along the bottom, 8 high.
- Plateau: area 5 : 3.5. Three level lines of width max(7, √(w × h) / 16), cut, in the line colour, in a centred square of side m: at 3 m / 4 from x to x + m − 2 m / 6, at 2 m / 4 from x + m / 6 to x + m − m / 6, and at m / 4 from x + 2 m / 6 to x + m.
- Gap: shrunk, area 5 : 3. A centred circle of radius 0.3 w, or min(h / 2, 0.3 w) when h < w. Two level lines 1.5 radii either side of the centre, a quarter radius above and below it.
- Location: area 1, no inset. With s = min(w, h): an arc of diameter (s / 4) × 3 from −35° over 250°, closed through a point at the bottom centre.
- Stakeholder, requirement and constraint: the shared shapes of RND-03.
- Label margin height 0 in the alternates of driver, assessment, goal, outcome, plateau, gap and location.
- The user's image is drawn first in the work package and the plateau.

Grouping (`F/GroupingFigure.java`):

- Type 0: a rectangle with fill, user image and outline, then the icon. Its default line style is dashed (RND-03).
- Type 1: a tab (x, y, tab width, tab height) and a main rectangle below it, both in the fill and both outlined in the line style. Tab width = w / 1.4, cut; tab height 18.
- When the text is at the top: tab width = min(max(tab width, width of the text on one line + 8), w), and tab height = max(18, height of the font).
- Label box for text at the top: y + 1 − max(3, leading of the font). With a visible icon and right-aligned text, the width less (inset − 4).
- A user's image at the top is shifted down by the tab height in type 1.

Junction (`F/JunctionFigure.java`): no label, no icon on the view, no user image, no variants. The element's `type` decides:

- Empty (and): a filled ellipse in the bounds, in the fill colour (default black) at the fill's alpha.
- `or`: the ellipse of the inset rectangle, stroked in the line colour at the line width and line alpha.
- Its icon function exists for the legend.

For RND-10, which builds the anchors: the work package gives a rounded-rectangle anchor in type 0, the value an ellipse anchor in type 1, the junction an ellipse anchor, the grouping its own anchor that follows the tab; the others give the default.

Shared classes. Assumed: `EventFigure` is built in RND-04, and so is the wavy path of `DeliverableFigure`, which the representation needs there. This spec starts after RND-04 is merged.

Different on purpose:

- The label (D-12, D-14; RND-02).
- The grouping's tab is sized from text measured in the system font, so it can be wider or narrower than the Java app's ([text-layout.md](../../research/text-layout.md) §2, point 7). Its width for an empty name is the same.

## 5. UI on macOS

None: no screen.

## 6. Automation

None.

## 7. File compatibility

Nothing is read or written beyond what RND-03 reads. A junction `type` other than `or` draws the dot.

## 8. Localization

None.

## 9. Tests

- L1 Unit:
  - 17 types each give a figure, in both variants, and its label is the object's name. Carried over for these types from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AllArchimateTextControlContainerFigureTests.java`.
  - Carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/elements/JunctionFigureTests.java`: the junction has no label and takes no user image.
  - Icon origin and inset per type, against the table.
  - The grouping's tab for the three names of click-through step 4, and its label box.
  - Radius and centre of driver, assessment, goal and outcome for 120 by 55 and for 90 by 130.
- L2 Parity, with `FigureSheet` (RND-03): every piece of the view "Motivation, implementation, other" of `figures` against ours, within RND-03's limit: 17 types × 2 variants × 2 sizes and the two junctions, with no text in them. The groupings there have no name, so their tabs are w / 1.4 wide in both apps.
- Not compared: a grouping with a name, and `Archisurance` and the other models with names; they are looked at in the click-through only.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
