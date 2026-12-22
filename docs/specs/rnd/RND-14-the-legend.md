# RND-14 The legend

Milestone: M2 · Depends on: RND-04, RND-05, RND-06, RND-07, RND-16 · Introduces: the legend figure and its options; the icons of the 11 relationships

## 1. Goal

A legend is a box on an ArchiMate view that lists the kinds of things on that view: one row per element type, relationship type and specialization, each with its small icon and its name. Nobody types it; it is built from the view every time it is drawn. In the file it is a note with one extra feature that holds its options. This spec reads the options, builds the rows in the Java app's order and draws them in columns. The row text is drawn in the system font (D-12), so the columns after the first can start a little further left or right than in the Java app.

## 2. Click-through test

There is no window yet. The spec's picture test draws each legend on its own.

1. Run `swift test --package-path native/Packages/ArchimateKit --filter LegendPictureTests`. It passes and writes pictures to `.derived/pictures/RND-14/legend/<view id>.png`.
2. Open the picture of the view "Defaults" next to its Java picture in `native/Reference/5.12.1/legend/views/`. The legend has the same rows in the same order: elements by layer, then relationships, each group by name. Every row has the same icon on the same fill colour, at the same place.
3. Open "Two columns" (four rows per column). The rows break into columns at the same row. The second column can start a few points off from the Java picture; the first is at the same place.
4. Open "By name, no colours". The elements are in one alphabetical run, the relationships after them, and the icons have no fill.
5. Open "Specializations". A specialization has its own row with its own name, and its image as the icon when it has one.
6. Open "Elements only". No relationship rows.
7. Open "Relationships only". Eleven rows in one column, each with the small slanted line of its relationship: solid, dashed or dotted, with its arrow, diamond or ball, as in the Java picture.

## 3. Data model

In `ArchimateRendering`:

- `LegendOptions`: read from, and written back to, the text of the feature `legend`, in the form `display=15,rows=15,offset=0,color=1,sort=1`. Fields: show elements, relationships, specialized elements, specialized relationships (bits 1, 2, 4 and 8 of `display`); rows per column, 1 to 100, default 15; width offset, -200 to 200, default 0; colours 0 none, 1 core, 2 user, default 1; sort 0 by name, 1 by category, default 1. A missing or unreadable part gets its default; a value out of range is moved to the nearest limit.
- `LegendEntry`: a type or a specialization, its label and its fill colour.
- `LegendFigure`: the figure, with the size its content needs.

A note is a legend when it has the feature `legend`, whatever its value. *Assumed:* MDL-05 keeps the feature's text as it is and has no legend options of its own.

## 4. Java reference

Under `com.archimatetool.editor/src/com/archimatetool/editor/`:

- `diagram/figures/diagram/LegendFigure.java` and `LegendGraphics.java`: content, order, layout.
- `diagram/figures/FigureIconFactory.java`: draws a type's icon at a point.
- `diagram/editparts/diagram/LegendEditPart.java`: when the legend is rebuilt.
- `ui/factory/diagram/NoteUIProvider.java`: a note with the feature is a legend; its first size is 210 by 320.
- `com.archimatetool.model/src/com/archimatetool/model/ILegendOptions.java` and `impl/LegendOptions.java`, `impl/FeatureOptions.java`: the options.

**Where.** Only on an ArchiMate view. On a sketch or canvas view the box is drawn and stays empty.

**The box.** Drawn like any rectangle figure of RND-03, with the gradient of RND-16: fill, gradient, opacity, line. A legend has no text of its own, no label expression, no image, no text alignment and no border type.

**Rows.** Every ArchiMate object and connection on the view counts, nested ones too.

- A concept without a specialization gives a row for its type, if elements or relationships are shown. The label is the type's display name.
- A concept with a primary specialization gives a row for that specialization, if specialized elements or relationships are shown. The label is the specialization's name.
- Equal rows are listed once.
- The fill behind an icon: core is the built-in default fill of the type; user is the default fill the user set for the type; none is no fill. The icon's lines are black.

**Order**

1. Relationships come after all elements.
2. Sorted by name: all elements are one group. Sorted by category: strategy, business, application, technology, physical, motivation, implementation and migration, then the rest. A specialization counts as its type.
3. Inside a group by label, compared with the system's rules for the current language.

