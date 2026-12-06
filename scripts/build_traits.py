#!/usr/bin/env python3
# Builds app/src/main/assets/data/traits.json, the descriptions used by the
# "Beskriv svampen" key in Lamell, from Daniel Persson's fungi dataset
# (https://github.com/bolddp/fungi-machinelearning-dataset, MIT licence).
#
# The dataset describes about 800 Swedish fungi: type (gills, pores, ...),
# colours, sizes, habitat, ring, milk and so on. Species in Lamell's own list
# are linked by name; Lamell species the dataset lacks get a coarse entry
# (type from the family, habitat from Lamell's own text), marked "a".
#
# Usage: python scripts/build_traits.py [path/to/fungi-original.json]
#
# Part of Lamell. Copyright (C) 2026 Jon Solberg
# Licensed under the GNU General Public License v3 or later. See LICENSE.

import json
import os
import re
import sys
import urllib.request

COMMIT = "58342d3fcdaaf202f874f4cba862b37c859f90fe"
URL = f"https://raw.githubusercontent.com/bolddp/fungi-machinelearning-dataset/{COMMIT}/data/fungi-original.json"
DATA = os.path.join(os.path.dirname(__file__), "..", "app", "src", "main", "assets", "data")

FREQ = {"never": 0, "seldom": 1, "often": 2, "always": 3}
SUB = {"terrestrial": "m", "wood": "v", "stump": "s", "root": "r", "parasitic": "p", "leaf": "l"}
HAB = {"coniferous": "B", "deciduous": "L", "grass": "G", "oak": "ek", "beech": "bok", "spruce": "gran",
       "pine": "tall", "birch": "bjork", "hazel": "hassel", "alder": "al", "sand": "sand", "aspen": "asp"}
ATT = {"free": "f", "adnate": "a", "emerginate": "u", "decurrent": "n"}
GD = {"crowded": "t", "close": "m", "distant": "g"}
PS = {"small": "s", "medium": "m", "large": "l"}
# Shapes: G gills, P pores, T teeth, V ridges (chanterelle-like), K bracket/polypore,
# F coral/club, M morel/saddle, R ball (puffball, truffle), S cup, J jelly, X other.
GROUP_TYPE = {"Tickor": "K", "Musslingar": "GK", "Fingersvampar": "F", "Klubbsvampar": "F",
              "Blomkålssvampar": "F", "Hornsvampar": "F", "Murklor": "M", "Murklingar": "M",
              "Röksvampar": "R", "Jordstjärnor": "R", "Tryfflar": "R", "Äggsvampar": "R",
              "Skålsvampar": "S", "Brödkorgssvampar": "S", "Gelésvampar": "J", "Kantareller": "V",
              "Trumpetsvampar": "V", "Taggsvampar": "T"}
MTYPE = {"gills": "G", "pores": "P", "teeth": "T", "veins": "V"}
# Lamell species without a dataset entry: the shape from the family (or genus).
FAMILY_TYPE = {"Boletaceae": "P", "Suillaceae": "P", "Albatrellaceae": "PK", "Bankeraceae": "T",
               "Cantharellaceae": "V", "Clavariaceae": "F", "Auriscalpiaceae": "F", "Sparassidaceae": "F",
               "Meripilaceae": "K", "Grifolaceae": "K", "Fomitopsidaceae": "K", "Laetiporaceae": "K",
               "Polyporaceae": "K", "Hymenochaetaceae": "K", "Meruliaceae": "K", "Morchellaceae": "M",
               "Discinaceae": "M", "Helvellaceae": "M", "Tuberaceae": "R", "Pyronemataceae": "S",
               "Tremellaceae": "J", "Dacrymycetaceae": "J", "Auriculariaceae": "J", "Xylariaceae": "F",
               "Phallaceae": "X", "Leotiaceae": "X"}
GENUS_TYPE = {"Hydnum": "T", "Clavulina": "F", "Ramaria": "F", "Gomphus": "V", "Lycoperdon": "R",
              "Langermannia": "R", "Apioperdon": "R", "Panus": "GK", "Pleurotus": "GK"}
