# Diagram editing engine

Research of 2026-12-21 on the Java source at upstream commit `04778f21a`. Scope: 313 Java files, about 38,600 lines, under `com.archimatetool.editor/src/com/archimatetool/editor/diagram/` (written `D/` below). Everything is *Verified* by reading class bodies unless it is listed in "Not verified" at the end.

This is the largest and riskiest part of the port. Archi's code sits on GEF and Draw2D, which are not in the repo; the native client has to supply what those libraries do.

Four things one might expect do not exist:

- **Shortest-path router:** commented out ("Doesn't work with Connection to Connection") in `D/AbstractDiagramEditorContextMenuProvider.java` and `D/actions/ConnectionRouterAction.java`.
- **Rulers and guides:** `SnapToGuides` is only added when a ruler property is set, and nothing sets it (`D/editparts/SnapEditPartAdapter.java`).
- **Distribute:** there is no such action.
- **Dropping files or images on a diagram:** only in the canvas plug-in.

## 1. Editor skeleton

- **Classes:** `D/AbstractDiagramEditor.java` extends GEF's editor with a fly-out palette; `D/ArchimateDiagramEditor.java` and `D/sketch/SketchEditor.java` extend it. The sketch editor adds a tiled background image under the drawing.
- **Root:** `DiagramRootEditPart` is GEF's scalable freeform root with a `HierarchicalGridLayer` and a marching-ants marquee. The contents are a freeform layer, so negative coordinates are allowed, with a margin from the preferences.
- **Zoom:** 0.25 to 8 plus fit all, width and height; a toolbar menu, Ctrl+wheel, Shift+wheel for horizontal scroll, pinch (`D/tools/PinchZoomGestureHandler.java`), zoom at the mouse position.
- **Grid and snap:** preferences pushed to the viewer. Snap to grid and snap to geometry (alignment guides) both work.
- **Palette** (`D/AbstractPaletteRoot.java`, `D/ArchimateDiagramEditorPalette.java`):
  - Tools: select and pan, six marquee behaviours, format painter.
  - Relations: magic connector, 11 relationships, junctions.
  - Extras: note, group, legend, plain connection.
  - Specializations, rebuilt when profiles change.
  - Eight element groups, filtered by viewpoint.
  - Shift-click or double-click keeps a tool active.
- **Outline:** `D/OverviewOutlinePage.java`, a scrollable thumbnail.
- **Full screen:** `D/actions/FullScreenAction.java` moves the control into a new window with a floating palette and its own key handling.
- **Context menu:** undo, redo, cut, copy, paste, paste special, the delete variants, lock, rename, select in tree, export, order, position (align, match size, default size), router, viewpoints, properties.

## 2. Figures

- **Base classes** (`D/figures/`): `AbstractDiagramModelObjectFigure` (572 lines), then `AbstractContainerFigure` (children in local coordinates), then `AbstractTextControlContainerFigure`.
- **Delegates:** shared outline shapes: Rectangle (used 26 times), RoundedRectangle (9), Ellipse, Box, Cylinder, Parallelogram, Process, Service.
- **A typical figure** (`D/figures/elements/ApplicationComponentFigure.java`): model `type` 0 draws the rectangle delegate plus a small vector icon top right; `type` 1 draws the full alternate shape with a path. Order: line-width offset, fill (alpha, optional gradient), user image, outline, darker nubs. It also overrides the text bounds and the icon offset.
- **Counts:** 45 concrete element figures in 52 files (7,812 lines, 105 to 262 lines each) serve the 61 element types. Every one carries a vector icon drawer; 43 branch on the figure variant. Unique drawing code is roughly 60 to 150 lines per class.
- **Drawing calls used** (occurrences): save and restore state 110, alpha 105, stroke path 89, fill path 64, antialias 63, line 54, dash 11, fractional line width 10, image 6, pattern fill 2, clip 2, XOR mode 1 (the marquee). Everything maps directly onto Core Graphics.
- **Gradient:** linear, fill colour to white, extended 15% past the edge, four directions (`D/figures/FigureUtils.java`).
- **Line styles:** solid, dashed {8,4}, dotted {2,4}, none.
- **Pixel alignment:** `applyLineWidthOffset` (`AbstractDiagramModelObjectFigure.java`) depends on line-width parity, zoom below 1 and Windows HiDPI.
- **User images:** `D/figures/IconicDelegate.java`: nine positions or fill, clipped to the figure, always opaque. The vector icon colour comes from the model.
- **Text:** Draw2D's flow text with paragraph wrapping (the wrap style is a preference), four-pixel margins, top/centre/bottom and left/centre/right placement. Fonts come from `FontFactory.getViewFont`. Label expressions are applied in `setText()`.
- **Special objects** (`D/figures/diagram/` unless noted):
  - `GroupFigure`: tabbed or rectangle; the tab width follows the text width; its own anchor.
  - `NoteFigure`: dog-ear, rectangle or no border.
  - `LegendFigure` and `LegendGraphics` (388 lines): a multi-column key built automatically.
  - `DiagramModelReferenceFigure`, `DiagramImageFigure`.
  - `D/figures/elements/JunctionFigure.java` (and/or dot), `GroupingFigure.java`.
  - Sketch: `StickyFigure`, `SketchActorFigure`.

