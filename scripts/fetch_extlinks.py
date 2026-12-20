#!/usr/bin/env python3
# Looks up direct Artfakta (Dyntaxa) ids and GBIF keys for the species the app can
# suggest but has no page for: the key's descriptions (data/traits.json) and the image
# model's classes (model-labels.json on the apk branch). Writes data/extlinks.json:
# {scientific name: [dyntaxa id or 0, gbif key or 0]}. Without an id the app falls
# back to a search on the site.
#
# Part of Lamell. Copyright (C) 2026 Jon Solberg
# Licensed under the GNU General Public License v3 or later. See LICENSE.

import json, os, re, sys, time, urllib.request
sys.path.insert(0, os.path.dirname(__file__))
from fetch_gbif import DATA, UA, get, match, clean

LABELS = "https://raw.githubusercontent.com/jonsolberg/lamell/apk/model-labels.json"


def canon(s):
    p = re.sub(r"\s+(s\.\s?lat\.?|s\.\s?str\.?|agg\.?)$", "", s.strip()).split()
    return (p[0] + " " + p[1].split("/")[0]).lower() if len(p) > 1 else s.lower()


def dyntaxa_dataset():
    for d in get("dataset/search", {"q": "Dyntaxa", "type": "CHECKLIST", "limit": 10}).get("results", []):
        if "Dyntaxa" in d.get("title", ""):
            return d["key"]


def dyntaxa_id(ds, name):
    for x in get("species/search", {"datasetKey": ds, "q": name, "limit": 10}).get("results", []):
        if x.get("canonicalName", "").lower() == name.lower():
            m = re.search(r"(\d+)\s*$", str(x.get("taxonID", "")))
            if m:
                return int(m.group(1))
    return 0


def main():
    species = json.load(open(os.path.join(DATA, "species.json"), encoding="utf-8"))
    have = {canon(s["la"]) for s in species}
    names = [t["n"] for t in json.load(open(os.path.join(DATA, "traits.json"), encoding="utf-8"))]
    try:
        with urllib.request.urlopen(urllib.request.Request(LABELS, headers=UA), timeout=60) as r:
            names += json.load(r)
    except Exception as e:
        print("no model labels:", e)
    path = os.path.join(DATA, "extlinks.json")
    old = json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {}
    ds = dyntaxa_dataset()
    print("Dyntaxa dataset", ds)
    out, todo = {}, []
    for n in names:
        n = clean(n)
        if len(n.split()) < 2 or canon(n) in have or n in out:
            continue
        if n in old and all(old[n]):
            out[n] = old[n]; continue
        todo.append(n); out[n] = [0, 0]
    print(f"{len(out)} names, {len(todo)} to look up")
    for i, n in enumerate(todo):
        r = match(n)
        gk = r.get("acceptedUsageKey") or r.get("usageKey") or 0
        did = dyntaxa_id(ds, n) if ds else 0
        out[n] = [did, gk]
        if i % 200 == 0:
            print(i, n, out[n])
        time.sleep(0.05)
    out = {k: v for k, v in sorted(out.items()) if any(v)}
    with open(path, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    print(f"wrote {len(out)}; with Artfakta id {sum(1 for v in out.values() if v[0])}, with GBIF key {sum(1 for v in out.values() if v[1])}")


if __name__ == "__main__":
    main()
