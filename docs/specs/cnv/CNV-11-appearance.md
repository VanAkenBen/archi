# CNV-11 Appearance

Milestone: M4 · Depends on: CNV-05, INS-01 · Introduces: fill, line, font, alignment, opacity, gradient, icon colour; a connection's label visibility and position; a plain connection's line style and arrowheads; a junction's hidden arrowheads

## 1. Goal

A modeller changes how the selected objects and connections look: fill colour and gradient, fill and line opacity, line colour, width and style, icon colour, font and font colour, text alignment and text position. For a connection also whether its label shows and where; for a plain connection its line style and arrowheads; for a junction whether the arrowheads that touch it are hidden. The controls are standard Mac controls in the inspector, with the system's colour and font panels; the same commands are in the Edit menu, where the Java app has them. Each change is one step on the document's undo (EDT-01) and is stored so that the Java app reads it as its own.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Service Realisation View". Select one element and show the inspector's Appearance pane.
2. Choose a fill colour in the colour picker. The object changes at once. Choose Default: it has its type's colour again.
3. Set Gradient to Top, Fill Opacity to 100 and Line Style to Dashed. Each shows on the canvas.
4. Turn off "Derive from fill color" and pick a red line colour. The outline is red. Turn it on again: the line colour control is disabled and the outline follows the fill.
5. Select three objects. Set Line Width to Heavy and Text Alignment to Left. All three change, and Edit > Undo takes back one change for all three.
6. Press ⌘T, pick Helvetica Neue Bold 14 in the font panel. The labels of the selection change. Choose Default in the Font row: the labels use the system font again.
7. Select a connection and give it a name (INS-01). Besides line colour, line width, font, font colour and text alignment it offers Show Label, Label Position and Label Offset. Turn Show Label off: the name is gone from the view and still in the inspector. Turn it on, set Label Position to Source: the label sits at the source end and Label Offset is disabled. Set Middle and Label Offset to North East: the label sits above and to the right of the line's middle.
8. Open a copy of `native/Reference/corpus/testCopySnapshot.archimate`, "Default View", and select a plain connection that starts at a note. It also offers Line Style, Source Arrowhead and Target Arrowhead. Set Dashed, Hollow and Fill: the line is dashed with a hollow arrowhead at its source and a filled one at its target. An ArchiMate connection does not offer these three.
9. Create a junction and connect two elements to it with triggering relationships (CNV-03, CNV-05). Select the junction: font, alignment, gradient, line style and icon colour are not offered, and Hide Arrowheads is. Turn it on: the arrowheads of the connections that end at the junction are gone.
10. Give one element a font, a fill colour and a gradient, save both models, and open them in the Java app. The object shows that font, colour and gradient, the connections and the junction look as here, and the Java app's Properties show the same values. Change the font there, save, reopen here: the new font shows.
11. Do steps 2 to 5 and 7 with the keyboard only (Tab through the inspector, Space or the arrow keys on a control).

## 3. Data model

- `FontString` (`ArchimateModel`, from FND-03) gets a way to make a new string from a font the user chose: family name, height in points, bold, italic and the font's PostScript name. It gives `1|<family>|<height>|<style>|COCOA|1|<PostScript name>`, the form the Java app writes on a Mac. The height is written as Java prints a float (`12.0`, `10.5`); the style is 0, 1 (bold), 2 (italic) or 3.
- `AppearanceFeature`: the list of the appearance values below, with for each type of diagram object and connection whether it is offered. It ports `shouldExposeFeature`.

