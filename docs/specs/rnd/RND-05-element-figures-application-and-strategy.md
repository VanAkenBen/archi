# RND-05 Element figures: application and strategy

Milestone: M2 · Depends on: RND-03, RND-04 · Introduces: figures, icons and variants of 13 types

## 1. Goal

The nine application types and the four strategy types are drawn as the Java app draws them, each as a box with an icon (figure type 0) and as its alternate shape (figure type 1). Eight of the nine application types use a figure that is shared with the business layer; five figures are new here: application component, resource, capability, value stream and course of action.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ApplicationStrategyFigureTests`. It passes and prints pairs of paths.
2. Open `.derived/pictures/RND-05/application-and-strategy.png` and the Java app's picture of the view "Application and strategy" of the model `figures` (in `native/Reference/5.12.1/figures/views/`; the test prints which). Each of the 13 types is there four times: box with icon and alternate shape, at 120 by 55 and at 90 by 130. Flip between the two pictures in Preview: shapes, icons and colours are the same and nothing jumps.
3. Open `.derived/pictures/RND-05/Archisurance-3865.png` next to `native/Reference/5.12.1/Archisurance/views/3865.png` ("Application Behaviour View").
   - The application component has its two nubs on the left edge.
   - The five functions and the service are rounded boxes with their icons.
   - The data objects have the line under their top edge.
   - Labels are in the system font (D-12). The connections are missing (RND-09, RND-10).

## 3. Data model

In `ArchimateRendering`, one `Figure` per new Java figure class, with the same name, and one icon function per icon. This spec fills 13 rows of the table from element type to figure. Nothing is added to the model.

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/elements/`. Which figure a type gets is in its provider, `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/elements/<Type>UIProvider.java`, or in the `Abstract…UIProvider.java` it extends. "Icon" and "inset" are as in RND-04: the icon's origin as (units left of the right edge, units below the top edge), and the icon offset for the label box.

| Type | Java figure | Type 0 | Type 1 | Icon | Inset |
|---|---|---|---|---|---|
| ApplicationComponent | `F/ApplicationComponentFigure.java` | rectangle | box with two nubs on its left edge | (14, 19) | 20 |
| ApplicationCollaboration | `F/CollaborationFigure.java` | as in RND-04 | as in RND-04 | (18, 7) | 20 |
| ApplicationInterface | `F/InterfaceFigure.java` | as in RND-04 | as in RND-04 | (14, 6) | 22 |
| ApplicationProcess | `F/ProcessFigure.java` | as in RND-04 | as in RND-04 | (18, 10) | 20 |
| ApplicationFunction | `F/FunctionFigure.java` | as in RND-04 | as in RND-04 | (16, 19) | 20 |
| ApplicationInteraction | `F/InteractionFigure.java` | as in RND-04 | as in RND-04 | (12, 5) | 20 |
| ApplicationEvent | `F/EventFigure.java` | as in RND-04 | as in RND-04 | (20, 6) | 22 |
| ApplicationService | `F/ServiceFigure.java` | as in RND-04 | as in RND-04 | (20, 7) | 22 |
| DataObject | `F/ObjectFigure.java` | as in RND-04 | as in RND-04 | (17, 6) | 20 |
| Resource | `F/ResourceFigure.java` | rectangle | rounded box with a nub on the right and three bars | (20, 7) | 22 |
| Capability | `F/CapabilityFigure.java` | rounded rectangle | three steps | (17, 5) | 19 |
| ValueStream | `F/ValueStreamFigure.java` | rounded rectangle | chevron pointing right | (19, 7) | 25 |
| CourseOfAction | `F/CourseOfActionFigure.java` | rounded rectangle | target with an arrow | (17, 4) | 25 |

The rules for all figures are those of RND-04: type 0 is the shared shape and the icon, type 1 has no icon and an inset of 0, icons are functions with a line colour and an optional fill, and each Java method is ported line by line with its whole-number divisions and casts.

The eight shared figures differ from their business use only in the default fill of the type (RND-03): the application colour.

The five new alternate shapes, with line width lw:

- Application component, on the inset rectangle:
  - The body (x + 10, y, w − 10, h) is filled.
  - Two nubs of 20 by 13 at (x, y + 10) and (x, y + 30), filled with the darker fill (× 0.9) and outlined. Their place does not change with the height.
  - The outline of the body is left open where the nubs cross it: it runs from (x + 10, y + 10) up and round to (x + 10, y + 43), and from y + 23 to y + 30.
  - Label box: 18 in from the left. A user's image on the left is shifted 20.
- Resource, on the inset rectangle:
  - A nub of w / 12 by h / 3 in the middle of the right edge; the body is the rest. Body corners rounded by 5, nub corners by 3, all as cubic curves.
  - A line down the left side of the nub, and three bars at x + w / 6, twice and three times that, from y + h / 5 to y + 4 h / 5.
- Capability: area 1 of the bounds, then inset. block = min(h / 3, w / 3), as a fraction. Three steps going up to the right, each one block, centred in the area; four inner lines divide them into six squares. Label margin height 0.
- Value stream, on the inset rectangle: indent = min(h / 2, w / 2). Points (x + lw / 2, y), (x + indent, y + h / 2), (x + lw / 2, y + h), (x + w − indent, y + h), (x + w, y + h / 2), (x + w − indent, y). A user's image is shifted: left 10 at the left corners, right −indent at the right corners, left indent at middle left, right −10 at middle right.
- Course of action: bounds shrunk by ⌈lw / 2⌉, area 1.24.
  - r = min(round(h / 2.5), round(w / 3.1)). The centre lies r from the right of a block 3.1 r wide and r from the top of a block 2.5 r high, and that block is centred in the area.
  - A filled and outlined circle of radius r; a ring of radius round(2 r / 3 − lw / 2); a dot of radius round(r / 3 − lw / 2) in the line colour.
  - An arrow from the lower left to the circle: a filled head and a line of width max(3, arrow length / 5), where the arrow length is 1.5 × the dot's radius, cut.
  - The user's image is drawn before the fill, not after it. Label margin height 0.

The five new icons: where the origin lies within the icon differs per icon (the component's is its bottom left corner); take it from each `drawIcon`. The course of action icon uses line widths of 1.2 and 2.

Shared classes. Assumed: the eight shared figures are built in RND-04, which is first in the build order. This spec maps its eight types to them and checks them in the application colour, so it starts after RND-04 is merged.

Different on purpose: the label (D-12, D-14; RND-02). Nothing else.

## 5. UI on macOS

None: no screen.

## 6. Automation

None.

## 7. File compatibility

Nothing is read or written beyond what RND-03 reads.

## 8. Localization

None.

## 9. Tests

- L1 Unit:
  - The 13 types each give a figure, in both variants, and its label is the object's name. Carried over for these types from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AllArchimateTextControlContainerFigureTests.java`.
  - Icon origin and inset per type, against the table.
  - The label box of the component's alternate shape.
  - The points of the value stream for 120 by 55 and for 90 by 130; the radius and centre of the course of action for both.
- L2 Parity, with `FigureSheet` (RND-03): every piece of the view "Application and strategy" of `figures` against ours, within RND-03's limit: 13 types × 2 variants × 2 sizes, with no text in them.
- Not compared: `Archisurance` and the other models with names; they are looked at in the click-through only.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
