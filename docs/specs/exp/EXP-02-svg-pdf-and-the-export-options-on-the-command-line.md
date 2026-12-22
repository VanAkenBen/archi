# EXP-02 SVG, PDF and the export options on the command line

Milestone: M2 · Depends on: EXP-01, CLI-01 · Introduces: the SVG back end; PDF and SVG data of a view; the picture export options on the command line

## 1. Goal

EXP-01 draws a whole view and makes a PNG of it. This spec adds the two formats that stay sharp at any size: PDF, which Core Graphics writes with the drawing code that is already there, and SVG, for which the drawing interface gets a second back end that writes SVG text. The command-line tool gets the options that export every view of a model as PNG, PDF or SVG, which the Java command line cannot do. APP-05 uses the three formats for Export As Image, and APP-03 uses the PDF for Quick Look.

## 2. Click-through test

1. Run `swift run --package-path native/Packages/ArchimateKit archimate --loadModel native/Reference/corpus/Archisurance.archimate --image.export .derived/export/Archisurance`. It prints one line per view and writes 17 files named `<view id>.png`.
2. Open `.derived/export/Archisurance/4165.png` next to `native/Reference/5.12.1/Archisurance/views/4165.png`: the same size in pixels and the same picture, apart from the text (D-12).
3. Run the command again with `--image.exportFormat svg`, and once more with `pdf`. Open `4165.svg` in Safari and `4165.pdf` in Preview. Both show the same picture as the PNG and stay sharp when zoomed to 800 %.
4. In Preview select text in the PDF with the pointer: a label can be selected and copied. In the SVG the text is drawn as shapes and cannot.
5. Open `.derived/export/Archisurance/4165.svg` in a text editor. The first tag is `<svg` with `width="1001"`, `height="510"` and `viewBox="0 0 1001 510"`.
6. Run it with `--image.exportView 4165 --image.exportScale 1`: one file, 1001 by 510 pixels.
7. Run it for `native/Reference/corpus/model_zipped.archimate` as SVG and open the result in Safari: the notes show their pictures.
8. Run it with `--image.exportFormat gif`: an error line names the three formats and nothing is written.

## 3. Data model

In `ArchimateRendering`:

- `SVGGraphics`: the second back end of `Graphics` (RND-01), beside `CGGraphics`. It collects SVG text for one picture of a given size.
- `ViewExport` (EXP-01) gains the PDF data and the SVG data of a view.

In the `archimate` target: the four options of section 6, added to CLI-01's command as one more step of the kind "report and export".

## 4. Java reference

In `com.archimatetool.export.svg/src/com/archimatetool/export/svg/`:

- `AbstractExportProvider.java`: the picture's size, the root element, the options.
- `SVGExportProvider.java`, `PDFExportProvider.java`: the two exports and their settings.
- `PreferenceInitializer.java`: the defaults of those settings.
- `graphiti/GraphicsToGraphics2DAdaptor.java`: a bridge from Draw2D's drawing calls to Java2D, 1,581 lines. Not ported: `Graphics` and its back ends take its place.

In `com.archimatetool.commandline/src/com/archimatetool/commandline/`: `ICommandLineProvider.java`, the kinds of steps and their order. In `com.archimatetool.reports.commandline/src/com/archimatetool/reports/commandline/`: `HTMLReportProvider.java`, the only scripted way to get pictures out of the Java app.

**Size.** Both formats take the extent of EXP-01: the view's bounds with a margin of 10 (`getViewportBounds`), or 100 by 100 for an empty view.

**SVG**

- The root element has `width` and `height`, the extent's size in whole units.
- `viewBox` is on by default and is then `0 0 <width> <height>`. The dialog lets the user type four other numbers.
- "Render text as shapes" is on by default: every label is written as outlines, so the file looks the same on a machine without the font. "Embed fonts" is off by default. A "text clipping workaround" moves text one pixel; off by default.
- The picture is drawn from the extent's corner, so the content starts at (0, 0), and it is cut off at the extent.
- The Java app writes the file with Batik, without a document type line.

**PDF.** The Java app makes the SVG first and turns it into a PDF with FOP: one page of the extent's size, with the same three text settings.

