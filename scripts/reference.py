#!/usr/bin/env python3
"""The file handling behind scripts/reference.sh. Not meant to be run by hand.

    reference.py collect <corpus model> <raw folder> <output folder> <repo root>
    reference.py check <corpus folder> <reference folder>
    reference.py readme <reference folder> <Java app version> <macOS version>
"""

import json
import re
import shutil
import struct
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from urllib.parse import quote

XSI_TYPE = "{http://www.w3.org/2001/XMLSchema-instance}type"
VIEW_TYPES = ("ArchimateDiagramModel", "SketchModel", "CanvasModel")
CSV_FILES = ("elements.csv", "relations.csv", "properties.csv")
# To keep the folder small: the large model keeps the pictures and bounds of its first two
# views only, and the 21 earlier versions of Archisurance keep bounds but no pictures.
LARGE, LARGE_VIEWS = "large", 2
EARLIER = re.compile(r"Archisurance-\d\d-")
AREA = re.compile(r'<area shape="rect" coords="(-?\d+),(-?\d+),(-?\d+),(-?\d+)" '
                  r'href="\.\./(elements|views|objects)/(.*?)\.html"')
KINDS = {"elements": "element", "views": "view", "objects": "object"}


def model_bytes(path):
    """The XML of a model file, plain or archive."""
    if zipfile.is_zipfile(path):
        with zipfile.ZipFile(path) as archive:
            return archive.read("model.xml")
    return path.read_bytes()


def read_model(path):
    """The root of a model file, plain or archive."""
    return ET.fromstring(model_bytes(path))


def count(root):
    """Number of elements and of relationships, and the views in file order."""
    elements, relationships, views = 0, 0, []
    for element in root.iter("element"):
        kind = element.get(XSI_TYPE, "").split(":")[-1]
        if kind in VIEW_TYPES:
            views.append(element)
        elif kind.endswith("Relationship"):
            relationships += 1
        else:
            elements += 1
    return elements, relationships, views


def fix_archive_times(path):
    """The Java app stamps the entries of an archive with the time of saving.
    Set them to 1980-01-01, so that two runs give the same bytes."""
    if not zipfile.is_zipfile(path):
        return
    data = bytearray(path.read_bytes())
    end = data.rfind(b"PK\x05\x06")
    entries, _, offset = struct.unpack_from("<HII", data, end + 10)
    for _ in range(entries):
        name, extra, comment = struct.unpack_from("<HHH", data, offset + 28)
        local = struct.unpack_from("<I", data, offset + 42)[0]
        data[offset + 12:offset + 16] = data[local + 10:local + 14] = b"\x00\x00\x21\x00"
        offset += 46 + name + extra + comment
    path.write_bytes(data)


def fix_made_up_ids(path, original):
    """The Java app gives a folder without an id a new random one on every run.
    Number the ids that are not in the corpus model, so that two runs give the same bytes."""
    data = model_bytes(path)
    made_up = []
    for found in re.findall(rb'\bid="(id-[0-9a-f]{32})"', data):
        if found not in original and found not in made_up:
            made_up.append(found)
    if not made_up:
        return
    for number, found in enumerate(made_up, 1):
        data = data.replace(found, b"id-%032d" % number)
    if not zipfile.is_zipfile(path):
        path.write_bytes(data)
        return
    # The XML inside an archive cannot be changed in place: write the archive again,
    # with the same entries in the same order.
    with zipfile.ZipFile(path) as archive:
        entries = [(info, archive.read(info)) for info in archive.infolist()]
    with zipfile.ZipFile(path, "w") as archive:
        for info, content in entries:
            entry = zipfile.ZipInfo(info.filename)
            entry.compress_type = info.compress_type
            archive.writestr(entry, data if info.filename == "model.xml" else content)


def errors(log, root):
    """The exceptions the Java app printed, each without its stack and without this Mac's paths."""
    found, lines = [], log.read_text(encoding="utf-8", errors="replace").splitlines()
    for i, line in enumerate(lines):
        if re.match(r"[\w.$]+(Exception|Error)\b", line):
            message = [line]
            for more in lines[i + 1:]:
                if more.startswith("\tat "):
                    break
                message.append(more)
            found.append("\n".join(message).strip())
    # The Java app names the model by its path, also written as a URL.
    for path in (str(root) + "/", quote(str(root)) + "/"):
        found = [message.replace(path, "") for message in found]
    return found


def areas(view_page):
    """The image map of a view page: what each area points to, and its bounds in picture pixels."""
    page = view_page.read_text(encoding="utf-8")
    return [{"id": target, "kind": KINDS[folder], "x": int(x1), "y": int(y1),
             "width": int(x2) - int(x1), "height": int(y2) - int(y1)}
            for x1, y1, x2, y2, folder, target in AREA.findall(page)]


def write_json(path, value):
    path.write_text(value, encoding="utf-8")


