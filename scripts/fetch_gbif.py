#!/usr/bin/env python3
# Looks up every species in data/species.json in the GBIF backbone taxonomy
# and writes data/gbif.json ({artfakta id: GBIF taxon key}). The app uses the
# key for the link to the species page on gbif.org and for the distribution
# map (GBIF map tiles) on each species page.
#
# Part of Lamell. Copyright (C) 2026 Jon Solberg
# Licensed under the GNU General Public License v3 or later. See LICENSE.

import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

DATA = os.path.join(os.path.dirname(__file__), "..", "app", "src", "main", "assets", "data")
UA = {"User-Agent": "Lamell (https://github.com/jonsolberg/lamell)", "Accept": "application/json"}
# Names GBIF knows under another spelling or rank.
OVERRIDE = {"Suillus grevillei var. clintonianus": "Suillus clintonianus"}


def clean(la):
    la = OVERRIDE.get(la, la)
    la = re.sub(r"\s+(s\.\s?lat\.?|s\.\s?str\.?)$", "", la)
    return la.split("/")[0].strip()


BACKBONE = "d7dddbf4-2cf0-4f39-9b2a-bb099caae36c"


def get(path, params):
    url = "https://api.gbif.org/v1/" + path + "?" + urllib.parse.urlencode(params)
    for attempt in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                return json.load(r)
        except Exception as e:  # network hiccup: wait and retry
            print("retry", url, e, file=sys.stderr)
            time.sleep(3 * (attempt + 1))
    return {}


def match(name):
    r = get("species/match", {"name": name, "kingdom": "Fungi", "strict": "true"})
    if r.get("usageKey") and r.get("matchType") != "HIGHERRANK":
        return r
    # Ambiguous names (several authors) only match a higher rank: search the
    # backbone for the species itself and prefer an accepted name.
    hits = get("species/search", {"q": name, "rank": "SPECIES", "datasetKey": BACKBONE, "limit": 20}).get("results", [])
    hits = [x for x in hits if x.get("canonicalName") == name and x.get("kingdom") == "Fungi"]
    hits.sort(key=lambda x: (x.get("taxonomicStatus") != "ACCEPTED", x.get("key", 0)))
    if not hits:
        return {}
    x = hits[0]
    return {"usageKey": x.get("nubKey") or x["key"], "acceptedUsageKey": x.get("acceptedKey"),
            "matchType": "SEARCH", "status": x.get("taxonomicStatus"), "scientificName": x.get("scientificName")}


def main():
    species = json.load(open(os.path.join(DATA, "species.json"), encoding="utf-8"))
    syn = json.load(open(os.path.join(DATA, "synonyms.json"), encoding="utf-8"))
    old = {v: k for k, v in syn.items()}
    out, missing = {}, []
    for s in species:
        name = clean(s["la"])
        r = match(name)
        if not r.get("usageKey") and name in old:
            r = match(old[name])
        key = r.get("acceptedUsageKey") or r.get("usageKey")
        if key:
            out[str(s["id"])] = key
            if r.get("matchType") != "EXACT" or r.get("status") != "ACCEPTED":
                print(f"note: {s['sv']} ({name}) -> {r.get('scientificName')} [{r.get('matchType')}, {r.get('status')}]")
        else:
            missing.append(f"{s['sv']} ({name})")
        time.sleep(0.1)
    with open(os.path.join(DATA, "gbif.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, separators=(",", ":"))
    print(f"{len(out)} of {len(species)} species matched")
    for m in missing:
        print("missing:", m)


if __name__ == "__main__":
    main()
