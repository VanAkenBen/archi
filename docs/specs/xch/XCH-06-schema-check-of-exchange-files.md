# XCH-06 Schema check of exchange files

Milestone: M5 · Depends on: XCH-05 · Introduces: validation against the bundled schemas, before an import and after an export

## 1. Goal

An exchange file is checked against The Open Group's schemas for the ArchiMate 3 exchange format. The schemas are bundled and the network is never used. The check runs before every import (XCH-05), so a broken file is refused with the place of the error instead of giving half a model. It runs after an export (XCH-04) when asked, so the user knows that another tool will accept the file.

## 2. Click-through test

1. Turn Wi-Fi off for this test: nothing below needs the network.
2. File > Import > Open Exchange File… with `native/Reference/5.12.1/Archisurance/exchange.xml`: the model opens as in XCH-05, with no message.
3. Copy that file, delete the `x="…"` of one `<node>` in a text editor and import the copy: an alert "Error Importing" names the schema error and its line, and no window opens. Before this spec the same file gave "Co-ordinate value not found".
4. Copy the file again and change one `<name>` into `<nam>` with its end tag: the alert names an element that is not expected. Before this spec the file was imported with an empty name.
5. Import the copy of step 3 in the Java app (File > Import > Model From Open Exchange File…): it refuses the file too.
6. Open `native/Reference/corpus/Archisurance.archimate`, choose File > Export > Open Exchange File…: the sheet has a new checkbox "Validate after export", on. Export: no message.
7. Open `native/Reference/corpus/canvas-swot.archimate` and export it: the file is written, and an alert "Error Exporting" says that `diagrams` is not complete. The Java app reports the same for this model (`native/Reference/5.12.1/canvas-swot/result.json`).
8. Export `canvas-swot` again with the checkbox off: no message. Open the sheet once more: the checkbox is still off.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `XMLValidator`: checks one file against the bundled schemas. It returns nothing or throws `XMLValidationError` with the validator's message and the line.
- Resources of the target: `archimate3_Model.xsd`, `archimate3_View.xsd`, `archimate3_Diagram.xsd`, `dc.xsd` and `xml.xsd`, copied unchanged from `org.opengroup.archimate.xmlexchange/xsd/`.
- One setting, kept with XCH-04's export options: validate after export, default on.

## 4. Java reference

Checked against the baseline `04778f21a`. In `org.opengroup.archimate.xmlexchange/src/org/opengroup/archimate/xmlexchange/`: `XMLValidator.java`, `XMLExchangePlugin.java` (the names of the schema files), `XMLExchangeImportHandler.java` and `XMLExchangeExportHandler.java` (where the check runs), `wizard/ExportToXMLPage.java` and `PreferenceInitializer.java` (the checkbox and its default). The schemas are the five files in `org.opengroup.archimate.xmlexchange/xsd/`. The Java app validates with the XML library of its Java runtime, which is not in this repository.

Behaviour that must match:

- **The schemas.** The file is validated against two: `archimate3_Diagram.xsd` and `dc.xsd` (Dublin Core, for the metadata block).
  - `archimate3_Diagram.xsd` includes `archimate3_View.xsd`, which includes `archimate3_Model.xsd`. Both includes are answered from the bundle.
  - `archimate3_Model.xsd` imports the `xml` namespace from `http://www.w3.org/2001/xml.xsd`. That address is answered from the bundled `xml.xsd`, so that nothing is fetched.
  - `dc.xsd` imports the same namespace from another address, `http://www.w3.org/2001/03/xml.xsd`. The Java resolver does not name that one; the namespace is already loaded by then.
- **Nothing from outside.** DTDs and schemas named by the file itself are not loaded. The `xsi:schemaLocation` in the file, which points to The Open Group's site, is not followed.
- **One error is let through.** The schema allows elements of other namespaces in several places, on the condition that a schema for them is known. An element of a namespace without a bundled schema breaks that condition; this one error is ignored, so files with extra metadata from other tools are accepted. In the Java app it is the error whose text contains "The matching wildcard is strict, but no declaration can be found".
- **The first error ends the check.** Its message carries the line and the column.
- **Before an import.** The check runs first. A failure shows "Error Importing" and the message, and nothing is read or opened.
- **After an export,** when "Validate after export" is on (the default). The file is written first; a failure shows "Error Exporting" and the message, and the file stays where it is.
- **What fails in practice** with files of our own: a diagram object with a width or height of -1 (old models: the schema wants a positive number), and a model that has views but no ArchiMate view (`<diagrams />` must hold at least one view). The reference output has six such models.

Different on purpose:

- **libxml2 in place of the Java validator.** Its messages read differently ("Element '…': This element is not expected." where Java says "cvc-complex-type…"). The verdict is what must agree: a file passes here exactly when it passes in the Java app. If the two disagree on a corpus file, stop and report it; do not loosen the check.
- libxml2 takes one schema, not two. The two are joined by a small schema of our own, built in memory, that imports both namespaces. The bundled files stay unchanged.
- Both addresses of the `xml` schema are answered from the bundled file, and libxml2 is told never to use the network.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- XCH-04's export sheet gets a checkbox "Validate after export", default on, remembered with the other options.
- A failed check after an export: a standard alert, "Error Exporting" and the message, after the file is written.
- A failed check before an import: XCH-05's alert, "Error Importing" and the message. No window opens.
- No screen of its own.

## 6. Automation

None here. CLI-02 runs `XMLValidator` before `--xmlexchange.import` and after every `--xmlexchange.export`, as the Java command line does.

## 7. File compatibility

- Reads the exchange file once more, only to check it. Changes nothing.
- Uses libxml2, which is part of macOS (MIT licence); no package is added. Foundation's own `XMLDocument.validate()` is not used: it follows the schema address in the file to the network.
- The five schema files are The Open Group's and the W3C's, bundled as the Java app bundles them.

## 8. Localization

The checkbox and the alert title "Error Exporting". The validator's messages come from libxml2, in English, and are shown as they are.

## 9. Tests

- **L1 Unit.** `tests/org.opengroup.archimate.xmlexchange.tests/src/org/opengroup/archimate/xmlexchange/XMLModelExporterTests.java` has one test: export the test model and validate it. Carried over as: the corpus model `Archisurance-exchange`, exported by XCH-04 with folders, a language and metadata, passes. Add: a missing required attribute fails with its line; an unexpected element fails; an element of a foreign namespace passes; a file that names a DTD or an outside schema is checked without anything being fetched; a file that is not XML fails.
- **L2 Parity.** For every corpus model the Java app loaded, `XMLValidator` on `native/Reference/5.12.1/<model>/exchange.xml` fails exactly where `result.json` has `exportErrors` (six models: the two newest old Archisurance versions and the four canvas templates) and passes elsewhere.
- **L3 UI.** The export sheet shows the checkbox; exporting a model with only a canvas view shows the alert and still writes the file; importing a broken file shows the alert and opens no window. The accessibility audit of XCH-04's sheet is run again with the new checkbox, in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