## 3. Connections

- **Classes:** `D/figures/connections/RoundedPolylineConnection.java`, then `AbstractDiagramConnectionFigure`, then `AbstractArchimateConnectionFigure`, then 11 relationship figures; `D/figures/diagram/LineConnectionFigure.java` for plain connections.
- **Rounded bends and line jumps** are global preferences. Bends have a radius up to 14, drawn as a six-step arc; jumps have radius 5 and are tested against every other connection on each paint.
- **Line and ends per relationship:**

| Relationship | Line | Source end | Target end |
|---|---|---|---|
| Composition | solid | filled diamond | none |
| Aggregation | solid | hollow diamond | none |
| Assignment | solid | ball | filled triangle |
| Realization | dotted {2} | none | hollow triangle |
| Specialization | solid | none | hollow triangle |
| Serving | solid | none | open arrow |
| Triggering | solid | none | filled triangle |
| Flow | dashed {6,3} | none | filled triangle |
| Influence | dashed {6,3} | none | open arrow |
| Access | dotted {2} | open arrow by access type | open arrow by access type |
| Association | solid | none | half arrow if directed |

  A junction can hide the arrowheads that touch it.
- **Labels:** a text child placed at the middle (with a relative position and a gap of 5) or at the source or target end. It is drawn transparent, opaque, or with the line clipped around it.
- **Connection to connection:** supported. The relationship's edit part is itself a node, anchored at the midpoint of its line.
- **Routers,** set per diagram in `D/editparts/AbstractDiagramPart.java`: a fan router (spreads parallel connections) in front of the manual bendpoint router, or the Manhattan router. Manhattan routes are computed every time, never stored, and bendpoint editing is off while it is active.
- **Bendpoints** are stored as two offsets, one from the source reference point and one from the target's. On screen each becomes a Draw2D relative bendpoint with weight (i+1)/(n+1) (`D/editparts/DiagramConnectionEditPart.java`). A connection from an object to itself gets automatic bendpoints.
- **Anchors:** the orthogonal anchor (`D/editparts/OrthogonalAnchor.java`, 419 lines) is a global setting that is on by default (`USE_ORTHOGONAL_ANCHOR` in `PreferenceInitializer`; corrected 2026-12-22, this line first had it as optional). With the setting off: chop-box, ellipse, rounded rectangle, and tab anchors for groups.

## 4. Interaction

- **Tools** (`D/tools/`):
  - Selection with middle-button pan.
  - Marquee and creation tools from GEF.
  - Connection tools with custom cursors.
  - `FormatPainterTool` (372 lines).
  - `MagicConnectionCreationTool` (673 lines): pop-up menus of valid relationship and element pairs; can create an element and its relationship in one step.
  - `D/actions/NewElementHandler.java`: a keyboard pop-up at the cursor.
- **Policies** (`D/policies/`), which hold most of the editing rules:
  - `DiagramLayoutPolicy`: move, resize, create, add; with resizable, fixed, constrained and locked variants for children.
  - `ArchimateContainerLayoutPolicy`: adds relationships when an element is nested.
  - `BasicContainerEditPolicy`: taking a child out of its parent.
  - `ArchimateDiagramConnectionPolicy` (368 lines): create and reconnect under the ArchiMate rules; a reconnect carries over to the other views.
  - `ArchimateDNDEditPolicy` (368 lines), `PartComponentEditPolicy` (delete), `PartDirectEditTitlePolicy`.
  - Highlight, selection, and manual bendpoint policies; four classes for snapping bendpoints to the grid.
- **In-place text editing:** `D/directedit/MultiLineTextDirectEditManager.java` overlays a native text control and suspends the global actions while open.
- **Drag and drop:** from the model tree, same model only: elements land in a 150 by 100 grid together with their relationships (holding the copy key leaves the relationships out). From the palette. Between diagrams there is only copy and paste.
- **Keyboard:** GEF's key handler, an Eclipse key-binding context, and `D/PaletteKeyHandler.java` for per-type tool shortcuts.
- **Nesting:** every element figure is a container; child bounds are relative to the parent and must be at or above 0. A preference shows a dialog that creates the implied relationship (`CreateNestedArchimateConnectionsWithDialogCommand`, 392 lines). Connections implied by nesting are hidden (`NestedConnectionEditPartFilter`).
- **Align and match size:** GEF's stock actions.
- **Order:** the index in the parent's child list (`D/actions/ObjectPositionAction.java`). Connections always draw above all objects.
- **Tree link:** select in tree, and from the tree back to the diagram.
- **Copy, cut and paste:** `D/actions/CopySnapshot.java` (929 lines) deep-copies into a clipboard that lives inside the app, not the system clipboard. Paste lands at the mouse; Paste Special chooses between referring to the same concepts and duplicating them; pasting into another model also copies profiles and images.
- **Delete:** from the view only, or from the model (the concept, all its relationships and every reference on every view); deleting a container can keep its children.

