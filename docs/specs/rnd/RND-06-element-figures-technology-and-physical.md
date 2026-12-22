# RND-06 Element figures: technology and physical

Milestone: M2 · Depends on: RND-16, RND-04 · Introduces: figures, icons and variants of 17 types: technology and physical

## 1. Goal

The 13 technology types and the four physical types are drawn as the Java app draws them, each as a box with an icon (figure type 0) and as its alternate shape (figure type 1). Seven technology types use a figure shared with the business layer; ten figures are new here: node, device, system software, path, communication network, artifact, equipment, facility, distribution network and material.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter TechnologyPhysicalFigureTests`. It passes and prints pairs of paths.
2. Open `.derived/pictures/RND-06/technology-and-physical.png` and the Java app's picture of the view "Technology and physical" of the model `figures` (in `native/Reference/5.12.1/figures/views/`; the test prints which). Each of the 17 types is there four times: box with icon and alternate shape, at 120 by 55 and at 90 by 130. Flip between the two pictures in Preview: shapes, icons and colours are the same and nothing jumps.
3. Open `.derived/pictures/RND-06/Archisurance-3893.png` next to `native/Reference/5.12.1/Archisurance/views/3893.png` ("Technical Infrastructure View").
   - The four nodes are boxes with a side and a top, the four devices screens on a base: both are alternate shapes.
   - System software, services and networks are boxes with their icons. The three system software boxes lie inside the node "Mainframe", and two devices inside "Unix Server Farm".
   - Labels are in the system font (D-12). The two groups are plain outlines until RND-08, and the connections are missing (RND-09, RND-10).

## 3. Data model

In `ArchimateRendering`, one `Figure` per new Java figure class, with the same name, and one icon function per icon. This spec adds its 17 types to the `FigureFactory` of RND-03. Nothing is added to the model.

## 4. Java reference

`F/` stands for `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/elements/`. Which figure a type gets is in its provider, `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/elements/<Type>UIProvider.java`, or in the `Abstract…UIProvider.java` it extends. "Icon" and "inset" are as in RND-04: the icon's origin as (units left of the right edge, units below the top edge), and the icon offset for the label box.

| Type | Java figure | Type 0 | Type 1 | Icon | Inset |
|---|---|---|---|---|---|
| Node | `F/NodeFigure.java` | rectangle | box shape | (18, 8) | 20 |
| Device | `F/DeviceFigure.java` | rectangle | screen on a base | (16, 5) | 20 |
| SystemSoftware | `F/SystemSoftwareFigure.java` | rectangle | two overlapping circles | (17, 7) | 20 |
| TechnologyCollaboration | `F/CollaborationFigure.java` | as in RND-04 | as in RND-04 | (18, 7) | 20 |
| TechnologyInterface | `F/InterfaceFigure.java` | as in RND-04 | as in RND-04 | (14, 6) | 22 |
| Path | `F/PathFigure.java` | rectangle | double arrow with a dashed line | (20, 10) | 22 |
| CommunicationNetwork | `F/CommunicationNetworkFigure.java` | rectangle | four dots joined by lines | (18, 14) | 22 |
| TechnologyProcess | `F/ProcessFigure.java` | as in RND-04 | as in RND-04 | (18, 10) | 20 |
| TechnologyFunction | `F/FunctionFigure.java` | as in RND-04 | as in RND-04 | (16, 19) | 20 |
| TechnologyInteraction | `F/InteractionFigure.java` | as in RND-04 | as in RND-04 | (12, 5) | 20 |
| TechnologyEvent | `F/EventFigure.java` | as in RND-04 | as in RND-04 | (20, 6) | 22 |
| TechnologyService | `F/ServiceFigure.java` | as in RND-04 | as in RND-04 | (20, 7) | 22 |
| Artifact | `F/ArtifactFigure.java` | rectangle | page with a folded corner | (16, 6) | 22 |
| Equipment | `F/EquipmentFigure.java` | rectangle | two cogwheels | (19, 17) | 22 |
| Facility | `F/FacilityFigure.java` | rectangle | factory | (19, 17) | 20 |
| DistributionNetwork | `F/DistributionNetworkFigure.java` | rectangle | double arrow with two lines | (20, 12) | 22 |
| Material | `F/MaterialFigure.java` | rectangle | hexagon with three inner lines | (12, 12) | 22 |

The rules for all figures are those of RND-04: type 0 is the rectangle or rounded rectangle and the icon, type 1 has no icon and an inset of 0, icons are functions with a line colour and an optional fill, and each Java method is ported line by line with its whole-number divisions and casts. One exception: the artifact returns its inset of 22 in both variants, to keep the label clear of the fold.

The seven shared figures differ from their business use only in the default fill of the type (RND-03). Technology and physical types have the same default fill.

The ten new alternate shapes, with line width lw. "Area" is the place of an alternate shape from RND-03; where a shape has one, x, y, w and h are the area's. Each takes the gradient and the user's image of RND-16, as the Java method does:

- Node: the box shape of RND-16.
- Device, on the inset rectangle: a screen (x, y, w, h − h / 5 + 1) as a round rectangle with a corner ellipse of 30 by 30, and under it a base from (x + lw, y + h) up to (x + 16, y + h − h / 5 + 1), across to (x + w − 15, same) and down to (x + w − lw, y + h). The base has the darker fill (× 0.9). Image area: (x + 3, y + 3, w − 6, h − h / 5 − 6).
- System software: area 1 of the bounds, no inset. d = (w / 3) × 2. A circle of diameter d at (x1 + d / 6, y1) and one in front of it at (x1, y1 + d / 6), where x1 = x + (w − d) / 4 and y1 = y + (h − d) / 2. Each is filled, then outlined. The user's image is drawn first.
- Distribution network: area 5 : 3. Line width max(3, √(bounds width × bounds height) / 24), cut. The area is shrunk by that width. An open arrowhead at each end, half as long as it is high, with round caps. Two lines between them, a fifth of the arrow's height above and below the middle. The band between the lines is filled first, in the fill colour.
- Path (`PathFigure` extends `DistributionNetworkFigure`): the same arrowheads, no fill, and one line through the middle, dashed {2 × width, width} with flat caps.
- Communication network: area 1 of the bounds, no inset. Dot diameter d = max(10, √(w × h) / 7), cut; line width d / 4. Four dots in a box that reaches m / 3 either side of the centre and m / 4 above and below it, where m = min(w, h). The bottom pair starts at the box's left edge and the top pair ends at its right edge, and each pair is a fifth of the box's width shorter than the box: a parallelogram leaning right. Lines join the centres of the dots in a loop. All in the line colour; the fill colour is not used.
- Artifact, on the inset rectangle: fold 18. Outline (x, y), (x + w − 18, y), (x + w, y + 18), (x + w, y + h), (x, y + h). The fold triangle has the darker fill and two edges of its own.
- Equipment: bounds shrunk by 2, area 1. A large cog, min(w, h) × 2 / 3 across, left of and below the centre, and a small one, min(w, h) / 2 across, right of and above it. Each cog is a path of eight teeth made by turning points around its centre by 14°, 31°, 22° and 23°, with a hole a third of its width. The user's image is drawn first. Label margin height 0.
- Facility: the inset rectangle, then area 1. In a centred square of side s = min(w, h): a wall of the full height on the left; right of it a roof of three saw teeth, each s / 4 + s / 20 wide, running from half the height down to s / 5 below that. Label margin height 0.
- Material: bounds shrunk by ⌈lw / 2⌉, area 10 : 9. A hexagon with its points left and right and corners at a quarter and three quarters of its width; three short lines inside, along the upper left, upper right and bottom sides. Label margin height 0.

The ten new icons: where the origin lies within the icon differs per icon (top left, bottom left, left middle, or the centre for the material); take it from each `drawIcon`. Line width 1.5 for the path, 1.2 for the facility, distribution network and material. The equipment's cogs use `com.archimatetool.editor/src/com/archimatetool/editor/diagram/figures/PolarPoint.java`.

Shared classes. RND-04 builds the seven shared figures. This spec maps its seven types to them and checks them in the technology colour, so it comes after RND-04.

Different on purpose: the label (D-12, D-14; RND-02). Nothing else.

## 5. UI on macOS

None: no screen.

## 6. Automation

None.

## 7. File compatibility

Nothing is read or written beyond what RND-03 and RND-16 read.

## 8. Localization

None.

## 9. Tests

- L1 Unit:
  - The 17 types each give a figure, in both variants, and its label is the object's name. Carried over for these types from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AllArchimateTextControlContainerFigureTests.java`.
  - Icon origin and inset per type, against the table; the artifact's inset in both variants.
  - The points of the artifact, the device's base and the facility for 120 by 55 and for 90 by 130; the line width of the distribution network and of the communication network for both.
- L2 Parity, with `FigureSheet` (RND-03): every piece of the view "Technology and physical" of `figures` against ours, within RND-03's limit: 17 types × 2 variants × 2 sizes, with no text in them.
- Not compared: `Archisurance` and the other models with names; they are looked at in the click-through only.
- L4 Performance: none here. Whole views are timed in EXP-01.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