def collect(corpus_model, raw, out, root):
    """Turns what the Java app wrote for one model into its reference files."""
    name = corpus_model.stem
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)

    saved = raw / "saved.archimate"
    if not saved.exists():
        refused = errors(raw / "save.log", root)
        if not refused:
            sys.exit("The Java app stopped without saying why.")
        # Without the exception's class name.
        result = {"loaded": False, "message": refused[0].split(": ", 1)[-1]}
        write_json(out / "result.json", json.dumps(result, indent=2) + "\n")
        print("%s: not loaded" % name)
        return

    original = model_bytes(corpus_model)
    for model in (saved, raw / "resaved.archimate"):
        shutil.copy(model, out / model.name)
        fix_made_up_ids(out / model.name, original)
        fix_archive_times(out / model.name)
    (out / "csv").mkdir()
    for csv in CSV_FILES:
        shutil.copy(raw / "csv" / csv, out / "csv" / csv)
    shutil.copy(raw / "exchange.xml", out / "exchange.xml")

    elements, relationships, views = count(read_model(saved))
    # The report holds one folder named after the model's id.
    report = next(d for d in (raw / "report").iterdir() if (d / "images").is_dir())
    (out / "views").mkdir()
    for view in views[:LARGE_VIEWS] if name == LARGE else views:
        view_id = view.get("id")
        if not EARLIER.match(name):
            shutil.copy(report / "images" / (view_id + ".png"), out / "views" / (view_id + ".png"))
        rows = ",\n".join("  " + json.dumps(area) for area in areas(report / "views" / (view_id + ".html")))
        write_json(out / "views" / (view_id + ".json"), "[\n%s\n]\n" % rows if rows else "[]\n")

    # An export can fail after writing its file: the exchange export checks its own output.
    result = {"loaded": True, "message": None,
              "elements": elements, "relationships": relationships, "views": len(views),
              "exportErrors": errors(raw / "export.log", root)}
    write_json(out / "result.json", json.dumps(result, indent=2) + "\n")
    print("%s: %d elements, %d relationships, %d views" % (name, elements, relationships, len(views)))


def problems_of(name, folder):
    """What is missing from the reference files of one model."""
    if not (folder / "result.json").exists():
        return ["result.json"]
    result = json.loads((folder / "result.json").read_text())
    if not result["loaded"]:
        return [] if result["message"] else ["the message in result.json"]
    missing = [f for f in ["saved.archimate", "resaved.archimate", "exchange.xml"]
               + ["csv/" + csv for csv in CSV_FILES] if not (folder / f).exists()]
    pictures = {p.stem for p in (folder / "views").glob("*.png")}
    bounds = {p.stem for p in (folder / "views").glob("*.json")}
    expected = min(result["views"], LARGE_VIEWS) if name == LARGE else result["views"]
    if len(bounds) != expected or pictures != (set() if EARLIER.match(name) else bounds):
        missing.append("views: %d expected, %d pictures, %d bounds" % (expected, len(pictures), len(bounds)))
    return missing


def check(corpus, reference):
    """Every model of the corpus has its complete set of files."""
    models = sorted(p.stem for p in corpus.glob("*.archimate"))
    failed = 0
    for name in models:
        for problem in problems_of(name, reference / name):
            failed += 1
            print("%s: missing %s" % (name, problem))
    if failed:
        sys.exit(1)
    print("%d models complete" % len(models))


def picture_scale(reference):
    """Pixels in a picture per unit in a view, measured: the width of an area over
    the width of its object in the saved model."""
    scales = set()
    for saved in sorted(reference.glob("*/saved.archimate")):
        for view in count(read_model(saved))[2]:
            bounds = saved.parent / "views" / (view.get("id") + ".json")
            if not bounds.exists():
                continue
            objects = list(view.iter("child"))
            for area in json.loads(bounds.read_text()):
                same = [o for o in objects if o.get("archimateElement") == area["id"]]
                size = same[0].find("bounds") if len(same) == 1 else None
                if size is not None and int(size.get("width", "-1")) > 0:
                    scales.add(area["width"] / int(size.get("width")))
    if len(scales) != 1:
        sys.exit("The pictures do not have one scale: %s" % sorted(scales))
    return "%g" % scales.pop()


def resave_differences(reference):
    """The models whose second save is not byte for byte the first."""
    lines = []
    for saved in sorted(reference.glob("*/saved.archimate")):
        first, second = saved.read_bytes(), (saved.parent / "resaved.archimate").read_bytes()
        if first == second:
            continue
        if zipfile.is_zipfile(saved):
            lines.append("- `%s`: the two archives differ." % saved.parent.name)
            continue
        pairs = zip(first.decode("utf-8").splitlines(), second.decode("utf-8").splitlines())
        number, (old, new) = next((n, p) for n, p in enumerate(pairs, 1) if p[0] != p[1])
        lines.append("- `%s`: first difference in line %d, `%s` became `%s`."
                     % (saved.parent.name, number, old.strip(), new.strip()))
    return lines


def readme(reference, java_version, macos_version):
    scale = picture_scale(reference)
    differences = resave_differences(reference)
    text = """# Reference output of Archi %(java)s

What the Java app makes of every model in `../corpus/`. `scripts/reference.sh` writes this folder; never edit it by hand.

| | |
|---|---|
| Java app | Archi %(java)s, started with its own empty settings, so every setting has its default |
| macOS | %(macos)s |
| Default diagram font | Lucida Grande 12 |
| Font scaling | off |
| Scale of the pictures | %(scale)s: one unit in a view is %(scale)s pixels in a picture and in the bounds |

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

%(differences)s
""" % {"java": java_version, "macos": macos_version, "scale": scale,
       "differences": "\n".join(differences) if differences else "None."}
    (reference / "README.md").write_text(text, encoding="utf-8")

    results = [json.loads(p.read_text()) for p in sorted(reference.glob("*/result.json"))]
    files = sum(1 for p in reference.rglob("*") if p.is_file())
    print("%d models, %d views, %d files" % (len(results), sum(r.get("views", 0) for r in results), files))


if __name__ == "__main__":
    command, arguments = sys.argv[1], sys.argv[2:]
    if command == "collect":
        collect(Path(arguments[0]), Path(arguments[1]), Path(arguments[2]), Path(arguments[3]))
    elif command == "check":
        check(Path(arguments[0]), Path(arguments[1]))
    elif command == "readme":
        readme(Path(arguments[0]), arguments[1], arguments[2])
