# CLI-01 Command line: load, save, new

Milestone: M1 · Depends on: FMT-03, FMT-04, FMT-05, MDL-07 · Introduces: Command-line tool; `--loadModel`, `--saveModel`, `--createEmptyModel`

## 1. Goal

The command-line tool `archimate` loads a model file, saves the current model, and makes an empty model, with the option names of the Java app's command line. It is the first thing the owner can run on a real file, and it closes milestone M1: every model of the corpus, pushed through `--loadModel` and `--saveModel`, comes out as the Java app's command line writes it. The tool needs no screen and no running app.

## 2. Click-through test

1. Run `swift run --package-path native/Packages/ArchimateKit archimate --loadModel native/Reference/corpus/Archisurance.archimate --saveModel /tmp/Archisurance.archimate`. It prints `[Core] Loaded model: 'Archisurance'` and `[Core] Saved model to '/tmp/Archisurance.archimate'`.
2. Run `cmp /tmp/Archisurance.archimate native/Reference/5.12.1/Archisurance/saved.archimate`. It prints nothing.
3. Open `/tmp/Archisurance.archimate` in the Java app. It opens without a question and shows 17 views.
4. Do step 1 with `model_zipped`. `unzip -l /tmp/model_zipped.archimate` lists `model.xml` and two images.
5. Do step 1 with `Archisurance-01-2011-02-06`, a model of version 1.2.0. The Java app opens the result as a current model.
6. Run the tool with `--abortOnException --loadModel native/Reference/corpus/compatibility_test3.archimate --saveModel /tmp/x.archimate`, then `echo $?`. It prints an error that names the type `Bogus1`, writes no file, and the status is not 0.
7. Run `archimate --createEmptyModel --saveModel /tmp/empty.archimate` and open the file in the Java app: a model without a name, with the nine folders.
8. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateCLITests`. It passes, and the corpus test covered every model in `native/Reference/corpus/`: 42 by then, the 39 of FND-02 and the three that FMT-02 and FMT-04 add.

## 3. Data model

None. The command of the `archimate` target (FND-01) gets three options and one flag. A new test target, `ArchimateCLITests`.

## 4. Java reference

In `com.archimatetool.commandline/src/com/archimatetool/commandline/`:

- `CentralScrutinizer.java`: the options every run has, the order of the steps, what happens when a step fails.
- `ICommandLineProvider.java`: the priorities.
- `providers/LoadModelFromFileProvider.java`, `providers/SaveModelProvider.java`, `providers/CreateEmptyModelProvider.java`.
- `CommandLineState.java`: the one current model.
- `providers/messages.properties`: the lines the three steps print.

And `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/EditorModelManager.java`, `load(File)`: the load the command line uses.

What must match:

- **Options.** `--loadModel <file>`, `--saveModel <file>`, `--createEmptyModel`, `-a` or `--abortOnException`, `-h` or `--help`.
- **Order.** The steps run in a fixed order, whatever their order on the command line: create, load, save. There is one current model. With both `--createEmptyModel` and `--loadModel`, the loaded model replaces the new one.
- **Create.** A model with a new id, no name and the nine default folders (MDL-01). Prints `[Core] Created empty model`.
- **Load.** The file is read as FMT-01, FMT-03, FMT-04 and FMT-05 say: plain or archive, with the renames and repairs, the default folders and the images. Nothing is asked: a later version and unknown content load silently. Prints `[Core] Loaded model: '<name>'`. A file that is not there fails with "Could not load model: <file>"; a file that is refused fails with "Cannot open '<file>'. This model is incompatible." or "… unsupported." and the cause.
- **Save.** Without a current model it fails with "Model not set". Otherwise the version becomes `5.0.0` and the file is written as FMT-03 says: an archive when the model has images, else plain XML. Prints `[Core] Saved model to '<file>'`.
- **The folder layout.** When the folder of the file to save holds a `.git` folder, the tool writes plain XML and keeps the images in `images` beside it; when it loads a plain file with an `images` folder beside it, it loads the images the model uses (FMT-03). The tool is not sandboxed (D-11 is about the app), so it can.
- **Failure.** A failing step prints its error and the run goes on with the next step; the status at the end is 0. With `--abortOnException` the run stops at the first failing step with a status that is not 0. The reference script (FND-02) always passes this option.
- **No integrity check.** `SaveModelProvider` saves without `ModelChecker`; only the Java app's window checks before saving. Assumed: the tool does the same, so that it writes every model the Java command line writes. PLAN.md lists MDL-07 as a dependency; with this reading the tool does not use it.

Different on purpose:

- No screen is needed. The Java command line starts a display and fails without one ([plug-ins-and-cli.md §3](../../research/plug-ins-and-cli.md)).
- The tool is its own program, started as `archimate …`, not the app started with `-application com.archimatetool.commandline.app -consoleLog -nosplash`.
- Errors are one line on standard error, not a Java stack trace. `--help` is the text swift-argument-parser makes.
- Assumed: an option the tool does not know is an error. The Java command line drops unknown arguments silently, because Eclipse passes its own.
- Assumed: `-p` and `--pause`, which keep a Windows console open, are not built.
- Assumed: `--createEmptyModel` takes no value here. In the Java app it can take an `.architemplate` file to start from; that comes with TPL-01, which introduces the template format.
- The options of the other Java providers (CSV, exchange format, merge, reports) come with CLI-02, and image export with EXP-02.

## 5. UI on macOS

None.

## 6. Automation

`archimate` gains:

- `--loadModel <file>`: load a model and make it the current one.
- `--saveModel <file>`: save the current model.
- `--createEmptyModel`: make an empty model the current one.
- `-a`, `--abortOnException`: stop at the first step that fails.

`--help` and `--version` are there since FND-01. No App Intents.

## 7. File compatibility

Reads everything FMT-01, FMT-03, FMT-04 and FMT-05 read; writes version 5.0.0, plain or archive. For every corpus model the Java app loads, the file is the one the Java command line writes, with the one exception of FMT-05: `compatibility_test1` keeps its two unknown elements. The two models the Java app refuses are refused. The tool never changes the file it loads, unless the same path is given to `--saveModel`.

## 8. Localization

None. Assumed: the tool's lines and errors are English and not in a String Catalog, like most command-line tools. The errors of the IO target that it passes on are in that target's catalog (FMT-01).

## 9. Tests

In `ArchimateCLITests`, which calls the command with arguments.

- L1 Unit, carried over from `tests/com.archimatetool.commandline.tests/src/com/archimatetool/commandline/`: `providers/LoadModelFromFileProviderTests.java` (`runProvider`) and `providers/CreateEmptyModelProviderTests.java` (`runProvider`). `CommandLineStateTests.java` has no counterpart: the current model is a variable of the run.
- New: the order of the steps does not depend on the order of the options; a failed load without `-a` ends with status 0 and with `-a` does not; `--saveModel` alone fails with "Model not set"; an empty model saved is the root and nine `folder` lines, without `xmlns:xsi`; a save into a folder with `.git` writes plain XML and an `images` folder.
- L2 Parity, the check of milestone M1. For every model in `native/Reference/corpus/`: run `--abortOnException --loadModel <model> --saveModel <temporary file>` and compare with `native/Reference/5.12.1/<model>/`:
  - Every model but the three below: byte for byte `saved.archimate`, with the id replacement of FMT-02 and, for the four archives, the comparison of FMT-03.
  - `compatibility_test1`: as FMT-05 says.
  - `compatibility_test2`, `compatibility_test3`: the run fails, no file is written, and the error has the cause that `result.json` gives.
  - Saving each saved file once more changes nothing, as `resaved.archimate` shows for the Java app.

## 10. Done when

Tested code is merged to `dev`, the click-through passes, and with it milestone M1's sentence holds: every file in the corpus loads and saves like the Java app, from the command line.