WORDS = [("barrskog", "hab", "B"), ("lövskog", "hab", "L"), ("blandskog", "hab", "B"), ("blandskog", "hab", "L"),
         ("gräs", "hab", "G"), ("äng", "hab", "G"), ("betesmark", "hab", "G"), ("park", "hab", "G"), ("gräsmatt", "hab", "G"),
         ("gran", "hab", "gran"), ("tall", "hab", "tall"), ("björk", "hab", "bjork"), ("ek", "hab", "ek"),
         ("bok", "hab", "bok"), ("asp", "hab", "asp"), ("hassel", "hab", "hassel"), ("al ", "hab", "al"), ("sand", "hab", "sand"),
         ("stubb", "sub", "s"), ("ved", "sub", "v"), ("stam", "sub", "v"), ("träd", "sub", "v"), ("marken", "sub", "m"),
         ("mossa", "sub", "m"), ("på mark", "sub", "m")]


def hexes(cols):
    # The dataset stores colours as [B, G, R].
    return ["#%02x%02x%02x" % (c[2], c[1], c[0]) for c in (cols or [])]


def canon(s):
    s = re.sub(r"\s+(s\.\s?lat\.?|s\.\s?str\.?|var\..*)$", "", s or "")
    return s.split("/")[0].strip().lower()


def entry(x):
    e = {"n": x["latinName"], "sv": (x.get("commonNames") or {}).get("sv", "")}
    if x.get("isMushroom"):
        t = MTYPE.get(x.get("mushroomType"), "G")
        if (x.get("groupName") or {}).get("sv") == "Tickor":
            t += "K"
    else:
        t = GROUP_TYPE.get((x.get("groupName") or {}).get("sv"), "X")
    e["t"] = t
    e["sub"] = "".join(sorted({SUB[s] for s in x.get("substrates", []) if s in SUB}))
    e["hab"] = sorted({HAB[h] for h in x.get("habitats", []) if h in HAB})
    for k, key in (("cl", "growsClustered"), ("sc", "scaledCap"), ("sp", "spottedCap"), ("st", "stripedCap"),
                   ("ri", "stipeRing"), ("ju", "visibleJuice")):
        if x.get(key) in FREQ:
            e[k] = FREQ[x[key]]
    if x.get("capSubAttachments"):
        e["at"] = "".join(sorted({ATT[a] for a in x["capSubAttachments"] if a in ATT}))
    if x.get("gillsDistance") in GD:
        e["gd"] = GD[x["gillsDistance"]]
    if x.get("poresSize") in PS:
        e["ps"] = PS[x["poresSize"]]
    for k, key in (("cap", "capColors"), ("gc", "capSubColors"), ("stc", "stipeColors"), ("spc", "sporeColors"),
                   ("jc", "juiceColors"), ("bc", "bodyColors")):
        if x.get(key):
            e[k] = hexes(x[key])
    for k, lo, hi in (("csz", "capSizeMin", "capSizeMax"), ("sw", "stipeWidthMin", "stipeWidthMax"),
                      ("bsz", "bodySizeMin", "bodySizeMax")):
        if x.get(lo) is not None and x.get(hi) is not None:
            e[k] = [x[lo], x[hi]]
    if x.get("distinctSmell"):
        e["sm"] = (x.get("smellDescriptions") or {}).get("sv", "") or "Tydlig"
    if x.get("distinctTaste"):
        e["ta"] = (x.get("tasteDescriptions") or {}).get("sv", "") or "Tydlig"
    pe = x.get("parboiledEdibility")
    if pe == "deadly":
        e["ed"] = "D"
    elif pe == "posionous":
        e["ed"] = "G"
    return e


# Named colours for the hand-written entries below.
C = {"vit": "#f4f1ea", "kram": "#eee0b8", "gul": "#e8c234", "guldgul": "#e6a817", "orange": "#e8781e",
     "aprikos": "#f0a868", "rod": "#c8281e", "rosa": "#e7a0a6", "vinrod": "#7a2333", "lila": "#8a5a9a",
     "gron": "#6f8a4a", "oliv": "#7a7a3a", "ljusbrun": "#c49a6c", "brun": "#8a5a32", "rodbrun": "#8a3e22",
     "morkbrun": "#4e3222", "gra": "#9a9690", "morkgra": "#55524d", "svart": "#222222", "ockra": "#c8963c",
     "rost": "#a8542a", "blagron": "#4f7d74", "skar": "#d8b4b8"}
