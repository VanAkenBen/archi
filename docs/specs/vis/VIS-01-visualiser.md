# VIS-01 Visualiser

Milestone: M5 · Depends on: RND-09, INS-04 · Introduces: graph view with its own layout

## 1. Goal

The Visualiser draws the selected element in the middle of a graph of everything it is related to: elements as labelled boxes, relationships as lines with their ArchiMate line ends. It is a way to look at the model, not at a view: nothing in it is stored and nothing in it edits the model. Depth, direction and three filters decide how much is shown. The layout is our own; it does not have to place nodes where the Java app does.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate`. Window > Visualiser, or ⌥⌘6.
2. Select the business actor Client in the tree: the Visualiser shows Client, marked as the focus, the elements it has a relationship with, and a line for each relationship with the same line style and ends as on a view. The bar above reads "Client (Viewpoint Filter: None, Element Filter: All, Relationship Filter: All)".
3. Set Depth to 2 and then 3: the graph grows by one step each time. Set Direction to Outgoing, then Incoming: only relationships in that direction are followed.
4. Choose the Organization viewpoint as filter: only elements that viewpoint allows remain. Set it back to None. In Relationship Filter choose Assignment only; then All.
5. Drag a node aside: it stays there. Press Layout: the graph is laid out again. Pinch or use View > Zoom In: it zooms.
6. Double-click a neighbour: it becomes the focus. Back returns to Client, and the node dragged in step 5 is where it was left.
7. Turn Pin on and select another element in the tree: the graph stays. Turn Pin off: it follows.
8. Choose Select in Model Tree on a node: the tree of the model window selects it.
9. Choose Copy As Image and paste into Preview: the graph. Choose Export As Image… and save a PNG.
10. Do steps 2 to 4 in the Java app (Window > Visualiser): it shows the same elements and relationships. Where they are placed may differ.

## 3. Data model

In `ArchimateFeatures`, without AppKit. No model type changes.

- `VisualiserContent`: the settings `depth` (0 to 5), `direction` (both, incoming, outgoing), `viewpoint`, `elementFilter` and `relationshipFilter` (sets of types; empty means all). For a concept it returns the relationships to show.
- `SpringLayout`: positions for a set of nodes and edges. The same input gives the same positions.
- Settings: depth, direction, viewpoint and the two filters, remembered between runs.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.zest/src/com/archimatetool/zest/`: `ZestViewerContentProvider.java` (what is shown), `ZestViewerLabelProvider.java` (how it looks), `ZestView.java` (commands, filters, the bar), `DrillDownManager.java`, `ZestGraphViewer.java`, `ExportAsImageAction.java`, `CopyZestViewAsImageToClipboardAction.java`, `PreferenceInitializer.java`, `messages.properties`; the key binding in `com.archimatetool.zest/plugin.xml`. The layout is Eclipse Zest's spring layout, which is not in this repository and is not ported.

Behaviour that must match:

- **Input.** The first selected object when it is an element or a relationship, or a diagram object or connection that shows one. A concept that was deleted gives an empty graph. With Pin on, selections are ignored.
- **A relationship as input** shows that relationship alone, with its two ends.
- **An element as input.** Starting at the element with a count of 0, and never visiting a concept twice:
  - Stop when the count is above `depth`; otherwise add 1 to the count.
  - For every relationship that has the concept as source or target, the other end is the "other" and the direction is outgoing when the concept is the source.
  - The relationship is shown when the viewpoint allows the other's type, the relationship filter lets its type through, the direction fits, and the other is an element that the element filter lets through.
  - The walk goes on from the other when the viewpoint allows its type, the relationship filter lets the relationship through and the direction fits. So it also passes through an element the element filter hides, and through a relationship that is the end of another relationship, without showing them.
