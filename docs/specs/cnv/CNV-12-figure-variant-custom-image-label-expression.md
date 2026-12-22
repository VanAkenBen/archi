# CNV-12 Figure variant, custom image, label expression

Milestone: M4 · Depends on: CNV-11, INS-03 · Introduces: figure chooser; image on an object; label expression editor

## 1. Goal

Three more things a modeller sets on a selected object, each in the inspector pane that matches a tab of the Java app. Figure: which of its two figures an element is drawn with. Image: a picture of the user's own on an element, note, group or view reference, where it sits, and whether the ArchiMate icon still shows. Label: an expression that makes the label from the model instead of the name. Each change is one step on the document's undo (EDT-01) and is stored as the Java app stores it.

## 2. Click-through test

1. Open a copy of `native/Reference/corpus/Archisurance.archimate` and its view "Application Structure View". Select one application component and show the inspector's Figure pane.
2. Two pictures show the two figures of that type, drawn as on the canvas; one is marked as chosen. Click the other, or move to it with the arrow keys and press Space. The object on the canvas changes figure. Undo brings the first back.
3. Select two elements of different types: the Figure pane shows no pictures. Select two of the same type: one click changes both.
4. Show the Image pane. Set Image to Custom, choose Set Image…, and in the Image Manager (INS-03) choose Open from File… and a PNG on the Desktop. The picture appears top right in the object and in the pane's preview.
5. Set Position to Fill, then to Bottom Left. Set Show Icon to Always, then Never: the ArchiMate icon shows and hides.
6. Drag another image file from Finder onto the preview: it replaces the picture. Choose Remove Image: the picture is gone and the icon is back.
7. Show the Label pane and type `${name}\n(${type})`. Click outside the field. The label shows the name and, below it, the type in brackets. Rename the element in the tree: the label follows.
8. Save. The file is now an archive holding the image. Open it in the Java app: figure, image, position and label are the same, and its Properties show the same expression.
9. Open `native/Reference/corpus/model_zipped.archimate`, view "View1": the Image pane of a note shows the image the file holds.

## 3. Data model

No new model field. Used from MDL-02 and MDL-05: the attributes `type`, `imagePath` and `imagePosition`, the features `iconVisible`, `imageSource` and `labelExpression`. Used from FMT-03: the image store.

New in the app:

- `FigureChooser`: the two pictures of the Figure pane.
- `ImagePane` and `LabelExpressionEditor`: the two other panes.

## 4. Java reference

Classes, under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `propertysections/DiagramFigureTypeSection.java` (Figure tab), with `ui/FigureImagePreviewFactory.java` for the two pictures.
- `propertysections/IconSection.java`, `propertysections/ImageChooserSection.java`, `propertysections/IconVisibleSection.java`, `propertysections/ImageSourceSection.java` (Image tab, in that order), `propertysections/ImageManagerDialog.java` (INS-03), `diagram/figures/IconicDelegate.java` (how the image is placed, RND-03).
- `propertysections/LabelRendererSection.java` (Label tab), `propertysections/PropertySectionTextControl.java`, `ui/textrender/TextRenderer.java` (which objects take an expression; the language is RND-12).
- `model/impl/ArchiveManager.java` (`addImageFromFile`, `createArchiveImagePathname`): FMT-03.
- `diagram/AbstractDiagramEditor.java` (`refreshFiguresWithLabelFeature`).

What is stored:

| Value | Stored as | Values | Not written when |
|---|---|---|---|
| Figure | attribute `type` of an ArchiMate object | 0 first figure, 1 second | 0 |
| Image | attribute `imagePath` | a path in the image store, such as `images/_F9Ip0Jb1EeOiBL92y1mEug.jpg` | no image |
| Image position | attribute `imagePosition` | 0 top left, 1 top centre, 2 top right, 3 middle left, 4 middle centre, 5 middle right, 6 bottom left, 7 bottom centre, 8 bottom right, 9 fill | 2 |
| Show icon | feature `iconVisible` | 0 if no image defined, 1 always, 2 never | 0 |
| Image source | feature `imageSource` | 0 from the specialization, 1 custom | 0 |
| Label expression | feature `labelExpression` | text | empty |

Behaviour that must match:

- **Figure.** Offered for an ArchiMate object whose type has a second figure: every element type but the junction. With several objects selected the two pictures show only when all are of the same element type. A click sets `type` on every selected object that is not locked; one undo step.
- **Image, who has one.** Elements, notes, groups and view references. Not junctions and not legends: they offer none of the Image pane's controls.
- **Image source** is offered for ArchiMate objects only. With "From Specialization" the object shows the image of its element's specialization (INS-03) and Set Image is disabled; with "Custom" it shows its own `imagePath`.
- **Set Image.** From a file: the file's bytes go into the model's image store under a new path: `images/`, a new unique name as FMT-03 makes it (the Java app uses an EMF UUID, not a model id) and the file's extension in lower case. `imagePath` becomes that path. Bytes the store already holds keep the path they have, so the same picture is stored once. From an image the model already holds: `imagePath` becomes its path. A file that does not exist or cannot be read does nothing; a file that is no image gives an alert and no change.
- **Remove Image** clears `imagePath`. It is disabled when the first selected object has none.
- **Position** outside 0 to 9 shows as Top Right.
- **Show Icon** is offered for types that have an icon: elements but not the junction, and view references.
- **Several objects.** Image, position, show icon and image source go to every selected object; one undo step.
- **Label expression.** Offered for ArchiMate objects and connections except junctions, notes, groups, view references and plain connections; not for legends. The field shows the first selected object's expression. A change becomes a command when the field loses focus, one per selected object; an empty text removes the feature. After every change on the document's undo, every label with an expression is evaluated again.
- **Locked objects** (CNV-14): the controls are disabled when the first selected object is locked.
- **Undo** restores the attribute or feature. Bytes added to the image store stay there; which images a save writes is FMT-03's rule.

Different on purpose:

- The Java app draws the two figures as bitmaps of 120 by 55 with a blue rounded frame around the chosen one. Here they are drawn by the figure code of RND-04 to RND-07 at the size the pane gives, and the choice is shown the way a standard Mac picker shows it (D-2, D-12).
- The Java app's Image Manager offers the images of every open model. One window holds one model (D-7); what the Image Manager offers is INS-03's.
- An image file is chosen through the system's open panel or dropped on the preview, so the sandbox grants access to it (D-11).
- The label is laid out by the system (D-12), so a label made by an expression can break at other places than in the Java app.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for the figure chooser and the image preview, and `ios-localization` for the strings.

- **Figure pane.** `FigureChooser`: two pictures side by side that act as one picker with two options. Assumed: a SwiftUI `Picker` with picture labels if that draws well, else two toggle-style buttons in a group that behaves as a radio group for VoiceOver. Each option has a spoken name: the type's name and "figure 1" or "figure 2".
- **Image pane.** A preview (the image scaled to fit, or empty), an Image Source pop-up (ArchiMate objects only), a button with a menu Set Image… and Remove Image, a Position pop-up with the ten positions, and a Show Icon pop-up with its three choices. The preview accepts a dropped image file. Set Image… opens the Image Manager of INS-03; its Open from File… uses the system's open panel.
- **Label pane.** A multi-line text field "Label Expression" with the placeholder "Add an expression here". No completion or syntax colouring: the Java app has none.
- **Pointer path:** select on the canvas, use the pane. **Keyboard path:** select on the canvas (CNV-01), move the focus to the inspector, Tab to the control; arrow keys and Space choose a figure; the menus open with Space; the expression is applied when the focus leaves its field (⌃Tab leaves a multi-line field).
- VoiceOver reads the preview as an image with the file's path, or "No image".
- Errors (a file that is no image) are a standard alert on the window.

## 6. Automation

None.

## 7. File compatibility

Writes `type`, `imagePath`, `imagePosition` and the three features through FMT-02, each left out at its default. The first image makes the saved file an archive, the last one removed makes it a plain file again; both are FMT-03's rules. The Java app reads all of it as its own.

## 8. Localization

New strings in the String Catalog: the pane and row labels, the ten positions, "If no image defined", "Always", "Never", "From Specialization", "Custom", "Set Image…", "Remove Image", "Label Expression", "Add an expression here", the spoken names of the two figures, "No image", the alert for a file that is no image, and the undo names (Figure Type, Set Image, Clear Image, Icon Position, Show Icon, Image Source, Set Expression).

## 9. Tests

- **L1 Unit** (`ArchimateCanvasTests`, on model commands):
  - Figure: offered for every element type but the junction; several objects of one type; mixed types offer nothing; a locked object is skipped; undo.
  - Image: set from bytes gives a path of the right shape and the store holds the bytes; the same bytes a second time give the same path; set from an existing path adds nothing to the store; remove; position and its out-of-range display; show icon and image source remove their feature at the default.
  - Label expression: set, clear, which objects are offered; after a rename the evaluated label changes (with RND-12).
  - No Java test covers these sections (`tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/propertysections/` tests one other class). `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/FigureImagePreviewFactoryTests.java` is bound to bitmaps and is not carried over.
- **L2 Parity:** a model saved by this app with a second figure, a custom image at position Fill, show icon Never and a label expression is added to the corpus; `scripts/reference.sh` gives its reference output and the save test of FMT-02 and FMT-03 must pass for it.
- **L3 UI:** with `Archisurance` open and one element selected: choose the second figure with the keyboard, undo; set a label expression and see the object's accessibility value change (after CNV-18; until then, the field's value after undo and redo). With `model_zipped`: the preview is not empty. The accessibility audit runs on the window with each of the three panes in the light and in the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
