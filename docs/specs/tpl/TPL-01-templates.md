# TPL-01 Templates

Milestone: M5 · Depends on: APP-04, EXP-01 · Introduces: `.architemplate`; template chooser; save as template; `--createEmptyModel` from a template

## 1. Goal

A model can be saved as a template file, and a new model can be started from one. The file is the Java app's `.architemplate`: a zip with a manifest, the model and thumbnails of its views. Templates made in either app open in the other. The app keeps a list of the user's templates for its chooser.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate`.
2. File > Save As Template…. The name is Archisurance and the description is the model's purpose. Keep "Include thumbnails" on, pick Layered View as key thumbnail, keep "Add to My Templates" on, and save as `Archisurance.architemplate` on the Desktop.
3. File > New > Model From Template…. The chooser shows Archisurance with a picture of Layered View and its description. Choose it.
4. A new untitled window opens with the model "(new) Archisurance": 120 elements, 176 relationships, 17 views. The original window is unchanged.
5. Save the new model and compare its ids with the original's in a text editor: every id is new.
6. In the Java app: File > New > Model From Template…, Open…, pick the file from the Desktop. It shows the same picture and makes the same model.
7. In our chooser press Open… and pick `com.archimatetool.templates/templates/customizable-report.architemplate` from the repository. It is added to My Templates; choosing it opens "(new) Customizable Report".
8. Quit and start the app again: both templates are still in the chooser. Remove one with its context menu; the file on the Desktop is still there.
9. Rename a text file to `.architemplate` and open it in the chooser: an alert, and the list is unchanged.

## 3. Data model

- `ModelTemplate` in `ArchimateIO`: the file, and from its manifest the name, the description and the path of the key thumbnail. It gives the key thumbnail's picture and the model inside.
- `TemplateManager` in `ArchimateIO`: the user's templates, kept as files in a folder of its own.
- Folder: `Templates/` in the app's Application Support folder, inside the sandbox container. Each template in the list is a copy there.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.templates/src/com/archimatetool/templates/`: `model/TemplateManager.java`, `model/AbstractTemplate.java`, `model/ITemplateXMLTags.java`, `model/ITemplate.java`, `impl/model/ArchimateTemplateManager.java`, `impl/model/ArchimateModelTemplate.java`, `impl/wizard/SaveArchimateModelAsTemplateWizard.java`, `impl/wizard/SaveArchimateModelAsTemplateWizardPage.java`, `impl/wizard/NewArchimateModelFromTemplateWizard.java`, `wizard/NewModelFromTemplateWizardPage.java`, `wizard/TemplateUtils.java`, `dialog/TemplateManagerDialog.java`. The shipped template is `com.archimatetool.templates/templates/customizable-report.architemplate`.

Behaviour that must match:

- **The file** is a zip with, in this order when the Java app writes it: `manifest.xml`, the thumbnails `Thumbnails/<n>.png` in the order of the model's views, `model.archimate`.
- **`manifest.xml`:** `<manifest type="model" timestamp="…">` with the time in milliseconds since 1970, and the children `<name>`, `<description>` and, with thumbnails, `<key-thumbnail>Thumbnails/1.png</key-thumbnail>`. Written like the exchange file (XCH-04): UTF-8, CR LF, two spaces of indent.
- **Reading.** No manifest: "Template manifest is missing." A `type` that is present and not `model`: "Wrong template format."; a manifest without `type` is accepted. The number of the key thumbnail is the digits in its path. A template without a key thumbnail shows a default picture.
- **`model.archimate`** is a copy of the model in which every object has a new id. It passes the integrity check first ("Error in model!" if not) and is saved as any model, so it is itself an archive when the model has images.
- **Thumbnails.** One PNG per view: the view at its own size or smaller, never larger, to fit 512 by 512 with a margin of 5, with a one-pixel border of grey (64, 64, 64). The chosen key view is `1.png`; the other views follow from `2.png` in the model's order, at most 50 in all. Without "Include thumbnails" there are none.
- **Save As Template** asks for the file (default name `New Template.architemplate`), the name (default the model's name), the description (default the model's purpose), "Include thumbnails" and the key view, and then whether to add the template to the user's collection.
- **New from a template.** `model.archimate` is taken out and loaded as a model file, with the repairs for old models. The model's name gets "(new) " in front, its version is set to the current one, it has no file, and every object gets a new id. It opens as a new unsaved model.
- **The chooser** shows the templates of a group as pictures with their names, and the description of the selected one. Open… picks a template file and adds it to the user's templates. A file that is already listed is not added twice.

