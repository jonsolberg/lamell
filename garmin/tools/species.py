#!/usr/bin/env python3
# Lamell for Garmin - copies the species names and seasons from the Android
# app's species.json into the watch app (resources/jsondata/species.json).
# Copyright (C) 2026 Jon Solberg - GPL v3 or later, see LICENSE.
#
# Only id, Swedish name and season months go to the watch. Edibility is left
# out on purpose: the watch never says whether a mushroom can be eaten.
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "app/src/main/assets/data/species.json"
DST = ROOT / "garmin/resources/jsondata/species.json"

ORDER = "abcdefghijklmnopqrstuvwxyzåäö"


def key(name):
    return [ORDER.index(c) if c in ORDER else -1 for c in name.lower()]


species = json.loads(SRC.read_text(encoding="utf-8"))
rows = [[s["id"], s["sv"], s["m"][0], s["m"][1]] for s in species if s.get("m")]
rows.sort(key=lambda r: key(r[1]))
DST.write_text(json.dumps(rows, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
print(f"{len(rows)} species -> {DST.relative_to(ROOT)}")
