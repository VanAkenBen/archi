# CNV-18 The canvas for VoiceOver

Milestone: M4 · Depends on: CNV-13, CNV-14, CNV-19, CNV-20 · Introduces: accessibility elements, reading order, focus, contrast and rotors on the canvas

## 1. Goal

The canvas is one custom-drawn view, so the system knows nothing of what is on it unless the app says so. After this spec VoiceOver reads a view object by object: what it shows, its type, its state, what it holds and what it is connected to. The keyboard selection is the accessibility focus and is always visible. Results of commands are announced. Handles, guides and the focus mark stay clear with increased contrast. UI tests can find any object on a view by its id. The Java app has none of this; here it is part of the reason the app exists (D-2, DESIGN §6). Doing every edit without a pointer is CNV-23.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Service Realisation View". Put the mouse aside. Turn on VoiceOver (⌘F5).
2. Press Tab until the canvas has the focus. VoiceOver says "Service Realisation View, diagram, 10 objects, 12 connections".
3. Interact with the canvas (VO-Shift-↓) and move with VO-→. Each object is read as what it shows, its type and its state, for example "Customer, Business Role, 5 connections". After the objects come the connections: "Serving relationship, Claims Payment Service serves Customer".
4. Stop interacting. Press Tab several times: the selection steps through the objects in the order VoiceOver read them, VoiceOver follows, and the focus ring is on the object it reads. Press ⌥Tab: the focus ring moves on and VoiceOver reads the next object, which is not selected; Space selects it too. Press ⌃Tab: the focus leaves the canvas for the next control.
5. Open "Layered View". A group is read as "Group" with "contains" and the number of its objects; interacting with it reads its children, not the rest of the view.
6. Open the rotor (VO-U): the lists Elements and Connections hold every object and connection of the view. Choose one that is off screen: the view scrolls to it and it is selected.
7. On an element open the actions (VO-Command-Space): Edit Name, Show in Model Tree. Choose Edit Name, type, press Return: VoiceOver is back on the object and reads the new name. Open its context menu (VO-Shift-M): the menu of CNV-19.
8. Set the viewpoint to Organization (CNV-14): an object outside it is read with "not in viewpoint". Choose View > Position > Align Left with three objects selected (CNV-10): VoiceOver says "Align Left". Undo: it says "Undo Align Left".
9. Zoom to 50% and to 400% and scroll: the VoiceOver cursor's outline stays on the object it reads.
10. Turn on Increase Contrast, in the light and in the dark appearance: the selection outline, the handles, the alignment guides and the focus ring stand out clearly from the view and from the objects' own colours.
11. Run Accessibility Inspector's audit on the window: no issue on the canvas.

## 3. Data model

No model change. New in `ArchimateCanvas`:

- `CanvasAccessibilityElement`: one accessibility element for a diagram object or a connection. It has no view of its own; the canvas owns it and makes it when an assistive app first asks. Assumed: default P6, one AppKit view drawing with Core Graphics; with another outcome of FND-04 the same elements hang on whatever draws.
- `AccessibilityDescription` (`ArchimateRendering`, no AppKit): for a diagram object or connection, its label, role description and value as plain strings, so they can be tested without a window.

## 4. Java reference

None for accessibility. No class under `com.archimatetool.editor/src/com/archimatetool/editor/diagram/` gives GEF an accessible edit part, so a screen reader finds one empty canvas in the Java app.

The Java app does put an object into words in two places, and the words here follow them. Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `ui/ArchiLabelProvider.java` (`getLabel`, `getDefaultName`, `getRelationshipSentence`).
- `diagram/figures/AbstractDiagramModelObjectFigure.java` (`getToolTip`) and `diagram/figures/connections/AbstractArchimateConnectionFigure.java` (`getToolTip`): the tooltips, which CNV-19 shows.
- `diagram/AbstractDiagramEditor.java` (`updateStatusBarWithSelection`): the status bar names the object selected last.

What carries over:

- **Name.** An object's name; when it is empty, the default name of its type ("Business Actor", "Note", "Group").
- **Type.** The type's default name, as in the tooltip's "Type:" line.
- **A relationship as a sentence** (`getRelationshipSentence`), with the names of its two ends: "{0} is composed of {1}", "{0} aggregates {1}", "{0} is assigned to {1}", "{0} realizes {1}", "{0} serves {1}", "{0} accesses {1}", "{0} influences {1}", "{0} triggers {1}", "{0} flows to {1}", "{0} is a specialization of {1}", "{0} is associated to {1}". When either end is a junction: "{0} connects to {1}", whatever the type.
- **The last selected object** is the one the Java app names; here it is the focused element.

Different on purpose: everything in section 5 is new, for a reason the Java app does not have (CLAUDE.md: accessibility on every screen).

## 5. UI on macOS

**Skills:** load `ios-accessibility` first, and its `references/a11y-patterns.md` for custom AppKit views; `apple-hig` for the focus and contrast rules; `ios-localization` for the spoken strings; `swiftui-pro` only for how the canvas is hosted.

What the vendored skill asks of a custom-drawn AppKit view, and how the canvas meets it:

- **Elements without a view.** Each drawn item that means something is an `NSAccessibilityElement` with the canvas, or its container's element, as parent: role, label, value, frame, actions, and notifications when they change.
- **The canvas** has the role layout area (`NSAccessibilityLayoutArea`). Label: the view's name. Role description: "diagram". Value: the number of objects and of connections. It answers for its children, its selected children and its focused element.
- **A diagram object** has the role layout item (`NSAccessibilityLayoutItem`).

| | Label | Role description | Value, in this order |
|---|---|---|---|
| Element | what the object shows: the name, or the result of its label expression (RND-12); the type's name when that is empty | the type's name, with the specialization's name before it when there is one | "locked"; "not in viewpoint" when ghosted; "contains N objects" when it has children; "N connections" when it has any |
| Junction | "And junction" or "Or junction" | "Junction" | "N connections" |
| Note | its text, or the result of its label expression | "Note" | "N connections" |
| Group | its name | "Group" | "contains N objects"; "N connections" |
| View reference | the referenced view's name | "View reference" | "N connections" |
| Legend | "Legend" | "Legend" | the number of types it lists |
| Image object | its name, or "Image" | "Image" | |
| ArchiMate connection | its name, if any | the relationship type's name and "relationship" | the Java app's sentence for it, with the two ends' labels; "not in viewpoint" when ghosted |
| Plain connection | its name, if any | "Connection" | "from" the source's label "to" the target's label |

- **Children and frame.** An object's children are the objects nested in it. Its frame is its bounds on screen at the current zoom and scroll; a connection's frame is the bounds of its route. Frames follow zooming and scrolling.
- **Selected** is the system's own state on each element; the canvas reports its selected children.
- **Order.** Children are read top to bottom, then left to right, by their top-left corner; a container's children inside it; connections after all objects of the view, in the order of their source. Tab and ⇧Tab step in this same order. Assumed.
- **What is left out:** grid, guides, handles, and anything not drawn: objects a viewpoint hides and connections hidden by nesting (RND-15).
- **Identifier.** Each element's accessibility identifier is the model id of its object or connection, so the UI tests of every canvas spec can find it.
- **Actions.** Press selects the element. Show Menu opens the context menu of CNV-19 for it. Scroll To Visible scrolls the view. Custom actions: Edit Name (CNV-20), Show in Model Tree (CNV-14), Open View on a view reference (CNV-13).
- **Rotors.** Two custom rotors on the canvas: Elements (ArchiMate objects by label) and Connections. Choosing an entry selects it and scrolls to it.
- **Notifications.**
  - Selected children changed, when the selection changes. Focused element changed, when the focus mark moves.
  - Layout changed, with the elements concerned, after objects or connections are added, removed, moved, resized, nested or reordered.
  - Value changed and title changed, after a rename, a change of text, of viewpoint or of lock.
  - An announcement after every command on the document's undo, and after undo and redo: the command's name as the Edit menu shows it ("Align Left", "Undo Align Left"). It comes from EDT-01's command names, so no other spec has to add one.