# Lamell species that the dataset lacks: hand-written basics from Lamell's own descriptions.
# cap colours, underside colours, cap/body size in mm, ring (0-3), milk (0-3), clustered (0-3).
HAND = {
    "Aprikoskremla": ("aprikos orange gul", "kram gul", (30, 70)),
    "Aspmusseron": ("gul guldgul ljusbrun", "gul", (40, 100), {"sm": "Mjöl"}),
    "Bagnolitryffel": ("morkbrun svart", None, (20, 60)),
    "Blek fingersvamp": ("kram ljusbrun lila", None, (60, 150)),
    "Blek kantarell": ("kram vit gul", "kram vit", (30, 80)),
    "Brun flugsvamp": ("brun morkbrun", "vit", (80, 200), {"ri": 3, "sp": 3}),
    "Brun narrkantarell": ("brun ljusbrun", "orange ockra", (20, 60)),
    "Diskvaxskivling": ("ockra ljusbrun kram", "kram", (20, 50)),
    "Ekvaxskivling": ("vit kram", "vit", (40, 80)),
    "Falsk djävulssopp": ("rosa gra kram", "rod gul", (60, 200)),
    "Falsk rutsopp": ("brun ljusbrun", "gul", (30, 70)),
    "Fjällig gallmusseron": ("brun gra morkbrun", "vit kram", (40, 80), {"sc": 2, "ta": "Bitter"}),
    "Fläckkantarell": ("gra morkgra", "vit", (20, 50)),
    "Fläcksopp": ("brun morkbrun gra", "vit gra", (40, 120)),
    "Giftkremla": ("rod", "vit", (30, 80), {"ta": "Skarp"}),
    "Granbronssopp": ("brun ljusbrun", "gul", (60, 200)),
    "Gransillkremla": ("vinrod lila rod", "kram", (40, 100), {"sm": "Sill"}),
    "Grå tallblodriska": ("gra orange", "orange", (40, 100), {"ju": 3}),
    "Grönfläckig vinriska": ("orange gron", "orange", (40, 100), {"ju": 3}),
    "Gul fingersvamp": ("gul guldgul", None, (60, 200)),
    "Gul lammticka": ("gul kram", "vit", (40, 120)),
    "Gyllenskivling": ("guldgul orange", "guldgul", (80, 250), {"ri": 3, "cl": 2}),
    "Kantmusseron": ("gul oliv ljusbrun", "gul", (40, 90)),
    "Klockmurkla": ("brun ljusbrun", None, (20, 40)),
    "Koppartaggsvamp": ("rodbrun brun", "brun", (40, 100)),
    "Kärrsopp": ("vit gra ljusbrun", "vit gra", (40, 100)),
    "Lammticka": ("kram ljusbrun rosa", "vit", (50, 150)),
    "Liten kandelabersvamp": ("vit kram", None, (20, 60)),
    "Luktmusseron": ("vit kram", "vit", (20, 60), {"sm": "Stark, obehaglig"}),
    "Lärksopp": ("guldgul orange rost", "gul", (40, 120), {"ri": 3}),
    "Motaggsvamp": ("brun morkbrun", "gra", (50, 150), {"sc": 3}),
    "Olivsillkremla": ("oliv gron gra", "kram", (40, 100), {"sm": "Sill"}),
    "Orange kantarell": ("orange guldgul", "orange", (10, 40)),
    "Orange taggsvamp": ("orange rost vit", "brun", (40, 100)),
    "Parkfjällskivling": ("brun ljusbrun kram", "vit", (80, 200), {"ri": 3, "sc": 3}),
    "Pepparkremla": ("vinrod rodbrun", "kram", (50, 120), {"ta": "Skarp"}),
    "Puckelbläcksvamp": ("gra ljusbrun", "gra svart", (20, 50), {"cl": 3}),
    "Rosentrattskivling": ("vit kram rosa", "rosa", (30, 80), {"sm": "Mjöl"}),
    "Ruttaggsvamp": ("brun gra", "brun", (40, 100)),
    "Rättikmusseron": ("vit kram", "vit kram", (40, 100), {"sm": "Rättika"}),
    "Saffransticka": ("orange aprikos", "orange", (50, 150)),
    "Sillkremla": ("vinrod brun oliv", "kram", (50, 120), {"sm": "Sill"}),
    "Skrovlig taggsvamp": ("brun ljusbrun", "brun", (50, 120), {"sc": 3}),
    "Slemsopp": ("gul oliv", "gul", (30, 80), {"ri": 2}),
    "Sotmurkla": ("morkgra svart", None, (20, 60)),
    "Sotvaxskivling": ("morkgra gra", "vit", (40, 100)),
    "Stackfjällskivling": ("brun kram", "vit", (80, 160), {"ri": 3, "sc": 3}),
    "Storkremla": ("rod vinrod", "kram", (60, 150)),
    "Streckvaxskivling": ("gra morkgra", "vit", (40, 100)),
    "Svart hattmurkla": ("morkgra svart", None, (20, 50)),
    "Sydlig kantmusseron": ("gul oliv gra", "vit gul", (40, 100)),
    "Tallvaxing": ("gra morkgra oliv", "vit", (40, 100)),
    "Vindlad klockmurkla": ("brun ljusbrun", None, (20, 50)),
    "Violgubbe": ("lila brun", "lila", (40, 100)),
    "Vit hattmurkla": ("vit kram", None, (20, 60)),
    "Vit kungschampinjon": ("vit kram", "rosa brun", (80, 250), {"ri": 3}),
    "Vit taggsvamp": ("vit kram", "vit", (40, 100)),
    "Vitfotad aspsopp": ("orange aprikos", "vit gra", (60, 200)),
    "Vitgrå vaxskivling": ("vit gra", "vit", (40, 100)),
    "Zonerad granblodriska": ("orange gron", "orange", (40, 100), {"ju": 3}),
    "Äggkremla": ("gul guldgul", "gul", (20, 50)),
    "Sprängticka": ("svart brun", None, (100, 300)),
    "Rödskivig kanelspindling": ("ljusbrun brun", "rod", (20, 50)),
}


