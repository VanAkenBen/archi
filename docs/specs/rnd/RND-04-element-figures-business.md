# RND-04 Element figures: business

Milestone: M2 · Depends on: RND-16 · Introduces: figures, icons and variants of the 13 business types; the eight figures that other layers share

## 1. Goal

The 13 business element types are drawn as the Java app draws them. Each has two variants: a box with a small icon at the top right (figure type 0), and the alternate shape (figure type 1). Eight of the figures built here are shared with other layers: collaboration, interface, process, function, interaction, event, service and object.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter BusinessFigureTests`. It passes and prints pairs of paths.
2. Open `.derived/pictures/RND-04/business.png` and the Java app's picture of the view "Business" of the model `figures` (in `native/Reference/5.12.1/figures/views/`; the test prints which). Each of the 13 types is there four times: the box with its icon and the alternate shape, both at 120 by 55 and at 90 by 130. Flip between the two pictures in Preview: shapes, icons and colours are the same and nothing jumps.
3. Open `.derived/pictures/RND-04/Archisurance-3761.png` next to `native/Reference/5.12.1/Archisurance/views/3761.png` ("Business Process View").
   - Events, processes, interactions, roles and collaborations have the same shape, colour and icon as in the Java app's picture.
   - The business objects have the line under their top edge, and "Claim Form" has the wavy bottom: both are alternate shapes.
   - The four processes lie inside "Handle Claim", on top of it.
   - Labels are in the system font and may break at other places (D-12). The connections are missing (RND-09, RND-10).

## 3. Data model

In `ArchimateRendering`, one `Figure` per Java figure class, with the same name, and one icon function per icon. Nothing is added to the model: the variant is the diagram object's `type`, 0 or 1 (MDL-08).

This spec adds its 13 types to the `FigureFactory` of RND-03.

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/elements/`. Which figure a type gets is in its provider, `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/elements/<Type>UIProvider.java`, or in the `Abstract…UIProvider.java` it extends.

"Icon" is where the icon's origin lies, as (units left of the right edge, units below the top edge), and "inset" is the figure's icon offset for the label box of RND-03.

| Type | Java figure | Type 0 | Type 1 | Icon | Inset |
|---|---|---|---|---|---|
| BusinessActor | `F/BusinessActorFigure.java` | rectangle | stick figure | (11, 4) | 17 |
| BusinessRole | `F/BusinessRoleFigure.java` | rectangle | cylinder shape | (18, 7) | 20 |
| BusinessCollaboration | `F/CollaborationFigure.java` | rectangle | two overlapping circles | (18, 7) | 20 |
| BusinessInterface | `F/InterfaceFigure.java` | rectangle | circle | (14, 6) | 22 |
| BusinessProcess | `F/ProcessFigure.java` | rounded rectangle | process shape | (18, 10) | 20 |
| BusinessFunction | `F/FunctionFigure.java` | rounded rectangle | chevron pointing up | (16, 19) | 20 |
| BusinessInteraction | `F/InteractionFigure.java` | rounded rectangle | two half discs | (12, 5) | 20 |
| BusinessEvent | `F/EventFigure.java` | rounded rectangle | notched left, round right | (20, 6) | 22 |
| BusinessService | `F/ServiceFigure.java` | rounded rectangle | service shape | (20, 7) | 22 |
| BusinessObject | `F/ObjectFigure.java` | rectangle | rectangle with a line under the top | (17, 6) | 20 |
| Contract | `F/ContractFigure.java` | rectangle | object with a second line above the bottom | (17, 6) | 20 |
| Representation | `F/RepresentationFigure.java` | rectangle | wavy bottom and a line under the top | (18, 6) | 21 |
| Product | `F/ProductFigure.java` | rectangle | rectangle with a tab line | (17, 6) | 20 |

For all 13:

- Type 0 draws the rectangle or rounded rectangle of RND-03, then the icon. Type 1 draws no icon.
- The icon is drawn in the icon colour with a line width of 1, and only if the icon is visible (RND-03).
- The inset is 0 in type 1. One exception: the collaboration returns 20 in both variants, so its alternate shape also narrows a top label.
- An icon function takes the drawing interface, a line colour, an optional fill colour and the origin, as `IIconDelegate.drawIcon` does (`com.archimatetool.editor/src/com/archimatetool/editor/ui/IIconDelegate.java`). Figures pass no fill; the legend (RND-14) does.
- Port `drawFigure`, the path methods and `drawIcon` of each class line by line, and keep Java's whole-number divisions and casts: they decide where a pixel falls.