## 5. Commands and how the screen follows the model

- **Commands** (`D/commands/`): 34 classes. Create and add 7, delete 2, geometry 1, bendpoints 5, connection changes 6 (reconnect, invert, line type, router, text position), appearance 13 (thin wrappers that set one field). More commands live inside policies and actions.
- **Undo:** one command stack per model (`…/editor/model/impl/EditorModelManager.java`), shared by every diagram editor and the tree. Compound commands are used heavily. No command is non-undoable. Several commands open a dialog or start text editing inside `execute()`. Grid, zoom and selection are view state, not commands.
- **Propagation:** each edit part listens to its diagram object, and to the ArchiMate concept and the model for profiles.
  - Add, remove, move: rebuild children and connections.
  - Bounds: update the layout.
  - Locked: reinstall policies.
  - Anything else: redraw the figure.
  - A connection redraws and re-reads its bendpoints on any change.
  - After every undo-stack change the editor re-renders all figures that have a label expression.
- **Preferences:** every edit part also listens to the preference store.

## 6. Other drawing targets

- **Images:** `D/util/DiagramImageFactory.java` builds a viewer without a window, with the same edit parts, takes the printable layers, computes the minimum bounds and paints at scale 0.1 to 5.
- **Formats:** PNG, JPG and BMP (`D/ImageExportProvider.java`). SVG and PDF come from the `export.svg` plug-in, which repaints the same figures through a Java2D bridge.
- **Printing:** `D/actions/PrintDiagramAction.java`, GEF's print operation.
- **Previews:** `…/editor/ui/FigureImagePreviewFactory.java`.

## 7. Visual state

- **Viewpoints,** two modes: ghost (fill alpha capped at 100, grey icon) or hide (a filter; switching rebuilds the diagram).
- **Feedback:** a two-pixel blue rectangle on drop and connect targets; selected connections optionally blue and one pixel wider.
- **Animation:** only on undo or redo of some commands and on a router change (`D/util/AnimationUtil.java`).
- **Drill-down:** double-click a view reference to open that view.
- **Performance:** a small per-figure cache and an image cache, nothing else. Line jumps cost n² per paint.

## 8. Hard to port

1. **Text layout decides how a diagram looks.** Draw2D's wrapping and the platform's font metrics set the wrap points, the group tab width and the legend size. Fonts are stored as SWT font strings. Core Text will wrap labels differently unless Draw2D's wrap rules are reproduced on top of Core Text's measurements.
2. **Default sizes.** Width and height of -1 mean "default". Models older than 3.0.0 are fixed on load (`FixDefaultSizesHandler`); the default itself (120 by 55) is a user preference.
3. **Integer geometry and pixel rules:** the line-width offset, truncation in anchors and arcs.
4. **Routing has to be reproduced exactly,** because none of it is stored except the manual bendpoints:
   - the fan router's spreading,
   - the Manhattan router,
   - the weighting of relative bendpoints,
   - every anchor class,
   - the label locators,
   - the scaling of the arrowhead templates.
5. **GEF's request, policy and command choreography,** including dialogs inside `execute()`. The magic connector's own comments call it a kludge. This should be redesigned, not transliterated.
6. **GEF internals and the fork.** The build targets `archimatetool.com/downloads/p2-gef/archi-3.29`; `D/CustomPaletteEditPartFactory.java` imports GEF internals; the grid-snapping classes are patched copies of GEF code.
7. **SWT specifics:** pattern fills, the XOR marquee, image export through `GC`, printing, modal menu loops, moving a control to another window, the native text overlay.
8. **Platform workarounds to leave behind:** Windows dash scaling, Wayland, the Mac undo filter.

## Not verified

- GEF and Draw2D source is not in the repo, so layer order, default handle look, the wrap algorithm, and whether `HierarchicalGridLayer` and the zoom-at-mouse policy exist only in the fork are *Inferred*. The spec that ports routing and text must read the GEF 3.29 fork's source.
- Read in outline only: `MagicConnectionCreationTool`, `CopySnapshot`, `NewElementHandler`, the two dialog commands.
- By name only: `D/dialog/`, `D/wizard/`, `FormatPainterInfo`, `DiagramEditorFindReplaceProvider`.
- About 10 of the 45 element figures were read in full; the rest were checked by search.
