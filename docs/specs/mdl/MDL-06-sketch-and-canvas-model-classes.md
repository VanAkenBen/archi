# MDL-06 Sketch and canvas model classes

Milestone: M1 · Depends on: MDL-03 · Introduces: Sketch view, sticky, actor; canvas view, block, sticky, image, connection

## 1. Goal

The model can hold the two other kinds of view the Java app has: the sketch view, with stickies and actors, and the canvas view of the canvas plug-in, with blocks, stickies, images and its own connections. They are built now, long before they can be edited (SKT-01, CAN-01), because a model file that holds one could otherwise not be read and saved without losing it. This spec adds the classes with their fields, defaults and copy rules, and nothing else.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter ArchimateModelTests`. It passes.
2. The tests of the sketch classes and the canvas classes passed: the defaults of each class, and copies without children and connections.

## 3. Data model

In the `ArchimateModel` target, on the base classes of MDL-02 and MDL-08. Properties are those of MDL-05.

- `SketchModel`, a `DiagramModel`: `background` (1).
- `SketchModelSticky`, a `DiagramModelObject`: `content` (""), `textPosition` (0), `imagePath`, `imagePosition` (2), `properties`, `children`.
- `SketchModelActor`, a `DiagramModelObject`: `documentation` (""), `properties`.
- `CanvasModel`, a `DiagramModel`: `hintTitle` (""), `hintContent` ("").
- `CanvasModelBlock`, a `DiagramModelObject`: `content` (""), `textPosition` (0), `imagePath`, `imagePosition` (2), `isLocked` (false), `borderColor`, `hintTitle` (""), `hintContent` (""), `properties`, `children`.
- `CanvasModelSticky`, a `DiagramModelObject`: `content` (""), `notes` (""), `textPosition` (0), `imagePath`, `imagePosition` (2), `isLocked` (false), `borderColor`, `properties`.
- `CanvasModelImage`, a `DiagramModelImage`: `isLocked` (false).
- `CanvasModelConnection`, a `DiagramModelConnection`: `isLocked` (false).

Each class also gives its name in a file and the namespace it belongs to: the sketch classes are in the model's own namespace (`archimate:SketchModel`), the canvas classes in the canvas namespace (`canvas:CanvasModelBlock`).

## 4. Java reference

- `com.archimatetool.model/model/archimate.ecore`: `SketchModel`, `SketchModelSticky`, `SketchModelActor`.
- In `com.archimatetool.model/src/com/archimatetool/model/impl/`: `SketchModel.java`, `SketchModelSticky.java`, `SketchModelActor.java`.
- `com.archimatetool.canvas/model/canvas.ecore`: the five canvas classes and the mixins `HintProvider` and `NotesContent`.
- In `com.archimatetool.canvas/src/com/archimatetool/canvas/model/impl/`: `CanvasModel.java`, `CanvasModelBlock.java`, `CanvasModelSticky.java`, `CanvasModelImage.java`, `CanvasModelConnection.java`.
- `com.archimatetool.editor/src/com/archimatetool/editor/diagram/sketch/SketchEditor.java`: what the three background codes mean.

What must match:

- **Sketch background:** none 0, brown paper 1, cork 2. The default is 1.
- **Defaults** as in section 3. Text alignment is centre (2) in the model for all of them, as for every diagram object (MDL-08). The sticky a file holds usually says `textAlignment="1"`, because the code that creates one sets it.
- **Names.** These objects have a name of their own. Nothing redirects it, unlike the ArchiMate object of MDL-08.
- **Containers.** A sketch sticky and a canvas block hold children. A canvas sticky, a canvas image and an actor do not.
- **Any view holds any diagram object.** The Java model does not stop a view reference on a canvas or a group on a sketch, and files contain such mixes: `Archisurance-exchange` has a view reference on a canvas, `testmodel1` a group and a note on a sketch. The children of every view and every container are a list of `DiagramModelObject`.
- **Connections.** A sketch uses the plain `DiagramModelConnection`. A canvas uses `CanvasModelConnection`, which only adds `isLocked`.
- **Copy** (MDL-03 rules). A sketch sticky and a canvas block lose their children and their connections. The others are plain copies with a new id and no connections.
- **Default folder:** a sketch view and a canvas view go in the Views folder, like any view.
- **Hints.** `hintTitle` and `hintContent` are plain text fields. The Java interface that shows them in its Hints panel is not model data.

Different on purpose:

- In Java the canvas classes live in a plug-in with its own package, factory and resource classes. Here they are ordinary classes of the model target: the app has no plug-ins (P7), and a file with a canvas must always load.
- Features with a meaning for these classes (MDL-05's keys such as `lineAlpha` and `gradient`) need nothing new: they come with `DiagramModelObject`.

## 5. UI on macOS

None. SKT-01 and CAN-01 add the editing, RND-08 the drawing, and APP-01 a sketch's background on screen.

## 6. Automation

None.

## 7. File compatibility

None read or written yet. FMT-01 and FMT-02 use the two namespaces: `http://www.archimatetool.com/archimate` for the sketch classes and `http://www.archimatetool.com/archimate/canvas` for the canvas classes. The corpus models that hold these classes are `testmodel1` (a sketch), `Archisurance-exchange` and `reports-test` (a sketch and a canvas), and the four `canvas-…` models.

## 8. Localization

None.

## 9. Tests

- L1 Unit, in `ArchimateModelTests`, carried over from `tests/com.archimatetool.model.tests/src/com/archimatetool/model/impl/`: `SketchModelTests.java`, `SketchModelStickyTests.java`, `SketchModelActorTests.java`.
- New, because the Java app has no test of the canvas model: for each of the five canvas classes its defaults, its name in a file and its namespace; a copy of a block has no children; a canvas connection connects two stickies and is found in their lists.
- No L2 yet: FMT-02's parity tests cover these classes through the corpus models of section 7.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
