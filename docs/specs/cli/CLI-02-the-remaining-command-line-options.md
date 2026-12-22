# CLI-02 The remaining command-line options

Milestone: M5 · Depends on: XCH-01, XCH-03, XCH-05, XCH-06, RPT-01, VAL-01 · Introduces: import, export and report options with the Java names; `--validate`, which the Java app lacks

## 1. Goal

The command-line tool `archimate` gets the options of the Java app's command line for everything M5 built: merging a model, CSV import and export, Open Exchange import and export, and the HTML report. A script written for `Archi -application com.archimatetool.commandline.app …` works with the same options. One option is new, because the Java app has none for it: validation. The tool needs no screen.

## 2. Click-through test

In Terminal, in the repository; `archimate` stands for `swift run --package-path native/Packages/ArchimateKit archimate`, and `R` for `native/Reference`.

1. `archimate --loadModel R/corpus/Archisurance.archimate --csv.export /tmp/a/csv --xmlexchange.export /tmp/a/exchange.xml --html.createReport /tmp/a/report`. It prints lines that start with `[CSV]`, `[XML Exchange]` and `[HTMLReport]` and ends with exit code 0.
2. `diff -r /tmp/a/csv R/5.12.1/Archisurance/csv` prints nothing. `diff /tmp/a/exchange.xml R/5.12.1/Archisurance/exchange.xml` shows only the font lines of XCH-04's open point. `/tmp/a/report/index.html` opens in Safari and has 17 views.
3. `archimate --loadModel R/corpus/Archisurance.archimate --importModel R/corpus/Archisurance-exchange.archimate --importModel.update --saveModel /tmp/a/merged.archimate`. The saved model opens in our app and in the Java app with 122 elements and 20 views.
4. `archimate --createEmptyModel --csv.import R/5.12.1/Archisurance-exchange/csv/elements.csv --saveModel /tmp/a/from-csv.archimate`: a model with 122 elements, 177 relationships and no views. The two other CSV files were found beside the first.
5. `archimate --xmlexchange.import R/5.12.1/Archisurance/exchange.xml --saveModel /tmp/a/from-exchange.archimate`: prints "Validating...", "Validated!" and "XML Imported!"; the model has 17 views.
6. `archimate --loadModel R/corpus/canvas-swot.archimate --xmlexchange.export /tmp/a/swot.xml`: the file is written, the schema error is printed, the exit code is 0. With `--abortOnException` added the exit code is not 0.
7. `archimate --loadModel R/corpus/Archisurance.archimate --validate`: one line per issue and a line with the counts.
8. `archimate --csv.export /tmp/a/none`: "Model was not loaded".
9. `archimate --help` lists every option below with its description.
10. Run steps 1, 3, 4 and 5 with the Java app's command line, started as `scripts/reference.sh` starts it: the messages match in substance and the files compare as in step 2.

## 3. Data model

None in the model. In the `archimate` target: the options below, added to CLI-01's command, and their place in CLI-01's run order.

## 4. Java reference

Checked against the baseline `04778f21a`. The frame: `com.archimatetool.commandline/src/com/archimatetool/commandline/CentralScrutinizer.java`, `ICommandLineProvider.java`, `AbstractCommandLineProvider.java`. The providers, each with a `messages.properties` beside it:

- `com.archimatetool.modelimporter.commandline/src/com/archimatetool/modelimporter/commandline/ImportModelProvider.java`
- `com.archimatetool.csv.commandline/src/com/archimatetool/csv/commandline/ImportCSVProvider.java` and `ExportCSVProvider.java`
- `org.opengroup.archimate.xmlexchange.commandline/src/com/archimatetool/xmlexchange/commandline/ImportXMLProvider.java` and `ExportXMLProvider.java`
- `com.archimatetool.reports.commandline/src/com/archimatetool/reports/commandline/HTMLReportProvider.java`
- Not ported: `com.archimatetool.jasperreports.commandline/src/com/archimatetool/jasperreports/commandline/JasperReportsProvider.java` (DESIGN.md §3).

Behaviour that must match:

- **Order.** Options run by kind, not in the order typed: create 8, load 10, import 20, report and export 40, save 50. So one call can load, import, export and save.
- **The options.**

