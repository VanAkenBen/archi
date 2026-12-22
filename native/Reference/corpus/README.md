# Model corpus

The input of `scripts/reference.sh`: every model here gets its reference output in `../5.12.1/<model>/`. A model is never changed once it is here. A spec that needs a case the corpus lacks adds a model and reruns the script.

- **Fixtures of the Java tests** and **the models inside the shipped templates**, copied from the Java project at the baseline commit `04778f21a`.
- **Old formats:** the 21 earlier contents of `Archisurance.archimate` in this repo's history, model versions 1.2.0 to 4.0.0, numbered oldest first. Each is the file as it was at the commit named below. The version 2.6.0 copy inside `tests/com.archimatetool.editor.tests/testdata/zip/test.zip` has the same content as `Archisurance-11-2014-01-03` and is left out.
- **`large`:** 2,000 elements, 3,000 relationships and 20 views of 100 objects each, written by `scripts/generate-large-model.py` with a fixed seed.

| Model | From |
|---|---|
| `Archisurance` | `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` |
| `Archisurance-01-2011-02-06` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `26e93c07a` |
| `Archisurance-02-2011-05-02` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `d4e05d441` |
| `Archisurance-03-2011-05-12` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `ec4e54dd9` |
| `Archisurance-04-2011-05-15` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `f745e46da` |
| `Archisurance-05-2011-05-15` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `799a08573` |
| `Archisurance-06-2011-12-08` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `83fba2a58` |
| `Archisurance-07-2012-03-06` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `04235baba` |
| `Archisurance-08-2012-03-07` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `074e2cae0` |
| `Archisurance-09-2012-03-28` | `uk.ac.bolton.archimate.editor.build/examples/Archisurance.archimate` at commit `74ed079ba` |
| `Archisurance-10-2014-01-03` | `com.archimatetool.build/examples/Archisurance.archimate` at commit `bacaf00a9` |
| `Archisurance-11-2014-01-03` | `com.archimatetool.tests/testdata/Archisurance.archimate` at commit `bacaf00a9` |
| `Archisurance-12-2014-04-09` | `com.archimatetool.build/examples/Archisurance.archimate` at commit `2c71cad24` |
| `Archisurance-13-2014-07-06` | `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` at commit `7abcf34dd` |
| `Archisurance-14-2016-08-27` | `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` at commit `57eacab11` |
| `Archisurance-15-2016-08-27` | `tests/com.archimatetool.model.tests/testdata/models/Archisurance.archimate` at commit `4ca5158ee` |
| `Archisurance-16-2016-08-27` | `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` at commit `4ca5158ee` |
| `Archisurance-17-2016-08-28` | `tests/com.archimatetool.model.tests/testdata/models/Archisurance.archimate` at commit `81af1afa2` |
| `Archisurance-18-2016-08-28` | `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` at commit `81af1afa2` |
| `Archisurance-19-2016-09-14` | `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` at commit `01dee5858` |
| `Archisurance-20-2016-11-01` | `tests/com.archimatetool.model.tests/testdata/models/Archisurance.archimate` at commit `c6681775b` |
| `Archisurance-21-2016-11-01` | `tests/com.archimatetool.testsupport/testdata/models/Archisurance.archimate` at commit `c6681775b` |
| `Archisurance-exchange` | `tests/org.opengroup.archimate.xmlexchange.tests/testdata/Archisurance.archimate` |
| `canvas-bmc` | `model.archimate` inside `com.archimatetool.canvas/templates/bmc.archicanvas` |
| `canvas-cjc` | `model.archimate` inside `com.archimatetool.canvas/templates/cjc.archicanvas` |
| `canvas-notation-overview` | `model.archimate` inside `com.archimatetool.canvas/templates/ArchiMate 3.0 Notation Overview.archicanvas` |
| `canvas-swot` | `model.archimate` inside `com.archimatetool.canvas/templates/swot.archicanvas` |
| `compatibility_test1` | `tests/com.archimatetool.editor.tests/testdata/models/compatibility_test1.archimate` |
| `compatibility_test2` | `tests/com.archimatetool.editor.tests/testdata/models/compatibility_test2.archimate` |
| `compatibility_test3` | `tests/com.archimatetool.editor.tests/testdata/models/compatibility_test3.archimate` |
| `model_zipped` | `tests/com.archimatetool.editor.tests/testdata/models/model_zipped.archimate` |
| `modelimporter-test` | `tests/com.archimatetool.modelimporter.tests/testdata/test.archimate` |
| `reports-test` | `tests/com.archimatetool.reports.tests/testdata/test.archimate` |
| `template-customizable-report` | `model.archimate` inside `com.archimatetool.templates/templates/customizable-report.architemplate` |
| `testCopySnapshot` | `tests/com.archimatetool.editor.tests/testdata/models/testCopySnapshot.archimate` |
| `testDeleteHandler` | `tests/com.archimatetool.editor.tests/testdata/models/testDeleteHandler.archimate` |
| `testFindReplace` | `tests/com.archimatetool.editor.tests/testdata/models/testFindReplace.archimate` |
| `testmodel1` | `tests/com.archimatetool.editor.tests/testdata/models/testmodel1.archimate` |
| `large` | `scripts/generate-large-model.py` |
