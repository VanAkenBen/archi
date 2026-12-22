# XCH-03 CSV import

Milestone: M5 · Depends on: XCH-01, XCH-02 · Introduces: CSV reader and its matching rules

## 1. Goal

Elements, relationships and properties are read from CSV files in the layout of XCH-02 and applied to the open model: new rows become new concepts, rows with a known id update the concept they name. Nothing is ever deleted and views are not touched, except for connections whose relationship got other ends. The import is one step on the document's undo.

## 2. Click-through test

1. Copy `native/Reference/corpus/Archisurance.archimate` to a scratch folder and open the copy: 120 elements, 176 relationships, 17 views, no properties.
2. File > Import > CSV Data…. In the open panel select the three files in `native/Reference/5.12.1/Archisurance-exchange/csv/` together and import.
3. The tree has two more elements (Resource under Strategy, Grouping under Other) and one more relationship. The model has Property1 and Property2; the business actor Archisurance has three properties. There are still 17 views and they look as before.
4. Edit > Undo, once: the model is as in step 1.
5. Copy the three CSV files to the scratch folder. In `elements.csv` change the name `Client` to `Customer` in a text editor. Import only `elements.csv`: the business actor is called Customer in the tree and on its views. No relationship or property changed.
6. In `relations.csv` put a `!` in one id and import it: an alert says "Invalid character found in ID: …" and the model is unchanged.
7. Do steps 2 and 3 in the Java app on a fresh copy (File > Import > CSV Data Into Selected Model…, choosing `elements.csv`), save in both apps and compare the two files: they are the same.

## 3. Data model

In `ArchimateFeatures`. No model type changes.

- `CSVImporter`: the target model and up to three files (elements, relations, properties). It returns the command of XCH-01's `ModelImporter`.
- `CSVParseError`: a message; thrown before the model is touched.
- A small CSV reader of our own, internal to the target. No package is added.

## 4. Java reference

Checked against the baseline `04778f21a`: `com.archimatetool.csv/src/com/archimatetool/csv/importer/CSVImporter.java`, `CSVImportHandler.java`, `…/importer/messages.properties`, `…/csv/CSVConstants.java`. The Java app reads with commons-csv 1.14.0 (`com.archimatetool.csv/lib/`); what it accepts is listed here because we read with our own code.

Behaviour that must match:

- **How it works.** The model is copied and the copy loses its views. The CSV rows are applied to the copy. Then the copy is merged into the model with XCH-01's importer and "update all" on. So the undo step is the merge's, named "Import Model", and its last pass reconnects or deletes view connections whose relationship changed ends.
- **Which file is which.** A file name without its extension must end in `elements`, `relations` or `properties`; anything may stand before that. Given one file, the Java app looks beside it for the two others with the same prefix and reads those that exist, always in the order elements, relations, properties.
- **Reading a file.** UTF-8; a byte order mark is skipped. The delimiter is tried as comma, then semicolon, then tab. Parsing as commons-csv's default format with `#` as comment marker:
  - A field may stand in double quotes; inside them a doubled quote is one quote and line ends are kept.
  - White space between a closing quote and the delimiter is skipped. Any other character there is the error that makes the reader try the next delimiter. Every other error ends the import.
  - Rows end at CR LF, CR or LF. Empty lines are skipped. A line that starts with `#` is skipped.
- **Elements file.** It needs at least one row ("No element records in file."). The first row must be the header, compared without case ("Incorrect Header in Elements file"); the Specialization column may be missing. Every further row must have as many fields as the header ("Incorrect record size - …").
  - A row of type `ArchimateModel` sets the model's name and purpose. Its id is not applied; it only lets the properties file name the model.
  - Otherwise the type must be an element class name ("Type should be of ArchiMate element type").
  - An empty id gets a new id. Any other id must match `[a-zA-Z0-9._-]+` ("Invalid character found in ID: ").
  - An object with that id must be of the same class ("Found concept with same id but different class: "); it is updated. With no such object the element is created in the default folder for its type.
  - In the name every CR LF, CR, LF or tab becomes one space. The documentation is taken as it is.
  - A specialization name finds the specialization with that name (case ignored) and concept type, or creates it, and adds it to the element. An empty field removes nothing.