def coarse(s):
    genus = s["la"].split()[0]
    e = {"n": s["la"], "sv": s["sv"], "id": s["id"], "a": 1,
         "t": GENUS_TYPE.get(genus) or FAMILY_TYPE.get(s.get("f"), "G")}
    text = " " + " ".join(s.get(k, "") for k in ("h",)).lower() + " "
    sub, hab = set(), set()
    for w, kind, code in WORDS:
        if re.search(r"(?<![a-zåäö])" + re.escape(w.strip()), text):
            (sub if kind == "sub" else hab).add(code)
    if not sub:
        sub = {"v"} if "K" in e["t"] else {"m"}
    e["sub"] = "".join(sorted(sub))
    if hab:
        e["hab"] = sorted(hab)
    hand = HAND.get(s["sv"])
    if hand:
        cap, under, size = hand[:3]
        bodyless = e["t"] in ("F", "M", "R", "S", "J", "X") or e["t"] == "K"
        e["bc" if bodyless else "cap"] = [C[c] for c in cap.split()]
        if under:
            e["gc"] = [C[c] for c in under.split()]
        e["bsz" if bodyless else "csz"] = list(size)
        e.update(hand[3] if len(hand) > 3 else {})
        for k in ("ri", "ju", "sc", "sp", "cl"):
            e.setdefault(k, 0)
    return e


def main():
    if len(sys.argv) > 1:
        data = json.load(open(sys.argv[1], encoding="utf-8"))
    else:
        with urllib.request.urlopen(URL, timeout=60) as r:
            data = json.load(r)
    species = json.load(open(os.path.join(DATA, "species.json"), encoding="utf-8"))
    syn = json.load(open(os.path.join(DATA, "synonyms.json"), encoding="utf-8"))
    # Old name in the dataset -> Lamell name, besides synonyms.json.
    extra = {"Clavicorona pyxidata": "Artomyces pyxidatus", "Discina gigas": "Gyromitra gigas",
             "Lentinus conchatus": "Panus conchatus", "Amanita spissa": "Amanita excelsa",
             "Coprinus micaceus": "Coprinellus micaceus", "Agaricus silvaticus": "Agaricus sylvaticus",
             "Hygrophorus persoonii": "Hygrophorus glutinifer", "Lactarius mitissimus": "Lactarius aurantiacus",
             "Tricholoma nauseosum": "Tricholoma matsutake", "Tricholoma album": "Tricholoma stiparophyllum",
             "Tricholoma luridum": "Tricholoma guldeniae"}
    by_name = {canon(s["la"]): s for s in species}
    for old, new in list(syn.items()) + list(extra.items()):
        if canon(new) in by_name:
            by_name.setdefault(canon(old), by_name[canon(new)])
    out, used = [], set()
    for x in data:
        e = entry(x)
        s = by_name.get(canon(x["latinName"]))
        if s and s["id"] not in used:
            e["id"] = s["id"]
            used.add(s["id"])
            e.pop("ed", None)  # Lamell's own edibility applies
        out.append(e)
    missing = [s for s in species if s["id"] not in used]
    out += [coarse(s) for s in missing]
    with open(os.path.join(DATA, "traits.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
    print(f"{len(out)} entries; {len(used)} of {len(species)} Lamell species described by the dataset, "
          f"{len(missing)} with a coarse entry")


if __name__ == "__main__":
    main()