- **Nodes** are the two ends of every relationship shown.
- **Depth** is offered as "Depth 1" to "Depth 6" for the values 0 to 5. The default is 0: direct neighbours only.
- **Filters.** Viewpoint: None or one of the 25 viewpoints. Element Filter: All, or any number of types, grouped as Strategy, Business, Application, Technology, Physical, Motivation, Implementation and Migration, Other. Relationship Filter: All, or any number of the eleven types. Direction: Both, Incoming, Outgoing. Choosing All clears the other choices of that filter.
- **The bar** above the graph: the focus's label and icon, then "(Viewpoint Filter: …, Element Filter: …, Relationship Filter: …)", with All or the chosen types in square brackets.
- **Look.** A node shows the element's icon and name. The focus is in italics on a light blue-violet background (200, 200, 255). A relationship is a black line of width 1 with the line style and ends of its type as on a view (RND-09), an access relationship according to its access type, and its name as label, for an influence followed by its strength.
- **Go Into.** A double-click on a node, or Go Into, makes it the focus; Back and Home return. Positions of nodes moved by hand are kept per focus while the Visualiser is open.
- **Commands:** Layout, Pin, Select in Model Tree, Copy As Image to Clipboard, Export As Image…, zoom in, zoom out and actual size, select all.
- **When the model changes** the graph is made again for the same focus.

Different on purpose:

- **Layout.** Our own force-directed layout in place of Zest's: nodes repel, relationships pull, the focus starts in the middle. It starts from fixed positions and runs a fixed number of steps, so it can be tested. Positions differ from the Java app's.
- Assumed: the Manhattan Router option is left out. Lines are straight.
- The settings that animate the layout in the Java app are left out. The background is the system's, and node colours follow the light and dark appearance, except that the focus stays marked (D-2, D-12).
- Assumed: like the Navigator (NAV-02) the Visualiser is a window of its own that shows the front model window's selection. It is a normal window, not a floating panel, because it needs room.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- Window > Visualiser with ⌥⌘6, the Java app's shortcut on a Mac. One window for the app; its title names the model.
- Toolbar: Back, Home, Pin, Layout, and a Filters menu with the sub-menus Depth, Viewpoint Filter, Element Filter, Relationship Filter and Direction, as standard menus with check marks. Under the toolbar the bar of section 4.
- The graph: scrolls and zooms with the trackpad as a view does. Nodes can be selected and dragged; a drag moves the node only on screen. The context menu of a node has Go Into, Select in Model Tree and Show in Inspector.
- Export As Image… uses APP-05's export with its formats and save panel (PNG from EXP-01, PDF and SVG from EXP-02). Copy As Image puts the picture on the pasteboard as APP-05 does for a view.
- It is drawn through the drawing interface of RND-01 and reuses RND-09 for the lines. It is not the canvas of CNV-01: no palette, no handles, no change to the model.
- Accessibility: every node is an element with its name and type as label and "focus" as value where it applies; every line an element that reads "Client assigned to Insurant". Tab and the arrow keys move between nodes, Return goes into the selected node. The italic focus is also marked without colour, by a thicker border, for increased contrast.

## 6. Automation

None: the Java app has no command-line option for the Visualiser.

## 7. File compatibility

None: nothing is read from or written to a model file. An exported picture is a PNG, PDF or SVG as EXP-01 and EXP-02 write them.

## 8. Localization

The menu item, the toolbar items, the filter menus with "All", "None", "Both", "Incoming", "Outgoing" and "Depth %d", the eight group names, the bar's three labels and the spoken form of a line. Type and viewpoint names are the ones the app already has.

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.zest.tests/src/com/archimatetool/zest/ZestViewerContentProviderTests.java` (11 tests: depth, direction, viewpoint, element and relationship filters, the result for an element and for a relationship, source and destination). Add: the walk passing through a hidden element, a loop in the model, a deleted concept, and for `SpringLayout` that the same input gives the same positions and that no two nodes land on each other.
- **L2 Parity.** For a handful of elements of `Archisurance` and each depth, the set of relationship ids we show is the set the Java rules give. There is no reference output for it; the expected sets are worked out in the test from the rules above. Pictures are not compared.
- **L3 UI.** The Visualiser follows a selection, the bar shows the filters, Depth changes the number of nodes, Pin holds. The accessibility audit of the window in the light and the dark appearance.
- **L4 Performance.** The graph of an element of `large` at Depth 6 is laid out off the main thread; the time is measured and noted, and the window stays responsive meanwhile.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
