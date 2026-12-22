# CAN-02 Canvas templates (`.archicanvas`)

Milestone: M5 · Depends on: CAN-01, TPL-01 · Introduces: `.archicanvas`; canvas from a template; model with canvas; save canvas as template; the four built-in canvas templates

## 1. Goal

A canvas view can be started from a template and saved as one. The template file is the Java app's `.archicanvas`: TPL-01's zip with a manifest, a small model that holds one canvas, and a thumbnail. The four templates the Java app ships come with the app: the ArchiMate notation overview, the Business Model Canvas, the Customer Journey Canvas and SWOT. Templates made in either app open in the other.

## 2. Click-through test

1. Copy `native/Reference/corpus/reports-test.archimate` to a scratch folder and open the copy.
2. In the tree, on the Views folder choose New > Canvas From Template…. The chooser shows four built-in templates with their pictures and descriptions. Choose Business Model Canvas: a canvas view is added and opens, with the template's blocks, their texts and icons. Edit > Undo removes it; Redo brings it back.
3. Save, and look into the file: it is an archive now and holds the template's icons. Every id in the new canvas differs from the ids in `native/Reference/corpus/canvas-bmc.archimate`.
4. Click a sticky in the palette and then inside the block Key Partnerships, type a text, and add a view reference by dragging Default View onto the canvas.
5. On that canvas in the tree choose Save Canvas as Template…. The name is the view's name. Keep "Include thumbnail" and "Add to My Templates" on and save as `My BMC.archicanvas` on the Desktop.
6. New > Canvas From Template… again: My BMC is under My Templates with its picture. Choose it: the new canvas has the sticky of step 4 and not the view reference.
7. In the Java app, on a Views folder choose New > Canvas From Template…, Open…, and pick the file from the Desktop: the same canvas.
8. File > New > Model With Canvas…, choose SWOT: a new untitled window with the model "(new model)", its nine folders and the SWOT canvas open.
9. In the chooser press Open… and pick an `.architemplate` file (TPL-01): an alert "Wrong template format.", and the list is unchanged.

## 3. Data model