- **Focus.** The canvas is one stop in the window's key view loop; Tab enters it, and ⌃Tab and ⌃⇧Tab leave it, because the canvas uses Tab itself. Inside it one item has the focus mark: the item selected last, or the one ⌥Tab moved it to. It is the focused accessibility element and is drawn with the system's focus ring colour, at every zoom. When VoiceOver puts the keyboard focus on an element, the focus mark goes there and the selection does not change. When the in-place editor, a popover, a menu or a sheet closes, the focus returns to the item it was opened from.
- **Contrast.** With Increase Contrast the selection outline, handles, guides and drop highlights use the system's high-contrast colours and a line of 2 instead of 1. The objects' own colours are the diagram's and do not change (D-9).
- **Not by colour alone.** Selection has handles, a locked object has none, and ghosting is also spoken.
- **Reduce Motion.** The canvas scrolls to an element without animation.
- **Pointer path:** none is needed; VoiceOver's own pointer follows the elements' frames. **Keyboard path:** the keys below move the focus; VoiceOver's commands read, act and open the menu as above.

**Assumed:** the keys of the canvas. This is the one model for all canvas specs; the owner has not chosen. CNV-23 has the same table with the remaining keys and the palette.

| Key | What it does on the canvas | Spec |
|---|---|---|
| Tab, ⇧Tab | Select the next or previous item alone, in the reading order above, and scroll it into sight. It wraps around. | CNV-19 |
| ⌥Tab, ⌥⇧Tab | Move the focus mark to the next or previous item; the selection does not change. | CNV-19 |
| Space | Add the item under the focus mark to the selection, or take it out. An added item is the one selected last. It acts when the key is released, and only if nothing was dragged meanwhile: holding Space and dragging pans the view (CNV-01). | CNV-19 |
| Arrow keys | Move the selected objects by 1; with ⇧ by 10. With nothing selected they scroll the view. | CNV-02 |
| ⌥ with an arrow key | Resize the selected objects by 1 from the bottom right corner; with ⇧ by 10. | CNV-02 |
| Return | With one item selected: edit its name, or a note's text, in place. | CNV-20 |
| Esc | Cancels the innermost of: the in-place editor, an open menu, popover or sheet, a drag, an armed tool. With none of those it clears the selection. | CNV-01, CNV-03, CNV-20 |
| ⌃Tab, ⌃⇧Tab | Leave the canvas for the next or previous control of the window, as from a text view. Tab never leaves it. | CNV-19 |

## 6. Automation

None.

## 7. File compatibility

None: nothing is read from or written to a model file for accessibility.

## 8. Localization

New strings in the String Catalog: "diagram", "%lld objects", "%lld connections", "contains %lld objects" and the legend's count, each with plural forms; "locked", "not in viewpoint"; the role descriptions that are not type names (View reference, Connection, Image, "%@ relationship"); "And junction", "Or junction"; the twelve relationship sentences and "from %@ to %@"; the action names Edit Name, Show in Model Tree, Open View; the rotor names Elements and Connections. Type names come from MDL-01, MDL-02 and MDL-08.

## 9. Tests

- **L1 Unit:**
  - `AccessibilityDescriptionTests` (`ArchimateRenderingTests`): label, role description and value of an element with and without a name, with a specialization, with a label expression; a junction of each kind; a note, a group with children, a view reference, a legend, an image object; an ArchiMate connection of each of the eleven types and one that touches a junction; a plain connection; a ghosted and a locked object.
  - `ArchimateCanvasTests`, on `Archisurance`, "Layered View": the element tree mirrors the nesting; the reading order; hidden objects and nested-away connections are absent; the frame of an element at 50% and 200% zoom and after scrolling; each element's identifier is its model id.
  - No Java test exists for this.
- **L2 Parity:** none.
- **L3 UI:**
  - With `Archisurance`, "Service Realisation View": the canvas has ten objects and twelve connections as layout items, found by identifier; Tab moves the selection and the focused element in the reading order, ⌥Tab moves the focused element alone, and ⌃Tab takes the focus out of the canvas; after Edit Name and Return the focus is back on the object and its label is the new name.
  - The accessibility audit (`performAccessibilityAudit()`) with a view open and objects selected, in the light and in the dark appearance, with no exception for the canvas.
  - Not automated, and listed in the pull request as done by hand: steps 2 to 9 with VoiceOver and step 10 with Increase Contrast.
- **L4 Performance:** with a view of `large` (100 objects) the elements are built in under 50 ms, only when an assistive app first asks, and drawing and dragging are not slower with VoiceOver off.

## 10. Done when

Tested code is merged to `dev` and the click-through passes with VoiceOver on.
