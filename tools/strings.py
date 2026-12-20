#!/usr/bin/env python3
"""Builds the string catalogues and the story files from tools/strings/<language>.txt. Run scripts/build.sh first: the keys come from the compiler.
   Each file has the screen texts in the order of en.txt, a line with ---, seven stories (title and two paragraphs) and the location question.
   It fails when a text is missing, a placeholder, a number or a proper name differs, or the code and en.txt disagree."""
import json, pathlib, re, sys
R = pathlib.Path(__file__).parent.parent; sys.path.insert(0, str(R / "tools"))
from keys import keys
LANGS = re.search(r"supported = \[(.*?)\]", (R / "AlcyoneCore/Sources/AlcyoneCore/Languages.swift").read_text(), re.S)[1]
LANGS = re.findall(r'"([^"]+)"', LANGS)
TOPICS = ["myth", "history", "science", "bird", "stars", "places", "advice"]
plain = lambda k: not re.sub(r"%(@|lld)|[\s.,·]", "", k) or "${" in k or k == "meltemiapps.co.uk"
spec = lambda s: re.findall(r"%(?:lld|@)", s)
marks = lambda s: sorted(re.findall(r"\d+(?:\.\d+)?|MET Norway|GPLv3|iPhone|IP|GNU|Alcedo atthis|CC BY", re.sub(r"%(lld|@)", "", s)))
def read(l):
    ui, _, rest = (R / f"tools/strings/{l}.txt").read_text().strip().partition("\n---\n")
    return ui.split("\n"), rest.split("\n")
found, bad, data = {k for k in keys() if not plain(k)}, [], {}
en, en_rest = read("en")
bad += [f"in the code but not translated: {k!r}" for k in sorted(found - set(en))] + [f"translated but not in the code: {k!r}" for k in en if k not in found]
for l in LANGS:
    if not (R / f"tools/strings/{l}.txt").exists(): bad.append(f"{l}: no file"); continue
    ui, rest = read(l)
    for what, a, b in (("texts", en, ui), ("stories", en_rest, rest)):
        if len(a) != len(b): bad.append(f"{l}: {len(b)} {what}, expected {len(a)}")
        for k, v in zip(a, b):
            if not v.strip() or v != v.strip() or spec(v) != spec(k) or marks(v) != marks(k): bad.append(f"{l}: {k!r} -> {v!r}")
            if l != "en" and v == k and len(k) > 25: bad.append(f"{l}: not translated: {k!r}")
    data[l] = (ui, rest)
if not bad:
    unit = lambda v: {"stringUnit": {"state": "translated", "value": v}}
    def write(path, strings): (R / path).write_text(json.dumps({"sourceLanguage": "en", "strings": strings, "version": "1.0"}, ensure_ascii=False, indent=2) + "\n")
    strings = {k: {"extractionState": "manual", "localizations": {l: unit(data[l][0][i]) for l in LANGS}} for i, k in enumerate(en)}
    strings |= {k: {"shouldTranslate": False} for k in keys() if plain(k) and "${" not in k}
    write("Shared/Resources/Localizable.xcstrings", dict(sorted(strings.items())))
    write("App/InfoPlist.xcstrings", {"NSLocationWhenInUseUsageDescription": {"extractionState": "manual", "localizations": {l: unit(data[l][1][21]) for l in LANGS}}})
    for l in LANGS:
        r = data[l][1]
        (R / f"AlcyoneCore/Sources/AlcyoneCore/Resources/Content/{l}.json").write_text(json.dumps([{"id": t, "title": r[3 * i], "paragraphs": r[3 * i + 1:3 * i + 3]} for i, t in enumerate(TOPICS)], ensure_ascii=False, indent=1) + "\n")
print(f"{len(en)} texts and {len(TOPICS)} stories in {len(data)} of {len(LANGS)} languages, {len(bad)} problems"); print("\n".join(bad[:60])); sys.exit(bool(bad))
