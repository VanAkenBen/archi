# FND-02 Reference output from the Java app

Milestone: M0 · Depends on: FND-01 · Introduces: the model corpus; `scripts/reference.sh`; the reference output in `native/Reference/`

## 1. Goal

For every model in a fixed corpus we keep what the Java app 5.12.1 makes of it: the file as the Java app saves it, its CSV export, its Open Exchange export, and a picture and the element bounds of every view. Every later spec that reads, writes, lays out or draws compares its own output with this (test layer L2). A script produces it from the released Java app, with the Java app's settings at their defaults and kept apart from the owner's own Archi settings, so the output can be reproduced.

## 2. Click-through test

1. Install the released Archi 5.12.1 for this Mac's processor from archimatetool.com into `/Applications` (D-6).
2. Open your own Archi once and note which models are open and one setting you changed (for example the theme). Quit it.
3. Run `scripts/reference.sh`. It prints one line per model and ends with the number of models, views and files. Windows of the Java app may flash by: it cannot run without a screen.
4. Run it again. `git status` shows no change under `native/Reference/`.
5. Open `native/Reference/5.12.1/Archisurance/views/` and compare one picture with the same view in the Java app. They are the same.
6. Open your own Archi again. The models and the setting from step 2 are as you left them.

## 3. Data model

None in code. Folders:

- `native/Reference/corpus/`: the input models, never changed once added.
  - The fixtures from the Java tests: the two Archisurance models, `testmodel1`, `testCopySnapshot`, `testDeleteHandler`, `testFindReplace`, `model_zipped`, the three `compatibility_test` files, and the model importer's and the reports' `test.archimate`.
  - Old formats: the Archisurance model as it was at each of its 21 commits in this repo's history (2011 onwards), and the version 2.6.0 copy inside `tests/com.archimatetool.editor.tests/testdata/zip/test.zip`. Duplicates by content are dropped.
  - The models inside the shipped templates: `customizable-report.architemplate` and the four `.archicanvas` files.
  - One large model made by `scripts/generate-large-model.py` with a fixed seed: 2,000 elements, 3,000 relationships, 20 views of 100 objects each.
- `native/Reference/5.12.1/<model>/`: what the Java app produced.
  - `saved.archimate`: load and save.
  - `resaved.archimate`: load and save of `saved.archimate`.
  - `csv/elements.csv`, `relations.csv`, `properties.csv`.
  - `exchange.xml`.
  - `views/<view id>.png` and `views/<view id>.json` (each element's id and absolute bounds, read from the HTML report's image map).
  - `result.json`: whether the Java app loaded the model, its message if not, and the counts of elements, relationships and views.
- `native/Reference/5.12.1/README.md`: the Java app's version, the macOS version, the default diagram font, whether font scaling was on, and the scale of the pictures.

The large model keeps the pictures of two views only, so the folder stays under about 25 MB. The 21 old Archisurance versions keep the bounds of every view but no pictures (owner, 2026-12-22).

## 4. Java reference

Nothing is ported. The script drives the Java app's command line ([plug-ins-and-cli.md §3](../../research/plug-ins-and-cli.md)):

- Entry: `com.archimatetool.commandline/src/com/archimatetool/commandline/CentralScrutinizer.java`, started as `Archi -application com.archimatetool.commandline.app -consoleLog -nosplash`.
- Options used: `--loadModel`, `--saveModel`, `--csv.export`, `--xmlexchange.export`, `--html.createReport`, `--abortOnException`.
- Pictures and bounds come from `com.archimatetool.reports/src/com/archimatetool/reports/html/HTMLReportExporter.java`, which writes `<model id>/images/<view id>.png` through `DiagramImageFactory` and builds each view page's image map from `BoundsWithAbsolutePosition`, scaled to the screen's zoom.
- Settings: the product starts the Mac app with its settings in `~/Library/Application Support/Archi` (`com.archimatetool.editor.product/archi.product`). The script must start it with its own empty settings and configuration folders instead, so defaults apply and the owner's settings are not read or written. The defaults that shape a view are `defaultViewFont`, `fontScaling`, `defaultArchiMateFigureWidth` and `…Height`, and `archimateFigureWordWrapStyle` (`…/editor/preferences/IPreferenceConstants.java`).

If the Java app cannot be started with separate settings, stop and ask the owner before running anything against their real settings.

## 5. UI on macOS

None.

## 6. Automation

- `scripts/reference.sh`: all models. `--model <name>` for one. `--check` only verifies that every model in the corpus has its complete set of files.
- `scripts/generate-large-model.py`: writes the large model's XML directly; it needs no code of ours.

## 7. File compatibility

The corpus is input only. The reference output is never edited by hand. A model the Java app refuses to load (the `compatibility_test` files are meant to fail) still gets a `result.json` saying so, because refusing is behaviour we must match too.

## 8. Localization

None.

## 9. Tests

- `scripts/reference.sh --check` passes: every corpus model has its files, and every view has a picture and bounds (two views for the large model). The 21 old Archisurance versions have bounds for every view and no pictures (owner, 2026-12-22).
- For every model the Java app loads, `resaved.archimate` is byte for byte the same as `saved.archimate`. This proves the Java app's save is stable, which FMT-02's byte-exact writer depends on. A model for which it is not gets listed in the reference README, with the difference.
- Running the script twice changes no file (click-through step 4).

## 10. Done when

The corpus and the reference output are merged to the local `dev` and the click-through passes.
