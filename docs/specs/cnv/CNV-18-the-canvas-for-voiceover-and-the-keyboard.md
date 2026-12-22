# CNV-18 The canvas for VoiceOver and the keyboard

Milestone: M4 · Depends on: CNV-06, CNV-13 · Introduces: accessibility elements and keyboard editing on the canvas

## 1. Goal

The canvas is one custom-drawn view, so the system knows nothing of what is on it unless the app says so. After this spec VoiceOver reads a view object by object: name, type, state, what it contains and what it is connected to. Every object and connection can be reached with the keyboard, and every edit of CNV-01 to CNV-17 can be done without a pointer. Handles, guides and the focus mark stay visible with increased contrast. The Java app has none of this; here it is part of the reason the app exists (D-2, DESIGN §6).

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Service Realisation View". Put the mouse aside. Turn on VoiceOver (⌘F5).
2. Press Tab until the canvas has the focus. VoiceOver says the view's name, "diagram", and the number of objects.
3. Interact with the canvas (VO-Shift-↓) and move with VO-→. Each object is read as its label, its type and its state, for example "Customer, Business Role, 5 connections". After the objects come the connections: "Serving relationship, from Claims Payment Service to Customer".
4. Stop interacting and use the arrow keys: the selection moves from object to object and VoiceOver follows it. Move into a group in "Layered View" and out again; go from an object to one of its connections and on to its other end.
5. Open the rotor (VO-U): the lists Elements and Connections hold every object and connection of the view. Choose one that is off screen: the view scrolls to it.
6. On an element open the actions (VO-Command-Space): Edit Name, Show in Model Tree. Open its context menu (VO-Shift-M): the menu of CNV-01 with every later spec's items.
7. Without a pointer, on a new view (CNV-16): create two elements (⇧A), name them, connect them (Edit > Connect…), move one and set its size with the inspector's X, Y, Width and Height, put both in a new group (Edit > Move Into Container), align them, change a fill colour, add the view "Layered View" from the tree (Add to View), delete one element from the view, undo everything. VoiceOver announces each result.
8. Turn VoiceOver off. Turn on Full Keyboard Access and repeat step 7: the focus mark is always visible and nothing needs the pointer.
9. Turn on Increase Contrast, in the light and in the dark appearance: the selection outline, the handles, the alignment guides and the focus mark stand out clearly from the view and from the objects' own colours.
10. Run Accessibility Inspector's audit on the window: no issue on the canvas.

## 3. Data model

No model change. New in `ArchimateCanvas`:

- `CanvasAccessibilityElement`: one accessibility element for a diagram object or a connection. It has no view of its own; the canvas owns it. Assumed: default P6, one AppKit view drawing with Core Graphics; with another outcome of FND-04 the same elements hang on whatever draws.
- No new command type. Move Into Container, Move Out of Container and Add to View give the commands of a drop in CNV-04 and CNV-07; the position and size fields in the inspector give the set-bounds command of CNV-02.

## 4. Java reference

None for accessibility. No class under `com.archimatetool.editor/src/com/archimatetool/editor/diagram/` gives GEF an accessible edit part, so a screen reader finds one empty canvas in the Java app.

For the keyboard: `com.archimatetool.editor/src/com/archimatetool/editor/diagram/AbstractDiagramEditor.java` (`configureGraphicalViewer`) installs GEF's `GraphicalViewerKeyHandler`, which is not in this repo. As known from GEF 3.x, and to be checked in the Java app: the arrow keys move the selection to the nearest object in that direction, ⌥↓ goes into a container and ⌥↑ out of it, `/` goes from an object to its connections and an arrow key from a connection to one of its ends, Shift extends the selection. The keys that move the selection are CNV-01's; this spec does not change them. `com.archimatetool.editor/plugin.xml` holds the Java app's other shortcuts, carried over by the specs that own the commands.

Different on purpose: everything below is new, for a reason the Java app does not have (CLAUDE.md: accessibility on every screen).

## 5. UI on macOS

**Skills:** load `ios-accessibility` first, and its `references/a11y-patterns.md` for custom AppKit views; `apple-hig` for the focus and contrast rules; `swiftui-pro` and `ios-localization` for the inspector rows and the strings.

What the vendored skill asks of a custom-drawn AppKit view, and how the canvas meets it:

- **Elements without a view.** Each drawn item that means something is an `NSAccessibilityElement` with the canvas as its parent: role, label, value, frame, actions.
- **The canvas** has the role layout area (`NSAccessibilityLayoutArea`). Label: the view's name and "diagram". Value: the number of objects and connections. It answers for its children, its selected children and its focused element.
- **A diagram object** has the role layout item (`NSAccessibilityLayoutItem`).
  - Label: the text the object shows (the name, a note's text, the result of a label expression).
  - Role description: the type, "Business Actor", "Note", "Group", "View reference", "Legend", "Junction", with the specialization's name before it when there is one.
  - Value: the states that matter, in this order: "selected" is the system's; "locked"; "not in viewpoint" for a ghosted object; "contains N objects" for a container; "N connections".
  - Children: the objects nested in it. Frame: its bounds on screen at the current zoom and scroll.
  - Setting its frame from an assistive app moves and resizes it with the set-bounds command of CNV-02, under the same rules.
- **A connection** is a layout item too. Label: its name, if any. Role description: the relationship type and "relationship", or "Connection". Value: "from" the source's label "to" the target's label. Frame: the bounds of its route.
- **Order.** Children are read top to bottom, then left to right, by their top-left corner; a container's children directly after it, inside it; connections after all objects, in the order of their source. Assumed.
- **What is left out:** grid, guides, handles, and anything not drawn: objects a viewpoint hides and connections hidden by nesting (RND-15).
- **Identifier.** Each element's accessibility identifier is the model id of its object, so UI tests of every canvas spec can find an object.
- **Actions.** Press selects the element. Show Menu opens the canvas context menu for it. Scroll To Visible scrolls the view. Custom actions: Edit Name (in-place editing, CNV-03), Show in Model Tree (CNV-14), Open View on a view reference (CNV-13).
- **Rotors.** Two custom rotors on the canvas: Elements (ArchiMate objects by label) and Connections.
- **Notifications.** Selected children changed, when the selection changes. Focused element changed, when the keyboard selection moves. Layout changed, with the elements concerned, after objects are added, removed, moved, resized or nested. Value changed, after a rename or a change of state. An announcement for a result that moves no focus: "Aligned 3 objects left", "Connected Claims Payment Service to Customer, Serving", "Pasted 2 objects", "Undo Align Left".
- **Focus.** The canvas is one stop in the window's Tab order. Inside it the keyboard selection is the focused element and is drawn with the system's focus ring colour around the primary selection, at every zoom. When the in-place editor, a popover, a menu or a sheet closes, the focus returns to the object it was opened from.
- **Contrast and motion.** With Increase Contrast the selection outline, handles, guides and drop highlights use the system's high-contrast colours and a thicker line. The objects' own colours are the diagram's and do not change (D-9). Nothing on the canvas depends on colour alone: selection has handles, a locked object has no handles, ghosting is also spoken. With Reduce Motion the canvas does not animate scrolling to an element.

Pointer-free paths, per spec. Where the owning spec already built the path, this spec checks it with VoiceOver and Full Keyboard Access; where not, it adds it.

| Spec | With a pointer | Without |
|---|---|---|
| CNV-01 | click, Shift-click, marquee, context menu | arrow keys, Shift to extend, ⌘A, Select Objects of Same Type; the context menu of the selection with the system's key for it (⌃Return; check on macOS 27) and with VoiceOver's Show Menu |
| CNV-02 | drag to move, drag a handle to resize | four number fields X, Y, Width, Height in the inspector; VoiceOver's own move and resize through the element's frame; keys that nudge only if CNV-02 has them, because the arrow keys alone move the selection |
| CNV-03 | palette and click; click to edit a name | ⇧A (CNV-15); the palette by Tab; Return edits the name, Esc cancels |
| CNV-04 | drag into or out of a container | Edit > Move Into Container: every selected object goes into the object selected last, if that is a container. Edit > Move Out of Container: to the parent's parent. The relationships CNV-04 offers on nesting are offered here too |
| CNV-05 | drag from source to target; drag an end | Edit > Connect… (CNV-15) with two objects selected; this spec adds the plain connection to it for a pair that is not two ArchiMate objects. Reconnecting an end: not without a pointer, see below |
| CNV-06 | drag on a line | Delete Bendpoints and the router from the menu. Adding and moving a bendpoint: not without a pointer, see below |
| CNV-07 | drag from the tree | Add to View in the tree's context menu and the Edit menu: the selected concepts and views go onto the view in front, at the middle of its visible part, with the layout and the relationships of a drop |
| CNV-08, CNV-09 | menus and keys | the same keys; a paste without a pointer position lands where CNV-08 says |
| CNV-10 to CNV-17 | as each spec says | the keyboard path each spec states |

Assumed: Move Into Container, Move Out of Container and the Position and Size fields below are commands the Java app does not have; they are added so that nesting and resizing need no pointer. Add to View is built in CNV-07 and used here.

Assumed: reconnecting an end and adding or moving a bendpoint have no pointer-free path in the first release. The same result is reached by deleting the connection from the view and connecting again, and by the Manhattan router. The owner is asked.

- **Inspector, Position and Size:** X, Y, Width and Height as number fields with steppers for the selected object, in the parent's coordinates. Several objects selected show the first one's values; a change goes to all.

## 6. Automation

None.

## 7. File compatibility

None of its own. The new commands write what CNV-02, CNV-04, CNV-05 and CNV-07 write.

## 8. Localization

New strings in the String Catalog: "diagram", the role descriptions that are not type names (View reference, Connection, "%@ relationship"), the value phrases ("locked", "not in viewpoint", "contains %lld objects", "%lld connections", "from %@ to %@") with plural forms, the action names, the two rotor names, every announcement, Move Into Container, Move Out of Container, Add to View, and X, Y, Width, Height. Type names come from MDL-01 and MDL-02.

## 9. Tests

- **L1 Unit** (`ArchimateCanvasTests`): for `Archisurance`, "Layered View": the element tree mirrors the nesting; the reading order; label, role description and value of an element, a group, a note, a view reference, a connection, a ghosted and a locked object; hidden objects are absent; the frame of an element at 50% and 200% zoom and after scrolling. Move Into Container and Move Out of Container give the commands of a drop; Add to View gives the command of a drop; setting an element's frame gives the set-bounds command.
- **L2 Parity:** none.
- **L3 UI:**
  - The whole of click-through step 7 as one XCUITest that uses the keyboard only, finding objects by identifier.
  - Arrow keys move `hasFocus` from element to element; after the in-place editor and the ⇧A popover close, the focus is back on the object.
  - The accessibility audit (`performAccessibilityAudit()`) with a view open and objects selected, in the light and in the dark appearance, with no exception for the canvas.
  - Not automated, and listed in the pull request as done by hand: steps 3 to 6 with VoiceOver, step 8 with Full Keyboard Access, step 9 with Increase Contrast.
- **L4 Performance:** with a view of `large` (100 objects) building the elements takes under 50 ms and does not slow drawing or a drag; elements are made when an assistive app first asks for them.

## 10. Done when

Tested code is merged to `dev` and the click-through passes, with VoiceOver and with Full Keyboard Access.
