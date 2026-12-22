# Reference output of Archi 5.12.1

What the Java app makes of every model in `../corpus/`. `scripts/reference.sh` writes this folder; never edit it by hand.

| | |
|---|---|
| Java app | Archi 5.12.1, started with its own empty settings, so every setting has its default |
| macOS | 27.3 |
| Default diagram font | Lucida Grande 12 |
| Font scaling | off |
| Scale of the pictures | 2: one unit in a view is 2 pixels in a picture and in the bounds |

A run on a screen with another scale factor gives pictures and bounds at that scale.

Per model:

- `saved.archimate`: the model loaded and saved. `resaved.archimate`: `saved.archimate` loaded and saved again.
- `csv/` and `exchange.xml`: the CSV and Open Exchange exports.
- `views/<view id>.png` and `.json`: the picture of a view and its image map from the HTML report. Each entry is what an area points to (an element, a view or another diagram object, by id) and its bounds in picture pixels.
- `result.json`: whether the model loaded, the Java app's message if not, and the counts.

To keep the folder small, `large` has the picture and the bounds of its first two views only, and the 21 earlier versions of Archisurance (`Archisurance-01-…` to `Archisurance-21-…`) have the bounds of every view but no picture.

`exportErrors` in `result.json` is what the Java app reported while exporting. The exchange export checks its own file against the schema after writing it, and for some old models that check fails.

Two things the Java app writes are different on every run. The script replaces them by fixed values, so that two runs give the same bytes; nothing else is changed:

- The time of saving on the entries of an archive file becomes 1980-01-01.
- An id the Java app makes up, for a folder that has none in the corpus model, becomes `id-` and its number in the file, in 32 digits. An archive file in which that happens is written again by the script, with the same entries in the same order.

## Models whose second save differs from the first

None.