- **Relations file.** Header as above ("Incorrect Header in Relations file"), row size as above. The type must be a relationship class name ("Type should be of ArchiMate relationship type: ").
  - A relationship with that id and the same source and target ids is updated in place.
  - No such relationship, or other ends: a new relationship with that id is made. A known relationship that has no source or target at this point means the id stands twice in the file ("Duplicate relation declared with Id: ").
  - After all rows, each new relationship gets its ends: both must be known concepts ("Could not find concept: ", "Type should be of ArchiMate concept type: ") and the validity matrix must allow it ("Invalid relationship: ").
- **Properties file.** Every row has three fields. A first row that is the header is skipped; the header is optional. The id must be set ("ID not found") and name something that has properties ("Could not locate concept from Property id: "): a concept, a folder, or the model. The model is known only by the id of its row in the elements file, so without that row its properties cannot be set. In key and value every CR LF, CR, LF or tab becomes one space.
  - `Influence_Strength` on an influence relationship sets the strength.
  - `Access_Type` on an access relationship sets the type to the position of the value in `Write`, `Read`, `Access`, `ReadWrite`. An unknown value gives -1, as in the Java app.
  - `Directed` on an association relationship sets directed when the value is `true`, case ignored. The Java test is `"Directed".endsWith(key)`, so `ed`, `d` and an empty key do the same. Ported as it is.
  - `Junction_Type` on a junction: `And` gives an and-junction (an empty `type`), anything else `or`.
  - Any other key sets the value of the first property with that key, or adds a property after the existing ones, in file order. Properties are never removed.
- **Errors.** Any error ends the import before the model changes, with the message in an alert.

Different on purpose:

- The sandbox gives the app only the files chosen in the open panel (D-11), so it cannot look beside one file for the others. Assumed: the open panel allows several files; each is recognised by the ending of its name, and a file that was not chosen is not read. On the command line (CLI-02), which is not sandboxed, one file is enough, as in the Java app.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Import > CSV Data…. No shortcut.
- The open panel accepts `.csv` and `.txt` files, several at once, with the message "Choose the elements, relations and properties files". There is no options screen; the Java app has none.
- A file whose name fits none of the three endings, or two files with the same ending, gives a standard alert ("File should contain element, relations, or properties information") and nothing is read.
- An error from the reader gives a standard alert with its message. Success shows nothing; the tree shows the result and Edit > Undo names the step.

## 6. Automation

None here. CLI-02 adds `--csv.import` on `CSVImporter`.

## 7. File compatibility

- Reads CSV files as XCH-02 and the Java app write them, with any of the three delimiters and with or without a byte order mark.
- Writes nothing itself. After a save the file is a normal model file; new concepts carry the ids from the CSV, or a new id in the usual form where the id was empty.
- The model's views, folders and images are not changed by the CSV.

## 8. Localization

The menu item, the open panel's message and the fourteen error messages of `messages.properties`.

## 9. Tests

- **L1 Unit.** Carry over `tests/com.archimatetool.csv.tests/src/com/archimatetool/csv/importer/CSVImporterTests.java` (31 tests) with its 13 files in `tests/com.archimatetool.csv.tests/testdata/`: line ends and quotes inside fields, empty ids, changed ends, comments, a duplicate relation, the three delimiters, undo. Add tests for the reader itself (white space after a closing quote, a byte order mark, empty lines) and for the four pseudo-properties.
- **L2 Parity.** Two checks. A round trip on `Archisurance-exchange` and `large`: importing `native/Reference/5.12.1/<model>/csv/` into that same model changes nothing and adds no undo step. (Not a rule for every model: a name with a line break, or two properties with one key on a concept, do not survive the Java rules.) And the case of the click-through: on this spec's branch `scripts/reference.sh` gets one more step in which the Java app loads `Archisurance`, imports the CSV of `Archisurance-exchange` and saves; our save is the same bytes. No view is copied in this case, so the allowance of XCH-01 is not needed.
- **L3 UI.** Import of the three test files into an empty model, the alert for a wrong file name, and undo. No screen of its own to audit beyond the alert.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