No model field is new: the attributes come from MDL-08 and the features from MDL-05.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- Inspector sections, in the order of the Java app's Appearance tab (`com.archimatetool.editor/plugin.xml`): `propertysections/FillColorSection.java` (with `propertysections/FillColorComposite.java`, `propertysections/GradientComposite.java`), `propertysections/FillOpacitySection.java` (`propertysections/OpacityComposite.java`), `propertysections/LineSection.java` (`propertysections/LineColorComposite.java`, `propertysections/LineWidthComposite.java`), `propertysections/LineSection2.java` (line opacity, `propertysections/LineStyleComposite.java`), `propertysections/IconColorSection.java`, `propertysections/TextAlignmentSection.java`, `propertysections/FontSection.java`.
- For connections and junctions, in the same tab: `propertysections/DiagramConnectionLabelSection.java`, `propertysections/DiagramConnectionLabelPositionSection.java` (with `propertysections/DiagramConnectionLabelPositionComposite.java` and `propertysections/DiagramConnectionLabelRelativePositionComposite.java`), `propertysections/DiagramConnectionLineStyleSection.java`, `propertysections/JunctionConnectionArrowsSection.java`.
- Edit-menu actions: `diagram/actions/FillColorAction.java`, `diagram/actions/OpacityAction.java`, `diagram/actions/OutlineOpacityAction.java`, `diagram/actions/LineWidthAction.java`, `diagram/actions/LineColorAction.java`, `diagram/actions/FontAction.java`, `diagram/actions/FontColorAction.java`, `diagram/actions/TextAlignmentAction.java`, `diagram/actions/TextPositionAction.java`.
- Commands: `diagram/commands/FillColorCommand.java`, `diagram/commands/LineColorCommand.java`, `diagram/commands/LineWidthCommand.java`, `diagram/commands/FontStyleCommand.java`, `diagram/commands/FontColorCommand.java`, `diagram/commands/FontCompoundCommand.java`, `diagram/commands/TextAlignmentCommand.java`, `diagram/commands/TextPositionCommand.java`, `diagram/commands/DiagramModelObjectAlphaCommand.java`, `diagram/commands/DiagramModelObjectOutlineAlphaCommand.java`, `diagram/commands/DiagramModelObjectLineStyleCommand.java`, `diagram/commands/ConnectionTextPositionCommand.java`, `diagram/commands/ConnectionTextRelativePositionCommand.java`, `diagram/commands/ConnectionLineTypeCommand.java`; all are `model/commands/EObjectFeatureCommand.java` (an attribute) or `model/commands/FeatureCommand.java` (a feature).
- `ui/ColorFactory.java` (colour strings, default and derived colours), `ui/FontFactory.java`, and `shouldExposeFeature` in `ui/factory/IObjectUIProvider.java` and its overrides.
- `diagram/figures/connections/AbstractArchimateConnectionFigure.java` (`usePlainJunctionDecoration`): what a junction's hidden arrowheads do.

What each control stores:

| Value | Stored as | Values | Not written when |
|---|---|---|---|
| Fill colour | attribute `fillColor` | `#rrggbb`, lower case | Default: the type's colour (RND-03) |
| Gradient | feature `gradient` | −1 none, 0 top, 1 left, 2 right, 3 bottom | −1 |
| Fill opacity | attribute `alpha` | 0 to 255 | 255 |
| Line colour | attribute `lineColor` | `#rrggbb` | Default |
| Derive line colour | feature `deriveElementLineColor` | `true`, `false` | `true` |
| Line width | attribute `lineWidth` | 1 normal, 2 medium, 3 heavy | 1 |
| Line opacity | feature `lineAlpha` | 0 to 255 | 255 |
| Line style | feature `lineStyle` | 0 solid, 1 dashed, 2 dotted, 3 none | the type's default: solid, dashed for a grouping |
| Icon colour | feature `iconColor` | `#rrggbb` | Default (empty) |
| Font | attribute `font` | an SWT font string | Default |
| Font colour | attribute `fontColor` | `#rrggbb` | Default (black) |
| Text alignment | attribute `textAlignment` | 1 left, 2 centre, 4 right | 2 |
| Text position | attribute `textPosition` | 0 top, 1 centre, 2 bottom | 0 |
| Show label, connection | feature `nameVisible` | `true`, `false` | `true` |
| Label position, connection | attribute `textPosition` | 0 source, 1 middle, 2 target | 1 |
| Label offset, connection | feature `textRelativePosition` | 2 centre, 1 north, 4 south, 16 east, 8 west, 17 north east, 9 north west, 20 south east, 12 south west | 2 |
| Line style and arrowheads, plain connection | attribute `type` | the sum of one of each: line 0 solid, 2 dashed, 4 dotted; source arrowhead 0 none, 8 fill, 32 hollow, 128 line; target arrowhead 0 none, 1 fill, 16 hollow, 64 line | 0 |
| Hide arrowheads, junction | feature `hideJunctionArrows` | `true`, `false` | `false` |

