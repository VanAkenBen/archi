# RND-15 Viewpoints and hidden nested connections

Milestone: M2 · Depends on: RND-08, RND-10, MDL-04 · Introduces: the ghost and hide modes; the filter for connections implied by nesting

## 1. Goal

Two rules decide that something on a view is drawn differently or not at all, without any change to the file. First: an ArchiMate view can have a viewpoint, which allows some concept types and not others. What is not allowed is drawn pale ("ghosted") or, in the other mode, left out. Second: when an element is drawn inside another element, the connection between the two is not drawn, because the nesting already shows the relationship. This spec adds both rules to the renderer, as the Java app has them, so a view shows the same objects and lines in both apps.

## 2. Click-through test

There is no window yet. The spec's picture test draws each view with the figures of RND-03 to RND-09 and RND-16.

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ViewpointPictureTests`. It passes and writes pictures to `.derived/pictures/RND-15/viewpoints-and-nesting/`.
2. Open `<id of the view "Organization viewpoint">.png` next to its Java picture in `native/Reference/5.12.1/viewpoints-and-nesting/views/`. The business actor, role and location look normal. The application component and the node are pale, with a grey icon and grey text. The line from the actor to the application component is grey; the line between the actor and the role is black. The junction and the note look normal.
3. Open `<same id>-hide.png`. The application component, the node, what is nested in them and their lines are gone. To see the same in the Java app: Preferences → Diagram, clear "Ghost disallowed concepts in a View (hide them otherwise)", open the view, and set the option back afterwards.
4. Open the picture of the view "Nesting". The child drawn inside its parent has no line to it, although the file has one. The same two elements drawn side by side, lower on the view, have their line. So in the Java picture.

## 3. Data model

In `ArchimateRendering`:

- `ViewpointMode`: ghost or hide. One switch for the whole renderer, default ghost. It goes in with every drawing, next to the switches of RND-09 and RND-13.
- `ViewFilter`: for a view, which objects and connections are drawn, and which of those are ghosted. RND-10 and RND-11 route only the connections it lets through.
- Every figure and connection figure gets one more input: enabled or not.

Whether a concept type is allowed in a viewpoint comes from MDL-04. Nothing is added to the model.

## 4. Java reference

Under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/editparts/ArchimateDiagramPart.java`, `ViewpointEditPartFilter.java`, `AbstractFilteredEditPart.java`: the hide mode.
- `diagram/editparts/AbstractArchimateElementEditPart.java`, `diagram/figures/AbstractDiagramModelObjectFigure.java`, `diagram/figures/connections/AbstractArchimateConnectionFigure.java`: the ghost mode.
- `diagram/editparts/AbstractDiagramPart.java`, `NestedConnectionEditPartFilter.java`, `model/DiagramModelUtils.java` (`shouldBeHiddenConnection`), `preferences/ConnectionPreferences.java`: nested connections.
- `preferences/PreferenceInitializer.java`: the defaults.
- `com.archimatetool.model/src/com/archimatetool/model/viewpoints/ViewpointManager.java`: `isAllowedDiagramModelComponent` (MDL-04).

Draw2D, read in the compiled classes of the installed Java app: `Shape.paintFigure` and `text/TextFlow.paintFigure` for the disabled look.

**Who is judged.** Only ArchiMate objects and connections on an ArchiMate view. Notes, groups, view references, images and plain connections are always allowed, and so is everything on sketch and canvas views.

- An object is allowed when its concept's type is allowed. Junctions and groupings always are. A view without a viewpoint, or with an unknown one, allows everything.
- A connection is allowed when its relationship's type is allowed and both its ends are allowed.
- An object nested in a ghosted object is judged by its own type.

**Ghost mode**, the default (`VIEWPOINTS_GHOST_DIAGRAM_ELEMENTS` is true). What is not allowed is drawn "disabled":

