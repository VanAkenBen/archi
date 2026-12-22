# SKT-01 Editing sketch views

Milestone: M5 · Depends on: CNV-13 · Introduces: sketch palette and objects; New Sketch View; choosing a sketch view's background

## 1. Goal

A sketch view is a free drawing next to the ArchiMate views: actors, sticky notes, groups and plain connections, on a paper or cork background, with no ArchiMate rules. Sketch views are read, drawn and saved since M1 and M2, and APP-01 draws their background on screen. This spec makes them editable on the canvas of CNV-01: a palette of their own, making the view, choosing its background, and the few fields that only sketch objects have.

## 2. Click-through test

1. Copy `native/Reference/corpus/reports-test.archimate` to a scratch folder and open the copy. Open the view New Sketch: the palette shows Actor, Group, four connections and eight coloured stickies, and no ArchiMate elements.
2. In the tree, on the Views folder choose New > Sketch View. A view "New Sketch" is added and opens with the brown paper background.
3. Click the yellow sticky in the palette, then the view: a sticky of 135 by 70 appears and its text is being edited. Type two lines and click away.
4. Add an actor (75 by 100, named Actor) and a group. Drag the sticky into the group: it moves with the group from then on.
5. Choose Arrow Connection in the palette and drag from the actor to the sticky: an arrow, with no question about a relationship type. Do the same with Dashed Connection from the sticky to the group.
6. Click the view's background, so that the view itself is selected, and set Background to Cork in the inspector: the view lies on cork at once. Set it to None: a white ground. Undo twice: brown paper again.
7. Drag the view Default View from the tree onto the sketch: a view reference appears. Drag an element from the tree onto the sketch: it is refused.
8. Undo back to step 2 and redo everything.
9. Save and open the file in the Java app: the sketch looks the same and can be edited there. Change a sticky's colour in the Java app, save, and open again in ours.

## 3. Data model

None new. The model types are MDL-06's: sketch view (`background`), sketch sticky and sketch actor.