Behaviour that must match:

- **Several objects.** A control is shown only when every selected object offers that value. It shows the value of the first selected object. A change makes one command per selected object that offers the value and is not locked (CNV-14); objects that already have the value get none; all of them are one undo step.
- **What is offered** (`shouldExposeFeature`): an element, a group, a note: everything, icon colour for elements only. A junction: fill colour, fill opacity, line colour, derive line colour, line width, line opacity. A view reference: everything but icon colour. A legend: not text alignment and text position. An image object: fill opacity, line width, line opacity, line style. A connection: line colour, line width, font, font colour, text alignment, and the connection values in the table.
- **Default** for a colour or the font removes the attribute; the object is drawn with its type's default (RND-01, RND-03). The Java app's setting that writes the default colour into the file instead is left to APP-04.
- **Derived line colour.** While `deriveElementLineColor` is true the outline is the fill colour with each channel times 0.7 (`ColorFactory.getDerivedLineColor`), the line colour control is disabled, and Edit > Line Color… skips the object.
- **Line width** outside 1 to 3 shows as the nearest of the three. **Line style** shows the type's default when the feature is absent.
- **Font.** A chosen font is stored as a font string. A file's string from another platform is kept as it is until the user picks a font for that object. The Java app's font dialog also sets the font colour, and stores no colour for black (`FontCompoundCommand`); the font panel here does not set a colour.
- **Font colour, icon colour** show black when none is set.
- **Connection label.** Show Label, Label Position and Label Offset are offered for every connection, ArchiMate or plain. Show Label off hides the label on the view; the name stays in the model. Label Offset is enabled only while the position is Middle; its stored value is kept when the position changes. Where each value puts the label is RND-13's.
- **Plain connection.** Line Style, Source Arrowhead and Target Arrowhead are offered for a plain connection only. The three choices are one number: every change writes the whole `type`, made of the three current choices, in one command. A stored value with more than one bit of a group shows the first that is set, in the order dashed, dotted and fill, hollow, line.
- **Junction.** Hide Arrowheads is offered for a junction only. While it is on, a connection that ends at that junction is drawn without its arrowhead there, for access, assignment, flow, influence, realization, serving and triggering; an assignment that starts at it is drawn without its ball (RND-09). The connections that touch the junction are drawn again when the value changes.
- **Undo names** for these five: Show Label, Connection Text Position, Connection Text Anchor, Connection Line Type, Connection Arrowheads.

Different on purpose:

- The controls and their layout are Mac controls (D-2, D-12); the Java app's colour and font choosers and its small dialogs for line width and opacity are not copied.
- A label with no font uses the system font at the system's size (D-12, D-14), so "Default" means that font, not Lucida Grande 12. The Java rule that stores no font when the chosen one equals its default font has no counterpart: the system font cannot be picked in the font panel.
- A font string written here has the Mac form. The Java app on Windows or Linux reads its name, height and style and ignores the rest ([text-layout.md](../../research/text-layout.md)).

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for labels and keyboard use of the controls, and `ios-localization` for the strings.