Different on purpose:

- **The user's list.** The Java app keeps `templates.xml` in its user data folder, with the path of each file wherever it is, and groups them in categories. A sandboxed app cannot open those paths again after a restart (D-11), and we do not touch the Java app's folder (DESIGN.md §4). So "Add to My Templates" and Open… copy the file into our own `Templates/` folder, and that folder is the list. Removing a template deletes our copy only.
- Assumed: categories and the Manage Templates dialog are left out. The chooser has one list, My Templates, with Remove in the context menu.
- Assumed: no built-in template is shipped. The Java app's only one, Customizable Report, sets properties for the Jasper report, which this app does not have (DESIGN.md §3). It still opens with Open….
- The Java gallery flips through a template's thumbnails as the pointer moves over it. We show the key thumbnail.
- After making the model the Java app starts renaming it in the tree. We do not: the window's title and File > Save name it.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Save As Template…, after the save commands. A sheet on the document window: Name, Description (several lines), a checkbox "Include thumbnails", a pop-up "Key thumbnail" with the model's views and a preview of the chosen one, a checkbox "Add to My Templates". Buttons Cancel and Save…. Save… opens the save panel for an `.architemplate` file. Save… is disabled while the name is empty. A model without views has the thumbnail controls disabled.
- File > New > Model From Template…, next to APP-04's new model command. A window with a grid of templates, each its key thumbnail over its name, the selected one's description beside it, and the buttons Open…, Cancel and Choose. Return and a double-click choose. An empty list says how to add a template.
- Open… uses the open panel for `.architemplate` files. Remove is in a template's context menu and on the Delete key, after a standard confirmation.
- A template that cannot be read gives a standard alert with the message above.
- The file type `.architemplate` is declared by the app as an imported type, so the panels can filter on it. Assumed: opening such a file from Finder is not handled.

## 6. Automation

`--createEmptyModel <file.architemplate>`: the option is CLI-01's. Assumed: CLI-01 builds it without the template argument; this spec adds the argument. As in `com.archimatetool.commandline/src/com/archimatetool/commandline/providers/CreateEmptyModelProvider.java`: a file that does not exist ends the option with "… does not exist"; otherwise the model is made as in "New from a template" above, and the tool prints "Created empty model from template …".

## 7. File compatibility

- Reads and writes `.architemplate` files. The Java app opens ours with New > Model From Template… > Open…, and we open the Java app's, including templates from before the `type` attribute.
- The model inside follows every rule of a model file (P3, P10).
- Our `Templates/` folder is app state outside any model file. The Java app's `templates.xml` is neither read nor written.

## 8. Localization

The two menu items, the sheet, the chooser, the alerts and the "(new)" prefix.

## 9. Tests

- **L1 Unit.** The Java bundle has no tests. Ours: write a template and read it back (name, description, key thumbnail, model); the entry order and the manifest's text; a manifest without `type`; the two reading errors; the thumbnail numbering with the key view first and the limit of 50; a new model from a template has new ids throughout and the "(new)" name; `TemplateManager` adds, lists, refuses a duplicate and removes.
- **L2 Parity.** Reading: `customizable-report.architemplate` and, for the zip and manifest only, the four `.archicanvas` files in `com.archimatetool.canvas/templates/` (they are refused here with "Wrong template format."; CAN-01 reads them). The model taken from `customizable-report.architemplate` saves to the bytes of `native/Reference/5.12.1/template-customizable-report/saved.archimate`. Thumbnails are compared in size only: their text is drawn in another font (D-12).
- **L3 UI.** Save a template from a test model, find it in the chooser, make a model from it. The accessibility audit of the sheet and the chooser in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
