# FMT-05 Later versions and unknown content

Milestone: M1 · Depends on: FMT-03, FMT-04 · Introduces: Version check; unknown content kept through a save

## 1. Goal

A file written by a later version of the Java app than this app knows is read as far as it can be, and nothing in it gets lost. The reader reports that the file states a later model version, so the app can ask before opening and before saving. And an attribute or an element the app does not know is no longer skipped: it stays with the object it was found on and is written back on a save (P10). The Java app drops such content, so here the app does more than its reference, on purpose. With this spec the last model of the corpus, `compatibility_test1`, loads and saves as intended.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateIOTests`. It passes.
2. The test of `compatibility_test1` (version 10.0.0) reports a later version and two unknown elements, and its saved file still holds `<something>bogus element</something>` and `<somethingelse>bogus element</somethingelse>`, after the nine folders.
3. The test of `model_zipped` (version 5.8.0) reports a later version and no unknown content; its saved `model.xml` states `5.0.0`.
4. The parity tests of FMT-04 still pass: `Archisurance-01-2011-02-06` is saved without the `text` attribute its connections had.

## 3. Data model

- `LoadReport` (FMT-01) gains: whether the file's version is later than 5.0.0. Its warnings already say which attributes and elements were not known.
- Every object the reader builds can carry unknown content:
  - attributes, as name and value, in the order read;
  - child elements, each with its name, its attributes, its text and its own children, in the order read.

  This goes for bounds, a bendpoint, a property and a feature too. A copy (MDL-03) does not carry it, and it sends no change events.
- The model keeps the namespaces declared on the root that the app does not know.

## 4. Java reference

- `com.archimatetool.editor/src/com/archimatetool/editor/model/compatibility/ModelCompatibility.java`: `isLaterModelVersion`, `getAcceptableExceptions`, `isCatastrophicException`.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/EditorModelManager.java`: `loadModel` asks the user; `load`, which the command line uses, asks nothing; `saveModel` sets the version.
- `com.archimatetool.editor/src/com/archimatetool/editor/model/impl/messages.properties`: `EditorModelManager_5` and `EditorModelManager_13`, the two questions.
- `com.archimatetool.model/src/com/archimatetool/model/ModelVersion.java`: `VERSION` is `5.0.0`.
- `com.archimatetool.editor/src/com/archimatetool/editor/utils/StringUtils.java`: `compareVersionNumbers` (FMT-04).

What must match:

- **A later version.** A file's version is later when it compares higher than `5.0.0` by FMT-04's comparison. The file loads all the same. `model_zipped` states 5.8.0 and `compatibility_test1` 10.0.0.
- **What the Java app asks,** in its window only. For a later version: "'file' is a later version model (10.0.0). Are you sure you want to continue opening it?". Otherwise, when attributes or elements were not known: "'file' has some unknown elements. Are you sure you want to continue opening it?", with the list of what was not found. Never both, and "no" leaves the file unopened. A value that could not be read (FMT-01) leads to no question. The report gives APP-01 what it needs to ask the same.
- **What counts as unknown:** an attribute the object's class does not have, and a child element it does not have. An unknown type or namespace still refuses the file (FMT-01), and a value that cannot be read still gives the default.
- **Saving** writes `5.0.0`, as the Java app does: `model_zipped` states 5.8.0 and its `saved.archimate` 5.0.0. Assumed: also when the saved file keeps unknown content of that later version (P3: the version stays 5.0.0).

Different on purpose:

- **Unknown content is kept (P10).** The Java app drops it. Here it is written back:
  - unknown attributes after the object's known ones, in the order read;
  - unknown elements after the object's known ones, in the order read, with the layout and escapes of FMT-02: an element with text only on one line like `documentation`, one with children like any object;
  - an unknown namespace on the root after the three of FMT-02. An `xsi:type` inside kept content counts for writing `xmlns:xsi`.
- The place cannot match a Java version we do not know. That is safe: the Java app reads attributes and elements in any order.
- An unknown element with both text and children keeps its children only, with a warning. The Java app writes no such element.
- **Assumed: this holds for a file that states version 5.0.0 or later.** In an older file unknown content is skipped as FMT-01 skips it and as the Java app drops it. An older file can only hold what a past version wrote and the current one has retired, such as `text` on a connection, and P3 asks for the Java app's bytes there: five corpus models depend on it. A version text that counts as 0 (FMT-04) makes a file an older one.
- So `compatibility_test1` is the one corpus model whose saved file differs from the Java app's: the two unknown elements stay.
- Asking the user is not here. APP-01 asks on opening and EDT-01 before saving a file of a later version (P10). The command-line tool asks nothing, like the Java one.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

Reads files of a later model version as far as the app knows them, and writes version 5.0.0 only. A file of version 5.0.0 or later keeps what this app does not know, so a setting a later Java app added is still there when the file goes back. The Java app 5.12.1 opens such a file with its question about unknown elements and drops them again when it saves. Nothing of this app's own goes into a file: what is written back is only what was read.

## 8. Localization

One string in the `ArchimateIO` catalog: the warning for text dropped from an unknown element. The questions to the user are APP-01's and EDT-01's.

## 9. Tests

- L1 Unit, in `ArchimateIOTests`, carried over from `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/model/compatibility/ModelCompatibilityTests.java`: `isLaterModelVersion_IsLater`, `isLaterModelVersion_IsNotLater`.
- New, on small documents written in the test:
  - an unknown attribute and an unknown element on the model, a concept, a diagram object, bounds and a property, in a file of version 5.0.0: kept, written back in the place section 4 gives, and still there after a second read and save;
  - the same file at version 4.0.0: dropped;
  - an unknown element with children, and one with an `xsi:type`;
  - an unknown namespace on the root;
  - a copy of an object with unknown content has none.
- L2 Parity, against `native/Reference/5.12.1/<model>/saved.archimate`:
  - `compatibility_test1`: our bytes without the two kept lines are the reference bytes, with the id replacement of FMT-02.
  - `model_zipped`: as in FMT-03, and the report says later version.
  - With FMT-02, FMT-03 and FMT-04 that is every model of the corpus the Java app loads.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