- **Inspector, Appearance pane** (the place of the Java app's Appearance tab; INS-01 gives the editable inspector), a form with these rows, each present only when offered:
  - Fill Color: a colour well opening the system colour panel, and a Default button. Gradient: a pop-up menu. Fill Opacity: a slider with a number field, 0 to 255, the value as stored.
  - Line Color: a colour well with Default, and a "Derive from fill color" checkbox. Line Width and Line Style: pop-up menus. Line Opacity: a slider with a number field.
  - Icon Color: a colour well with Default.
  - Text Alignment and Text Position: two segmented controls with system symbols and text labels for VoiceOver.
  - Font: the font's name and size with a button that opens the system font panel, and a Default button. Font Color: a colour well with Default.
  - For a connection: a Show Label checkbox; Label Position as a pop-up menu (Source, Middle, Target); Label Offset as a pop-up menu (Center, North, South, East, West, North East, North West, South East, South West).
  - For a plain connection: Line Style (Solid, Dashed, Dotted), Source Arrowhead and Target Arrowhead (None, Fill, Hollow, Line) as pop-up menus, each item with a small drawn sample and its name.
  - For a junction: a Hide Arrowheads checkbox.
- **Edit menu**, after Rename as in the Java app, for the object values only; the connection and junction values are in the inspector alone, as in the Java app: Fill Color…, Fill Opacity…, Line Opacity…, Line Width…, Line Color…, Font… (⌘T, the Mac's key for the font panel), Font Color…, Text Alignment (Left, Center, Right) and Text Position (Top, Center, Bottom) as submenus with a checkmark on the current value. Assumed: an item with "…" shows the inspector's Appearance pane with that control focused, or the colour or font panel, instead of a dialog of its own.
- **Pointer path:** select on the canvas, change the control. **Keyboard path:** select on the canvas (CNV-19), then the Edit menu, or move the focus to the inspector (INS-01) and Tab between the controls; the colour and font panels are the system's and work with the keyboard.
- A locked selection shows the controls disabled.
- Dragging in the colour panel or a slider gives one undo step for the whole drag, not one per value.

## 6. Automation

None.

## 7. File compatibility

Writes the attributes and features in section 4 on `child` and connection elements, through FMT-02 (a connection's `textPosition` and `type` are attributes of the connection element; `nameVisible`, `textRelativePosition` and `hideJunctionArrows` are `feature` children), with attributes at their default left out as the Java app leaves them out. A new font is written in the Mac form of the SWT font string; fonts already in the file are written back unchanged. Nothing is written that the Java app does not know.

## 8. Localization

New strings in the String Catalog: the row labels, the option names (Top, Left, Right, Bottom, None, Normal, Medium, Heavy, Solid, Dashed, Dotted, Center), Default, "Derive from fill color", Show Label, Label Position, Label Offset with its nine directions, Source, Middle, Target, Source Arrowhead, Target Arrowhead, Fill, Hollow, Line, Hide Arrowheads, the menu items and the undo names. Assumed: American spelling (Color, Center), as in the system's own Colors and Fonts panels; the Java app writes Colour and Centre.

## 9. Tests

- **L1 Unit:**
  - `FontStringTests` (`ArchimateModelTests`): a made string has the Mac form, reads back to the same name, height and style, and prints heights as `12.0` and `10.5`.
  - `AppearanceTests` (`ArchimateCanvasTests`): for each value, set, undo, redo; a value set to its default removes the attribute or feature; the offered set per type; a locked object and an object that already has the value get no command; three objects give one undo step.
  - Connections and junctions: show label, label position and label offset set, undone and removed at their defaults; label offset is kept while the position is not Middle; each of the 48 combinations of line style and two arrowheads gives the right `type` and reads back; a `type` with two bits of one group shows the first; the three plain-connection values are not offered for an ArchiMate connection; hide arrowheads is offered for a junction only.
  - Colour strings: carry over `testConvertRGBToString`, `testConvertStringToRGB` and `testConvertColorToString` from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/ColorFactoryTests.java` if RND-01 has not; the derived line colour (× 0.7, truncated).
  - From `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/AbstractDiagramModelObjectFigureTests.java`: `testGetAlpha`, `testGetGradient`, `testGetIconColor`, `testGetLineStyle`, `testGetLineWidth`, `testGetLineAlpha`, as tests that a changed model value reaches what is drawn.
- **L2 Parity:** a model saved by this app with every value of section 4 set, a new font string, a plain connection with arrowheads, a hidden and an offset label and a junction with hidden arrowheads among them, is added to the corpus. `scripts/reference.sh` gives its reference output, and the save test of FMT-02 must pass for it: the Java app's load and save of our file gives the same bytes.
- **L3 UI:** with `Archisurance` open and one element selected: change the gradient and the line width from the inspector with the keyboard, see the values after undo and redo; the rows offered for an ArchiMate connection and, with `testCopySnapshot`, for a plain connection. The accessibility audit runs on the window with the Appearance pane in the light and in the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
