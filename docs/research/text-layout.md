# Text layout

Report of 2026-12-22 for FND-03, on upstream commit `04778f21a` and the released Java app 5.12.1. FND-03 was planned as a spike on wrapping label text exactly like the Java app. D-12 took that question away, so no text was measured or compared for this report. It says what the decision means for fonts and text, and what it changes in the plan. What is marked *Checked* was run on this Mac (macOS 27.3) with the command shown; what was not looked at is marked *Not checked*.

## 1. The decision

D-12 ([README §8](README.md)): inside a diagram, labels use Apple's system font and its own line breaks. They need not use Lucida Grande 12, the Java app's default on a Mac, or wrap where the Java app wraps. The shapes of diagram objects still follow the Java app (D-9).

## 2. What follows

1. **The system lays out text.** Core Text breaks a label into lines. Draw2D's wrapping rules are not ported, and RND-02 no longer needs the source of the GEF fork. Core Text is not AppKit, so the Rendering target can use it.
2. **The default font is the system font.** An object has a font string only when a font was set on it; 14 of the 39 corpus models hold none at all. Every other label gets the system font, where the Java app on a Mac draws Lucida Grande 12. Its size is the system's standard text size (D-14, §6).
3. **A font that a file names is used as stored:** its name, its height in points, bold and italic, as `FontString` (`ArchimateModel`) reads them. The height is not scaled: `8.0` is 8 points.
4. **A font the Mac lacks** is replaced by the system font, at the stored height and style. In the corpus that is Segoe UI, 8 times in `canvas-swot`; Arial is on a Mac. *Checked:* Core Text does not say that a font is missing. Asked for Segoe UI it gives Helvetica, so RND-01 has to compare the name it gets with the name it asked for.

   ```bash
   swift -e 'import CoreText; for n in ["Arial", "Segoe UI"] { print(n, "->", CTFontCopyFamilyName(CTFontCreateWithName(n as CFString, 12, nil))) }'
   ```

5. **A string that is not a font string** gives the default font, as in the Java app (`FontFactory.get`).
6. **None of this changes a file.** The string is kept as read and written back as it was, also when its font is missing. *Checked:* `FontString` reads every font string in the corpus: six different ones in 639 places, all written on Windows.

   ```bash
   for f in native/Reference/corpus/*.archimate; do unzip -p "$f" model.xml 2>/dev/null || cat "$f"; done | grep -o ' font="[^"]*"' | sort | uniq -c
   ```

7. **What a user sees.** The same label can break at other places in the two apps, and a long label can take a line more or less. Bounds are stored in the file, so no object moves or changes size, and a file that goes back and forth between the two apps stays the same. What the Java app sizes from measured text will differ as well: the width of a group's tab, the size of a legend, the room a connection label takes ([diagram-engine.md §2 and §8](diagram-engine.md)). *Not checked* in the Java source for this report.

## 3. The Mac font scaling

Not built, and left out of the native app (D-14). On a Mac the Java app has a setting, `fontScaling`, off by default (`PreferenceInitializer`), that draws every diagram font at its height × 96/72, so that a diagram made on Windows looks as large as it does there (`FontFactory.getScaledFontDataString`). The plan had it in FND-03 and RND-01 for one reason: to lay text out like a Java app that has the setting on. D-12 took that reason away, and the reference output was made with the setting off. Nothing in the plan needs it now.

It is still something a user can turn on in the Java app. Asked whether the native app should get the same setting, the owner decided to leave it out (D-14).

## 4. The reference output

FND-02's reference output was made by the Java app with Lucida Grande 12 and its own wrapping.

- **Pictures** (61): the text of every label differs from what the native app draws, so a whole picture cannot be compared pixel by pixel. Shapes, colours, lines and positions can. How to compare them without the text is for EXP-01.
- **Bounds:** the bounds of a diagram object come from the file and stay comparable. What is sized from its text does not (§2, point 7). *Not checked:* whether a label at the edge of a view changes the size of its picture, which would shift every bound in that view.
- **Exchange files:** the Java app writes its default font into them: `<font name="Lucida Grande" size="12">` stands 14,756 times in the reference output. With the system font the native app's files differ in those lines. What it writes there is for XCH-04.

  ```bash
  grep -h -o '<font [^>]*>' native/Reference/5.12.1/*/exchange.xml | sort | uniq -c
  ```

- **Saved files and CSV:** not affected.

## 5. What changes in PLAN.md

| Where | Was | Is now |
|---|---|---|
| FND-03, title | Spike: wrap text like the Java app | Font strings and text layout |
| FND-03, introduces | Decision on text layout; parsing of SWT font strings; the Mac font scaling | The font-string value; the report on text layout after D-12 |
| RND-01, introduces | … colour and font-string values; Mac font scaling | … colour values; the font to draw with: the system font by default, a file's own font as stored |
| RND-02, introduces | Wrapping, alignment and text position | Text laid out by the system, with its own line breaks; alignment and text position |
| M0, done when | … both spikes have an answer | … the questions on text layout and canvas technology have an answer |
| Needs from outside, M2 | The GEF fork's source is read before RND-02, RND-10 and RND-11, for text wrapping and routers | Read before RND-10 and RND-11, for the routers |
| Notes on order | RND-02 and CNV-01 are the two specs most likely to be wrong | RND-02 is small; CNV-01 is still the one most likely to be wrong |

No spec is added or dropped, and no dependency changes. RND-02 becomes smaller: it uses Core Text's line breaking where it would have ported Draw2D's. EXP-01 and XCH-04 keep their rows; §4 says what their tests can no longer compare.

## 6. Decided on two points this report left open (D-14)

- **The size of the default font.** D-12 names the font, not its size. The Java app's defaults come to 12 pixels: Lucida Grande 12 on a Mac, Segoe UI 9 on Windows, which is 12 pixels at 96 dpi (`FontFactory.getDefaultViewOSFontData`). Asked whether the native app takes 12 points as well, the owner: "Can we use Apples default sizes so dynamic type works?" So a label without a font of its own uses the system's standard text style at the size the system gives, not a fixed 12 points, and follows the system's text size setting. Boxes keep their stored sizes, so at a larger text size more labels wrap or overflow; on a Mac the standard size is already 13 points where the Java app draws 12.

  *Checked:* on this Mac the body text style is 13 points.

  ```bash
  swift -e 'import AppKit; print(NSFont.preferredFont(forTextStyle: .body).pointSize)'
  ```

  Apple's Human Interface Guidelines give 13 points as the default size on a Mac and say: "macOS doesn't support Dynamic Type." (Typography, in the copy the `apple-hig` skill holds, which is updated for the 27 releases.) The same page lists iOS, iPadOS, tvOS, visionOS and watchOS as the systems where Dynamic Type changes the text size; for this project that is the optional iPad and iPhone app (D-1). *Not checked:* whether the text size setting in System Settings on macOS 27 changes the size that an app like this one gets from a text style. No system setting was changed for this report.
- **The font scaling** (§3) is left out of the native app.

## 7. Open

- **The Java app's other text settings:** a default view font of the user's own choice (`defaultViewFont`) and the word-wrap style of figures (`archimateFigureWordWrapStyle`). *Not checked* for this report. Whether the native app gets them is for APP-04.