| Option | Value | Kind | Does |
|---|---|---|---|
| `--importModel` | an `.archimate` file | import | Merges the file into the current model (XCH-01) |
| `--importModel.update` | – | | With it: update on |
| `--importModel.updateAll` | – | | With it: update all on, which includes update |
| `--csv.import` | one CSV file | import | Imports it and the files beside it with the same prefix (XCH-03) |
| `--xmlexchange.import` | an `.xml` file | import | Checks the file against the schemas (XCH-06), imports it (XCH-05) and makes it the current model |
| `--csv.export` | a folder | export | Writes the three CSV files (XCH-02); the folder is made if missing |
| `--csv.exportDelimiter` | `,` `;` or the two characters `\t` | | Default comma; any other value is comma |
| `--csv.exportFilenamePrefix` | text | | Default none |
| `--csv.exportEncoding` | `UTF-8`, `UTF-8 BOM` or `ANSI` | | Default `UTF-8` |
| `--csv.exportStripNewLines` | – | | Default off |
| `--csv.exportExcelCompatible` | – | | Default off |
| `--xmlexchange.export` | a file | export | Writes the exchange file (XCH-04), then checks it against the schemas (XCH-06) |
| `--xmlexchange.exportFolders` | – | | Writes the folders as organizations; default off |
| `--xmlexchange.exportLang` | a language code | | Default none |
| `--html.createReport` | a folder | report | Writes the HTML report with `index.html` (RPT-01); the folder is made if missing |

- **Messages.** Each step prints to standard output with its prefix: `[Model Import]`, `[CSV]`, `[XML Exchange]`, `[HTMLReport]`. The texts are those of the providers' `messages.properties`: "Model Imported!", "Importing csv from … to '…'", "CSV Imported!", "Exporting csv from '…' to …", "CSV Exported!", "Validating...", "Validated!", "Importing XML from …", "XML Imported!", "Exporting from '…' to …", "XML Exported!", "Creating report from '…' to …", "Report generated!". The report also prints each of its progress steps.
- **Two kinds of failure.**
  - A missing or wrong value: a line on standard error ("… does not exist.", "No output folder.", "No csv file set.") and that step is skipped. The run goes on and the exit code is not affected.
  - An error while working: no current model ("Model was not loaded"), a file that cannot be read, an import error, a schema error. The error is printed. Without `--abortOnException` the run goes on with the next step; with it the run stops there with a failure exit code.
- **The exchange export** is checked against the schemas every time. A file that fails stays written, and the failure is an error of the second kind.
- **The exchange import** needs no current model: it makes one, replacing any that was loaded.
- **The CSV import** is given one file; the two others are found by their names, as in the Java app. The tool is not sandboxed, so this works here (XCH-03).

Different on purpose:

- **`--validate`** is new. The Java app has no command-line option for its Validator (no provider exists for `com.archimatetool.hammer`), so there is no Java name to keep. Assumed: `--validate`, of the report and export kind. It runs VAL-01's checks with their default settings on the current model and prints one line per issue with the prefix `[Validator]`: its kind (Error, Warning or Advice), its text and the object's label, then a line with the three counts. Assumed: one or more errors make the step fail like an error of the second kind; warnings and advice do not.
- Steps of the same kind run in a fixed order here: `--xmlexchange.import`, `--importModel`, `--csv.import`; then `--csv.export`, `--xmlexchange.export`, `--html.createReport`, `--validate`. In the Java app that order comes from the order in which plug-ins are registered, which its source does not fix.
- The six `--jasper.*` options do not exist. Like any option the tool does not know, they are an error (CLI-01).
- The report's pictures are written at 2 pixels per unit (RPT-01), since there is no screen to take a scale from. The Java command line needs a screen and takes its scale.
- `ANSI` writes UTF-8, as assumed in XCH-02.

## 5. UI on macOS

None: a command-line tool.

## 6. Automation

The sixteen options above. No App Intents (DESIGN.md §2, Later).

`--abortOnException` (`-a`), `--help` and the run order are CLI-01's. `--pause` (`-p`) is not built (CLI-01).

## 7. File compatibility

- Reads and writes exactly what XCH-01 to XCH-06 and RPT-01 read and write, through the same code as the app.
- With `--saveModel` (CLI-01) after an import, the file is a normal model file that the Java app opens.
- The tool is not sandboxed: paths are used as given.

## 8. Localization

The messages above and the help texts of the options go in the package's String Catalog. The report's step texts are RPT-01's. English only for now.

## 9. Tests

- **L1 Unit.** Every option parses with and without its value; the delimiter values, including an unknown one; the order of steps whatever the order typed; the two kinds of failure with and without `--abortOnException`; `--xmlexchange.import` replacing a loaded model. The Java project has tests only for the options of CLI-01.
- **L2 Parity.** The run of `scripts/reference.sh`, repeated with our tool: for every corpus model the Java app loaded, `archimate --loadModel <model> --csv.export … --xmlexchange.export … --html.createReport …`. The CSV files are the reference bytes; the exchange file compares as in XCH-04; the image map of every view is the reference `views/<view id>.json` as in RPT-01; and the schema check (XCH-06) fails for exactly the six models whose `result.json` has `exportErrors`. This is the check behind M5's "every import, export and report matches the Java app's output for the corpus".
- The import cases of XCH-01, XCH-03 and XCH-05 are run once more through the tool: the same saved files.
- **L3 UI.** None.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