**Layout.** Constants: left margin 5, icon margin 26, top 5, row spacing 22. `fontHeight` is the line height of the legend's font, `rowHeight = max(fontHeight, 22)`.

- `iconX = box.x + 5`, `textX = iconX + 26`, `y = box.y + 5`.
- For each row: `midY = y + rowHeight / 2`. The icon is drawn at an origin that differs per type: the table in `LegendGraphics.drawIcon`, copied as it is, for example `(iconX + 8, midY - 8)` for a business actor and `(iconX + 4, midY - 7)` for every relationship. The label is drawn in one line at `(textX, y + max(0, (22 - fontHeight) / 2))`, in the note's font colour. Then `y += rowHeight`.
- A new column starts when the row's index is a multiple of the rows per column: `y` goes back to `box.y + 5`, and `iconX` and `textX` move right by the widest label of the column just finished plus 31, plus the width offset.
- A specialization with an image shows that image as a 16 by 16 icon at `(iconX + 4, midY - 8)`. The picture is handed to the figure, as a user's image is to any figure; EXP-01 reads it from the model.
- The content's size: width from the box's left edge to the end of the widest label of the last column, plus 5; height the top margin, the rows of the tallest column, and 5 more. A legend whose stored size is smaller cuts its content off; nothing wraps.

**Relationship icons.** Each is a line one unit wide from `(x, y + 13)` to `(x + 13, y)`, with `(x, y)` the origin, in the icon colour, with a small mark at one end. For example: serving has an open arrow of 5 at the top right; composition a filled square of 4 at the bottom left and aggregation a hollow one; assignment a filled arrow and a ball; flow a dash of 3 and 1.5 with a filled arrow; influence the same dash with an open arrow and a small plus; access and realization a dash of 1.5. The eleven drawings are taken call by call from the `drawIcon` of each class in `diagram/figures/connections/`.

**When.** The rows are worked out again when the legend's feature changes, when an ArchiMate object or connection is added to or removed from the view, and when the specialization of a concept on the view changes. This spec builds them on every draw.

**What is still the same as in the Java app, and what is not.** Rows, order, icons, fills, the first column and every row's height are the same, as long as the font is not taller than 22. Label widths differ (D-12), so later columns and the content's size can differ.

**Different on purpose**

- The Java app lets the user rename a type's label in its legend settings (`legendLabel_<type>`) and set the defaults of a new legend. *Assumed:* neither is in this spec; the label is the type's display name.
- *Assumed:* the user's default fill is the default fill RND-03 gives a type. Until the app has colour settings of its own, user and core look the same.
- This spec draws the icons of the 11 relationships, ported from the `getIconDelegate()` of the classes in `diagram/figures/connections/`. RND-09 leaves them to the legend. A legend uses no label expression, so RND-12 is not needed here.

## 5. UI on macOS

None: no screen. Creating a legend and changing its options is CNV-13.

## 6. Automation

None.

## 7. File compatibility

Reads the feature `legend`. Writing the options back gives the Java app's text, in its order of parts, so a model that is not changed saves to the same bytes (P3). No model in the corpus has a legend, so this spec adds the corpus model `legend.archimate`, written by hand, and its reference output from `scripts/reference.sh --model legend`. Its six views are those of section 2; each holds elements of every layer, a junction, a group, relationships of all 11 types, one specialization with an image and one without, and one legend.

## 8. Localization

None new: the labels are the type names that earlier specs put in the String Catalog.

## 9. Tests

- L1 Unit: `tests/com.archimatetool.model.tests/src/com/archimatetool/model/impl/LegendOptionsTests.java` carried over (5 tests: defaults, from a note, the builder, the limits, the feature text).
- L1 Unit: of `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/diagram/figures/diagram/LegendFigureTests.java` only the check that a legend has no image of its own; the rest tests Draw2D parts.
- L1 Unit, new: the rows and their order for each view of `legend`, as lists of labels; the column breaks for 1, 4 and 15 rows per column; the icon and text positions for a fixed label width; the content's size.
- L2 Parity: for each view of `legend`, the first column of our picture against the Java picture, compared pixel by pixel, with a tolerance for antialiasing, in the strip from the box's left edge to `textX` (the icons and their fills). The labels are not compared.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