- `CanvasTemplate` in `ArchimateIO`: TPL-01's `ModelTemplate` with the type `canvas`. It gives the name, the description, the thumbnail and the canvas inside.
- TPL-01's `TemplateManager` keeps the user's canvas templates in a second folder, `CanvasTemplates/`, beside `Templates/` in the app's Application Support folder.
- Resources of the app: the four files of `com.archimatetool.canvas/templates/`, unchanged.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.canvas/src/com/archimatetool/canvas/`: `NewCanvasExtensionContributionFactory.java` (canvas from a template), `NewModelWithCanvasExtensionContributionFactory.java`, `SaveAsCanvasExtensionContributionFactory.java`, `templates/model/CanvasTemplateManager.java`, `templates/model/CanvasModelTemplate.java`, `templates/wizard/NewCanvasFromTemplateWizard.java`, `templates/wizard/NewCanvasFromTemplateWizardPage.java`, `templates/wizard/SaveCanvasAsTemplateWizard.java`, `templates/wizard/SaveCanvasAsTemplateWizardPage.java`, `templates/wizard/SaveCanvasAsTemplateToCollectionWizardPage.java`, `templates/dialog/CanvasTemplateManagerDialog.java`. The shared part is TPL-01's: `com.archimatetool.templates/src/com/archimatetool/templates/model/TemplateManager.java` and `AbstractTemplate.java`. The shipped templates are the four files in `com.archimatetool.canvas/templates/`.

Behaviour that must match:

- **The file** is TPL-01's zip with `type="canvas"` in `manifest.xml` and at most one thumbnail, `Thumbnails/1.png`, of the canvas, made as TPL-01 makes thumbnails. The Java app writes the entries in the order `manifest.xml`, `model.archimate`, `Thumbnails/1.png`. A file whose manifest has another type is refused ("Wrong template format.").
- **`model.archimate`** in a template is a model named "Canvas Template" with only the Views folder, holding one canvas. It is an archive when the canvas has pictures.
- **Saving a template.** The canvas is copied. View references in the copy, and the connections on them, are removed: they would point nowhere. Every object in the copy gets a new id. The pictures the canvas uses go along.
- **The save screen** asks for the file (default name `New Template.archicanvas`), the name (default the view's name), the description (default the view's documentation), "Include thumbnail" (on) with a preview of it, and then whether to add the template to the user's collection. A name is required.
- **Canvas from a template.** Offered where New > Blank Canvas is (CAN-01).
  - `model.archimate` is loaded as a model, with the repairs for old models. A model that cannot be loaded gives "Cannot open '…'. This model is incompatible."
  - The first view of its Views folder is taken and every object in it gets a new id.
  - The template's pictures are added to the open model's image store.
  - The view is added to the chosen folder as one undo step, "New Canvas from Template", and opens. Undo closes and removes it.
- **Model with canvas.** File > New > Model With Canvas… shows the same chooser. The template's `model.archimate` becomes a new model named "(new model)" with the current version, no file and new ids throughout; the missing top-level folders are added on load, as for any model. Its canvas opens.
- **Save Canvas as Template…** is in the tree's context menu on a canvas view.
- **Built-in templates,** in the group the Java app calls "Installed Templates": "ArchiMate 3.0 Notation Overview - Low saturation color scheme", "Business Model Canvas", "Customer Journey Canvas" and "SWOT". Three of them hold an archive with pictures (all but SWOT). All four hold locked objects, and the blocks of three carry hints (all but the notation overview).
- **The user's templates** are listed apart from the built-in ones; the Java app calls the list "My Canvasses".

Different on purpose:

- The user's list is a folder of copies in the app's own container, without categories and without the Manage dialog, as decided for TPL-01 (D-11). The Java app's `canvasses.xml` is neither read nor written.
- After Model With Canvas… the Java app starts renaming the model in the tree. We do not, as in TPL-01.
- Assumed: "Model With Canvas…" keeps its Java name and place, next to TPL-01's Model From Template….

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- New > Canvas From Template… in the tree's context menu on the Views folder, a sub-folder of it or a view; File > New > Model With Canvas…; Save Canvas as Template… in the context menu of a canvas view. No shortcuts.
- Both New commands use TPL-01's chooser, here with two groups: Built-in and My Templates. Open… accepts `.archicanvas` files and adds the file to My Templates. Remove works on My Templates only.
- Save Canvas as Template… uses TPL-01's sheet with Name, Description, one checkbox "Include thumbnail" with its preview, no key view, and "Add to My Templates". Save… opens the save panel for an `.archicanvas` file and is disabled while the name is empty.
- A template that cannot be read, or a model that cannot be loaded, gives a standard alert with the message above. Nothing is added.
- The file type `.archicanvas` is declared by the app as an imported type, so the panels can filter on it.

## 6. Automation

None: the Java app has no command-line option for `.archicanvas` files.

## 7. File compatibility

- Reads and writes `.archicanvas`. The Java app opens ours with New > Canvas From Template… > Open…, and we open the Java app's, including the four built-in ones.
- The model inside follows every rule of a model file (P3, P10). A canvas taken from a template is written into the open model as CAN-01 writes any canvas.
- Two of the built-in templates carry a Creative Commons Attribution-Share Alike 3.0 notice in their description. They are shipped unchanged, notice included.

## 8. Localization

The three commands, the chooser's group names, the sheet's labels, "(new model)", "Canvas Template", "New Template", the undo name "New Canvas from Template" and the two error messages. The names and descriptions of the built-in templates are their own content.

## 9. Tests

- **L1 Unit.** The Java project has no tests for the canvas templates. Ours: a `.archicanvas` written and read back (name, description, thumbnail, canvas); the manifest's type and the refusal of another type; the template copy without view references and their connections; new ids on a canvas from a template and none shared with the template; the template's pictures arriving in the target's image store; a model with canvas has its nine folders and the "(new model)" name.
- **L2 Parity.** Each of the four built-in templates is read; its model saves to the bytes of `saved.archimate` in `native/Reference/5.12.1/canvas-bmc`, `canvas-cjc`, `canvas-notation-overview` and `canvas-swot`. A template saved by us from `canvas-swot` is opened by the Java app in the click-through; thumbnails are compared in size only, since their text is drawn in another font (D-12).
- **L3 UI.** Steps 2, 5 and 6 of the click-through on a test model, and step 8. The accessibility audit of the chooser with both groups and of the save sheet, in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