The alternate shapes, with line width lw. "Area" is the place of an alternate shape from RND-03, with the given ratio. Where a shape has an area, x, y, w and h are the area's; else they are the rectangle's named:

- Actor: area 2 : 3. d = min(w / 2, h / 3). Head: a circle of diameter d. Body, two legs and arms are lines with round caps. Only the head is filled. Label margin height 0.
- Collaboration: bounds shrunk by ⌈lw / 2⌉, area 1.5. Two circles of diameter d, the second d / 2 to the right. d = 2/3 w when w ≤ h, else min(h, 2/3 w).
- Interface: bounds shrunk by ⌈lw / 2⌉, area 1; the ellipse in it. Label margin height 0.
- Function: on the inset rectangle. Points (x, y + h), (x, y + h / 5), (x + w / 2, y), (x + w, y + h / 5), (x + w, y + h), (x + w / 2, y + h − h / 5). Default size 55 by 55 (RND-03).
- Interaction: bounds shrunk by ⌈lw / 2⌉, area 1 / 0.86. Two half discs with a gap of 0.14 of the diameter. Diameter 0.86 w when w ≤ h, else min(h, 0.85 w). Label margin height 0.
- Event: on the inset rectangle. indent = min(h / 3, w / 3). Left edge from (x + lw / 2, y) in to (x + indent, y + h / 2 − 1) and out to (x + lw / 2, y + h). The right end is half an ellipse 2 × indent wide and h high.
- Object: the inset rectangle with a line across at y + 12. The label box for text at the top starts 8 lower.
- Contract: the object, and a line across 12 above the bottom of the bounds. The label box for text at the bottom starts 8 higher.
- Representation: on the inset rectangle, `DeliverableFigure.getFigurePath(6, rect, 0)` (`F/DeliverableFigure.java`): two quadratic curves along the bottom, 6 high. A line across at y + 12. The label box for text at the top starts 7 lower.
- Product: the inset rectangle with a line from (x, y + 12) to the centre and up to (centre x, y). The label box for text at the top starts 7 lower.
- Role, process and service: the cylinder, process and service shapes of RND-16.
- Every alternate takes the gradient and the user's image of RND-16, as the Java method does.

A user's image is shifted in two alternates: the function (top by h / 5 at the top corners; bottom by −h / 5 at bottom centre and by −(h / 5 / 3) at the bottom corners) and the process (RND-16).

The anchors are RND-10's. With the Java app's default setting every figure here takes the orthogonal anchor, whose corner per type and figure type is listed in RND-10. The figures' own anchors (a rounded-rectangle anchor for process, function and interaction in type 0, and for the service in both variants) apply only with that setting off, which is not built.

Shared classes:

- The eight shared figures are also the figures of application and technology types and of the implementation event (RND-05, RND-06).
- `RepresentationFigure` extends `DeliverableFigure`, whose type is in RND-05.
- This spec builds the eight shared figures and the wavy path, so RND-05 and RND-06 come after it. RND-07 shares nothing with it.

Different on purpose: the label (D-12, D-14; RND-02). Nothing else.

## 5. UI on macOS

None: no screen.

## 6. Automation

None.

## 7. File compatibility

Nothing is read or written beyond what RND-03 and RND-16 read. A `type` other than 0 draws the alternate shape, as in the Java app, where every figure tests for 0.

## 8. Localization

None.

## 9. Tests

- L1 Unit:
  - The 13 types each give a figure, in both variants, and its label is the object's name. Carried over for these types from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AllArchimateTextControlContainerFigureTests.java`, which runs `AbstractTextControlContainerFigureTests.java` in the same folder over every type.
  - Icon origin and inset per type, against the table.
  - The label boxes of the object, contract, representation and product alternates.
  - The points of the function and event shapes for 120 by 55 and for 90 by 130.
- L2 Parity, with `FigureSheet` (RND-03): every piece of the view "Business" of `figures` against ours, within RND-03's limit. That is 13 types × 2 variants × 2 sizes, with no text in them.
- Not compared: `Archisurance` and the other models with names. Their pictures hold the Java app's text; they are looked at in the click-through only.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