- A palette definition for sketch views, next to the one of CNV-03.
- `SketchModelFactory` in `ArchimateCanvas`: makes a new actor, sticky, group or connection with the defaults below.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.editor/src/com/archimatetool/editor/`: `diagram/sketch/SketchEditorPalette.java`, `SketchModelFactory.java`, `SketchEditor.java`, `ISketchEditor.java`, `SketchEditorContextMenuProvider.java`, `diagram/sketch/editparts/StickyEditPart.java`, `SketchActorEditPart.java`, `SketchGroupEditPart.java`, `SketchDiagramPart.java`, `diagram/sketch/policies/SketchConnectionPolicy.java`, `SketchDNDEditPolicy.java`, `diagram/policies/BasicConnectionPolicy.java`, `ui/factory/sketch/SketchActorUIProvider.java`, `SketchStickyUIProvider.java`, `SketchModelUIProvider.java`, `propertysections/SketchElementSection.java`, `SketchStickyNameSection.java`, `SketchModelBackgroundSection.java`, and `views/tree/actions/TreeModelViewActionFactory.java` (the new view).

Behaviour that must match:

- **Palette.** The tools every view has (select, the marquee kinds, format painter). Then Elements: Actor, Group, Line Connection, Arrow Connection, Dashed Connection, Dotted Connection. Then Stickies, eight entries all named Sticky, each a colour: (255, 255, 181), (181, 255, 255), (201, 231, 183), (255, 196, 0), (255, 255, 0), (96, 255, 96), (127, 127, 255), (255, 255, 255). A connection tool is put away after one use.
- **New actor:** name "Actor", size 75 by 100.
- **New sticky:** name "Sticky", size 135 by 70, text aligned left. The fill colour is stored unless it is the default, white. The line colour is stored: the default line colour for a sticky. Gradient and "derive the line colour from the fill" follow the user's settings, as for other new objects.
- **New group:** as a group in an ArchiMate view (CNV-13).
- **New connection:** a plain connection with `type` 0 (line), 1 (arrow: filled arrowhead at the target), 3 (arrow and dashed) or 5 (arrow and dotted), and the default colours. Its line style and arrowheads can be changed afterwards with the fields of CNV-11.
- **Connecting.** Any object of a sketch can be connected to any other. No rule is checked and no relationship is made.
- **Containers.** A group and a sticky hold other sketch objects. An actor does not.
- **Editing in place.** A sticky edits its text (`content`), on several lines. An actor and a group edit their name. The editor is CNV-20's. A new object starts in this edit when the setting "edit the name on create" is on.
- **From the tree.** Only views can be dropped: each becomes a view reference at the drop point, the next 150 further right, and after the row passes 400 from the start, back to the start and 100 lower. A view is not dropped onto itself, and the same view once per drop. Elements and relationships are refused.
- **New view.** New > Sketch View is offered on the Views folder and its sub-folders. The view is named "New Sketch" and its `background` is the user's default, which is 1 at first.
- **Background:** 0 None, 1 Brown Paper, 2 Cork. Changing it is one undo step named "Background", and the view shows the new ground at once. Drawing the paper and the cork is APP-01's (`diagram/sketch/BackgroundImageLayer.java`); this spec only changes the value. A picture exported from the view has no background, as APP-01 says.
- **Inspector.** An actor has name and documentation; a sticky has name and text; a sketch view has Background. Appearance, text position and the rest are as for other diagram objects.

Different on purpose: none in behaviour. The palette is CNV-03's native palette with other content, and the sticky entries show their colour as a swatch (D-2, D-12).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- The palette of CNV-03 shows the sketch entries when the front view is a sketch. A sticky entry's accessibility label names its colour ("Sticky, yellow"), so the eight are told apart without sight.
- New > Sketch View in the tree's context menu, next to New > ArchiMate View (TRE-01).
- Inspector: Background is a pop-up with None, Brown Paper and Cork, shown when a sketch view itself is selected. INS-01 leaves the fields of objects in a view to the specs that make them editable, so this pop-up, the sticky's name and text, and the actor's name and documentation are built here.
- Everything else is the canvas as built in M4: selection, move and resize, copy and paste, delete, alignment, appearance, the keyboard and VoiceOver (CNV-18, CNV-23). ArchiMate-only commands (viewpoint, magic connector, Generate View, the delete-from-model variant) are disabled in a sketch.

## 6. Automation

None: the Java app has no command-line option for sketch views.

## 7. File compatibility

- Reads and writes sketch views inside the normal model file, as `archimate:SketchModel`, `archimate:SketchModelSticky`, `archimate:SketchModelActor`, groups and plain connections. Nothing new goes into the file.
- A sketch made here opens and edits in the Java app, and the other way round. An unchanged model still saves to the same bytes (P3).
- Sketch views are not part of the CSV and exchange exports (XCH-02, XCH-04) and are part of the HTML report (RPT-01).

## 8. Localization

Palette entries and their descriptions, the eight colour names for accessibility, "New Sketch", "Sketch View", "Actor", "Sticky", the three background names and the undo name "Background".

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/sketch/SketchModelFactoryTests.java` (5 tests: what a new group, actor, sticky and connection hold). Add: the four connection types, the sticky's stored colours for white and for a colour, the positions of several views dropped at once, and that an element is refused.
- **L2 Parity.** A sketch built in a test from fixed steps (one of each palette entry, a nested sticky, two connections) is saved and compared with the file the Java app saves after the same steps, made once by hand and kept as a fixture beside the test. The corpus models with sketch views (`testmodel1`, `reports-test`, `Archisurance-exchange`) still save to their reference bytes after an edit and its undo.
- **L3 UI.** Steps 2 to 5 of the click-through on a test model, with the accessibility audit of the window with the sketch palette shown, in the light and the dark appearance.
- **L4 Performance.** None of its own: the canvas is CNV-01's.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