- An object's fill opacity is the smaller of its own and 100 (of 255). Its line opacity is 100. The fill and line colours stay.
- Its built-in icon is light grey (192, 192, 192), whatever icon colour is set.
- Its text is drawn twice: first one unit to the right and down in the "lightest" colour, then in place in the "darker" colour.
- A connection's line and its line ends are drawn twice in the same way: first moved by (1, 1) in the lightest colour, then in place in the darker colour, whatever line colour is set. A hollow line end keeps its white fill. The ball at the source of an assignment is filled with the darker colour. The label is drawn like an object's text.
- The lightest and darker colours are system colours of the Java toolkit (`ColorConstants.buttonLightest` and `buttonDarker`). *Not verified:* their values on a Mac.

**Hide mode** (the setting off). What is not allowed gets no figure:

- An object that is not allowed is left out with everything nested in it, allowed or not.
- A connection that is not allowed is left out.
- *Assumed:* a connection with an end that is not drawn is left out too. *Not verified:* what the Java app draws for a plain connection to a hidden object, or for a connection to an allowed object nested in a hidden one.
- A legend still lists the types of hidden objects (RND-14): it reads the model, not the figures.
- What is left out does not count for the size of a picture (EXP-01).

**Nested connections** (`USE_NESTED_CONNECTIONS` is true and `HIDDEN_RELATIONS_TYPES` holds all 11 relationship types by default). A connection is not drawn when:

1. it is an ArchiMate connection between two ArchiMate objects of which one directly contains the other, and its relationship type is in the set; or
2. it is a plain connection between two objects of which one directly contains the other; or
3. its source is a connection: it is then drawn exactly when that connection is, and its target is not looked at; or
4. its target is a connection: likewise.

The tests are tried in this order, and the first whose condition holds decides. "Directly contains" means parent and child; a grandchild does not count. The direction of the connection does not matter. This filter is on every kind of view. In hide mode both filters apply.

**Different on purpose**

- *Assumed:* the two colours of the disabled look are fixed values, read from the Java picture of the new corpus model, not the system's own colours.
- *Assumed:* nested connections are always hidden, for all 11 types, as the Java app does by default. Its two settings for this ("Enable implicit connections in Views for nested elements" and the list of types) are not carried over.
- The Java app rebuilds the view when the mode changes. Here the filter is applied on every draw.

## 5. UI on macOS

None: no screen. Choosing a view's viewpoint is CNV-14.

## 6. Automation

None.

## 7. File compatibility

Reads the view's `viewpoint` and the nesting of objects; writes nothing. A hidden connection stays in the file. This spec adds the corpus model `viewpoints-and-nesting.archimate`, written by hand, and its reference output from `scripts/reference.sh --model viewpoints-and-nesting`. Its views:

- "Organization viewpoint" (`viewpoint="organization"`): a business actor, role and location; an application component and a node, with an allowed element nested in the node; a junction, a grouping, a note and a group; connections between allowed elements, from an allowed to a ghosted one, and an aggregation and a specialization ending on a ghosted one; one connection with a label.
- "Nesting": a parent with a child and a composition between them; the same pair side by side; a grandchild with a relationship to the grandparent; a plain connection from a group to a note inside it; a connection that ends on a hidden connection.

## 8. Localization

None.

## 9. Tests

- L1 Unit: from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/DiagramModelUtilsNestedRelationsTests.java` the tests `testIsNestedConnectionTypeRelationship` and `testShouldBeHiddenConnection`, without their part that switches the setting off. The rest of that class is about creating relationships and belongs to CNV-04.
- L1 Unit, new: for both views of the corpus model, the list of drawn objects and connections and the list of ghosted ones, in ghost mode and in hide mode; the four nested cases one by one, in both directions.
- L2 Parity, ghost mode only, on `viewpoints-and-nesting`: the line probe of RND-10 with the darker colour for ghosted connections and the line colour for the others; no line pixels along the route of a hidden connection, outside the boxes; and for every object the colour of its fill, 4 units in from its bottom-left corner, against the Java picture.
- Hide mode has no reference picture: the reference output is made with the Java app's default settings. It is covered by L1 and by step 3 of the click-through.
- After this spec the line probes of RND-10 and RND-11 run on the filtered connections.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