**Command line.** The Java command line has no option for pictures. Its steps run by kind, whatever their order when typed: create, load, import, report and export, save (`PRIORITY_REPORT_OR_EXPORT` is 40). `--html.createReport <folder>` writes `<model id>/images/<view id>.png` for every view.

**What an SVG file holds here.** One element per call of the drawing interface:

- a filled path as `<path>` with `fill`, `fill-opacity` and `fill-rule="evenodd"` (RND-01 fills with that rule);
- a stroked path with `stroke`, `stroke-width`, `stroke-opacity`, `stroke-dasharray` and `stroke-linecap`;
- a linear gradient as a `<linearGradient>` in `<defs>`, in view coordinates;
- a clip as a `<clipPath>`, and saving and restoring the state as a `<g>` that carries the clip and the translation;
- an image as an `<image>` holding the picture as PNG data inside the file;
- a line of text as the outlines of its glyphs, in the text's colour.

Numbers are written with at most three decimals and a point as the decimal mark, whatever the Mac's language.

**Different on purpose**

- SVG is written by a back end of our own. Apple has no SVG writer, and the Java app's two libraries are Java.
- The PDF is drawn directly by Core Graphics, not made from the SVG, and keeps its text as text: it can be selected, searched and read by VoiceOver.
- *Assumed:* SVG text is always written as shapes, the Java default. The other settings of the Java dialog (embed fonts, typed viewBox numbers, the text clipping workaround) are not carried over.
- *Assumed:* the option names of section 6. The Java app has none to follow; they take the form of its other options (`--csv.export`, `--html.createReport`).
- Files are named `<view id>.<extension>` in one folder, as the HTML report names its pictures, so our folder lines up with `native/Reference/5.12.1/<model>/views/`.

## 5. UI on macOS

None: no screen. Export As Image in the app is APP-05.

## 6. Automation

Options of `archimate`, used after `--loadModel` or `--createEmptyModel`. They are one step of the kind "report and export", so they run after loading and importing and before `--saveModel` (CLI-01, CLI-02).

- `--image.export <folder>`: writes one file per view of the current model. The folder is made if it is missing; a file that exists is replaced. Prints one line per file.
- `--image.exportFormat <png|pdf|svg>`: default `png`.
- `--image.exportScale <number>`: pixels per view unit for PNG, from 0.1 to 10, default 2 (EXP-01). Ignored for PDF and SVG.
- `--image.exportView <view id>`: only that view. An id that is not a view of the model is an error.

An error is one line on standard error; the run goes on with the next step, and with `--abortOnException` it stops with a status that is not 0, as CLI-01 has it. The three sub-options without `--image.export` do nothing. No App Intents.

## 7. File compatibility

Reads a model; writes pictures only, never a model file. An SVG or PDF is not meant to be byte-equal to the Java app's: the two are made by different libraries.

## 8. Localization

The command-line messages go in the package's String Catalog: the line per exported file, an unknown view id, an unknown format, a scale out of range, a folder that cannot be made or written.

## 9. Tests

- L1 Unit, carried over from `tests/com.archimatetool.export.svg.tests/src/com/archimatetool/export/svg/AbstractExportProviderTests.java`: `testSetViewBoxAttribute` and `testSetSizeAttributes`. `SVGExportProviderTests.java` and `PDFExportProviderTests.java` only check that a file is made and test the dialog's controls.
- L1 Unit, new. `SVGGraphics`: one test per kind of call above, with the expected SVG text; a number with many decimals; the output of a whole view is well-formed XML and its root has the three attributes. The PDF of a view has one page of the extent's size.
- L1 Unit, new, the options: each parses with and without its value; the default format and scale; an unknown format, view and scale; the step runs after load and before save whatever the order typed; `--abortOnException`.
- L2, PDF against PNG: the PDF of each of the 17 views of `Archisurance` is drawn back into a bitmap at scale 2 and compared with the PNG of EXP-01, with EXP-01's rule for a differing pixel and no mask.
- L2, SVG against PNG: for the same 17 views, when the system can draw an SVG file into a bitmap in a test; otherwise step 3 of the click-through stands in. Decide when building.
- L4 Performance: the 20 views of `large` are exported in under 3 s per format on this Mac.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
