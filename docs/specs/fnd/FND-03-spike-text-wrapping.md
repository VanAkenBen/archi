# FND-03 Font strings and text layout

Milestone: M0 · Depends on: FND-02 · Introduces: the font-string value; the report on text layout after D-12

Reduced on 2026-12-22. This spec was a spike to find out how to wrap label text exactly like the Java app. D-12 then decided that inside a diagram labels use Apple's system font and its own line breaks. The spike's five questions and the `TextWrapParity` test are dropped; what is left is below.

## 1. Goal

Read the font a model file stores, and write down what D-12 means for text. A file stores the font of a diagram object as an SWT font string (`1|Arial|8.0|0|WINDOWS|1|0|…|Arial`). The native app reads the name, the height and the style from it and writes the string back exactly as it was. A short report says how text is laid out now that it no longer follows the Java app, and what that changes in the plan.

## 2. Click-through test

1. Run `swift test --package-path native/Packages/ArchimateKit --filter FontStringTests`. It passes, and reads every font string found in the corpus: six different ones.
2. Open `docs/research/text-layout.md`. It gives the decision, what follows from it for fonts and text, and what changed in the plan.
3. Open `docs/PLAN.md` and check the rows of FND-03, RND-01 and RND-02 against the report.

## 3. Data model

In the `ArchimateModel` target:

- `FontString`: an SWT font string as a file stores it. It gives the name, the height in points and the style (bold, italic). It keeps the whole string it read, so it is written back unchanged, whatever platform wrote it.
- A string that SWT would refuse gives no `FontString`. The Java app keeps such a string in the model and draws the default font; how the model keeps it is for MDL-02.

Not built: the Mac font scaling (height × 96/72 behind the Java app's `fontScaling` setting). Nothing needs it; see the report.

## 4. Java reference

- `com.archimatetool.editor/src/com/archimatetool/editor/ui/FontFactory.java`: an empty string, or one that SWT refuses, gives the default font (`get`); the default view font on a Mac is Lucida Grande 12 (`getDefaultViewOSFontData`); the scaling (`getScaledFontDataString`).
- SWT's `FontData` reads and writes the string. It is not in this repo; its rule was read in the SWT library inside the released Java app 5.12.1 (`org.eclipse.swt.cocoa.macosx.aarch64_3.135.0`). A string is `1|name|height|style|` followed by a part that depends on the platform. The first field must be the number 1, the height a number that is not negative, the style a whole number (1 bold, 2 italic, 3 both), and the `|` after the style must be there. On a Mac the Java app writes `1|name|height|style|COCOA|1|` and the font's own name.
- Different on purpose (D-12): the default font and where text wraps. No font scaling.

## 5. UI on macOS

None.

## 6. Automation

None.

## 7. File compatibility

A font string we read is written back exactly as it was, whatever platform wrote it. This spec writes no file; FMT-02 does.

## 8. Localization

None.

## 9. Tests

- L1 Unit, `FontStringTests`: every font string found in `native/Reference/corpus/`, also inside the archive files, reads and is written back unchanged; handwritten cases for name, height and style; strings that give no value.
- No L2: label text is no longer compared with the Java app (D-12).

## 10. Done when

The tests pass, and the code, `docs/research/text-layout.md` and the adjusted rows of PLAN.md are merged into `dev`.
