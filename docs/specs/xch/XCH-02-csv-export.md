# XCH-02 CSV export

Milestone: M5 · Depends on: CLI-01 · Introduces: CSV writer and its options

## 1. Goal

A model's elements, relationships and properties are written to three CSV files in a folder the user chooses. With the default options the files are byte for byte what the Java app writes, so a spreadsheet or script made for Archi's files keeps working. Views are not part of this export.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance-exchange.archimate`.
2. File > Export > CSV…. Keep every option at its default, choose an empty scratch folder and export.
3. The folder holds `elements.csv` (124 rows: the header, the model and 122 elements), `relations.csv` and `properties.csv`. In Terminal, `diff -r <folder> native/Reference/5.12.1/Archisurance-exchange/csv` prints nothing.
4. Export again to the same folder: the app asks whether to overwrite. Cancel keeps the files.
5. Export once more with delimiter semicolon, prefix `x-` and encoding UTF-8 BOM. The files are `x-elements.csv`, `x-relations.csv` and `x-properties.csv`.
6. In the Java app, make an empty model and choose File > Import > CSV Data Into Selected Model… with `x-elements.csv`: it imports 122 elements and 177 relationships.
7. Export with "Excel compatible" on and open `elements.csv` in Numbers: one column per field, one row per element.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `CSVExporter`: the model and the options `delimiter` (comma, semicolon or tab; default comma), `filePrefix` (default empty), `stripNewLines` (default off), `excelCompatible` (default off) and `encoding` (`UTF-8`, `UTF-8 BOM` or `ANSI`; default `UTF-8`). It writes the three files into a folder.

## 4. Java reference

Checked against the baseline `04778f21a`: `com.archimatetool.csv/src/com/archimatetool/csv/export/CSVExporter.java`, `…/csv/CSVConstants.java`, and for the screen `…/csv/export/ExportAsCSVWizard.java`, `ExportAsCSVPage.java`, `…/csv/PreferenceInitializer.java`.

Behaviour that must match:

- **Files.** `<prefix>elements.csv`, `<prefix>relations.csv`, `<prefix>properties.csv`. All three are always written, also when one has only its header, so the three always belong together.
- **Layout.** Every field stands in double quotes. Fields are separated by the delimiter and rows by CR LF. There is no line end after the last row. With `UTF-8 BOM` the file starts with the byte order mark.
- **`elements.csv`.** Header `"ID","Type","Name","Documentation","Specialization"`. The first row is the model: its id, the type `ArchimateModel`, its name, its purpose and an empty specialization. Then the elements, folder by folder: Strategy, Business, Application, Technology & Physical, Motivation, Implementation & Migration, Other. The type is the Java class name, such as `BusinessActor` or `Junction`. The specialization is the name of the first one the element has, or empty.
- **`relations.csv`.** Header `"ID","Type","Name","Documentation","Source","Target","Specialization"`. Every relationship in the Relations folder. The type is the class name, such as `AccessRelationship`. Source and target are ids; a missing end is an empty field.
- **Order of the rows.** The concepts of one top-level folder are collected, the folder's own first and then each sub-folder in depth, and sorted: by type name in lower case, then by name in lower case and trimmed. Strings compare by code unit, as Java's `compareTo` does. The sort is stable.
- **`properties.csv`.** Header `"ID","Key","Value"`. First the model's properties, with the model's id. Then every element and relationship in the order of the model file: its properties in their order, then one row for a field that is not a property:
  - an influence relationship with a strength: `Influence_Strength` and the strength;
  - an access relationship: `Access_Type` and `Write`, `Read`, `Access` or `ReadWrite` for the types 0, 1, 2 and 3;
  - an association relationship: `Directed` and `true` or `false`;
  - a junction: `Junction_Type` and `And` for an and-junction, which is an empty `type`, else `Or`.
- **Text in a field.** A missing value is empty. A tab becomes a space. A double quote is doubled. With `stripNewLines`, each CR LF, CR or LF becomes one space; without it line ends stay inside the quotes. Ids are written as they are.
- **Excel compatible.** A field that starts with a space or a `0` is written as `"=""text"""`. A field that starts with `=`, `+`, `-` or `@` gets a space in front, against formulas run from a CSV file.
- **Screen.** A folder, the delimiter, a prefix (trimmed), the encoding, the two checkboxes, and the three file names that will result. If the elements file exists it asks "One or more files exist. Overwrite?". All choices are remembered.

Different on purpose:

- The folder is chosen in an open panel and cannot be typed (D-11).
- `ANSI`: the Java code writes in the platform's default encoding, but the shipped app starts with `-Dfile.encoding=UTF-8` (`com.archimatetool.editor.product/archi.product`), so it writes UTF-8 without a mark. Assumed: we write the same.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Export > CSV…. No shortcut. The Export submenu is made by whichever M5 spec is built first.
- A sheet on the document window with a form: Delimiter (a pop-up: Comma, Semicolon, Tab), File prefix (a text field), Encoding (a pop-up with the three names), the checkboxes "Strip newline characters" and "Excel compatible", and the three file names as they will be, updated while the prefix is typed. Buttons Cancel and Export….
- Export… opens an open panel that chooses a folder (and can make one). If `<prefix>elements.csv` exists there, a standard alert asks whether to replace the files.
- A write error gives a standard alert with the system's message.
- The options are remembered in the app's settings. The folder is not.

## 6. Automation

None here. CLI-02 adds `--csv.export` and its five options on `CSVExporter`.

## 7. File compatibility

- Reads nothing but the open model and does not change it.
- Writes three CSV files as described. With the default options they are the bytes the Java app writes, and the Java app's CSV import reads them back with any of the three delimiters.
- Views, folders, and the fields of diagram objects are not exported, as in the Java app.

## 8. Localization

The menu item, the sheet's labels and the alerts. The column names, the type names, the pseudo-property names and the encoding names are file content and are not translated.

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.csv.tests/src/com/archimatetool/csv/export/CSVExporterTests.java` (21 tests with exact expected strings: header and rows with each delimiter, stripped line ends, the Excel fixes, the sort, the file names). Add one test for the four pseudo-property rows and one for the specialization column: no corpus model has a specialization.
- **L2 Parity.** For every corpus model that the Java app loaded, the three files written with the default options are the bytes of `native/Reference/5.12.1/<model>/csv/`. That covers the 21 old Archisurance versions, the models with canvas and sketch views, and `large`.
- **L3 UI.** The sheet opens, the file names follow the prefix, an export writes three files into a folder in the test's container, and the overwrite alert appears on the second export. The accessibility audit of the sheet in the light and the dark appearance.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
