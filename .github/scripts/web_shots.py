#!/usr/bin/env python3
# Screenshots of Lamell's interface for the README, taken in a desktop browser
# (Playwright) with a stand-in for the Android bridge, so the maps load real
# OpenStreetMap and GBIF tiles. Writes docs/screenshot-*.png.
#
# Part of Lamell. Copyright (C) 2026 Jon Solberg
# Licensed under the GNU General Public License v3 or later. See LICENSE.
import asyncio, functools, http.server, json, os, threading
from playwright.async_api import async_playwright

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ASSETS = os.path.join(ROOT, "app", "src", "main", "assets")
OUT = os.path.join(ROOT, "docs")
species = json.load(open(os.path.join(ASSETS, "data", "species.json"), encoding="utf-8"))
LABELS = [s["la"] for s in species]
IDX = {s["id"]: i for i, s in enumerate(species)}
FINDS = [
  {"id":"f1","created":1,"date":"2026-09-02","sp":3213,"place":"Delsjön, vid bäcken","lat":57.6905,"lon":12.0330,"acc":8},
  {"id":"f2","created":2,"date":"2026-09-20","sp":2979,"place":"Härlanda tjärn","lat":57.7032,"lon":12.0193,"acc":12},
  {"id":"f3","created":3,"date":"2026-10-05","sp":245630,"place":"Skatås","lat":57.7051,"lon":12.0412,"acc":6},
  {"id":"f4","created":4,"date":"2026-10-11","sp":3217,"place":"Stora Delsjön, östra sidan","lat":57.6851,"lon":12.0575,"acc":9},
  {"id":"f5","created":5,"date":"2026-08-24","sp":4251,"place":"Lilla Delsjön","lat":57.6935,"lon":12.0472,"acc":15},
  {"id":"f6","created":6,"date":"2026-10-18","sp":5964,"place":"Kålleredsvägen","lat":57.6781,"lon":12.0388,"acc":10},
]
for f in FINDS: f.update(name="", note="", count="", photos=[])
MOCK = """
localStorage.setItem('disclaimer','1'); localStorage.setItem('disclaimer2','1'); localStorage.removeItem('spSort'); localStorage.removeItem('fSort');
window.Android = {
  takePhoto(){ setTimeout(()=>onPhoto({id:'p1',shared:false}),50); }, pickPhoto(){ this.takePhoto(); },
  canClassify(){ return true; },
  classify(id){ setTimeout(()=>onPredictions({id, ms:420, top:%s}), 100); },
  locate(){}, readFinds(){ return %s; }, writeFinds(){ return true; }, cleanPhotos(){}, share(){}, shareFile(){}, shareFind(){}, openUrl(){},
  version(){ return '%s'; }, isSystemDark(){ return !!window.__dark; }, setDark(){}
};
""" % (json.dumps([{"i": IDX[3213], "p": .86}, {"i": IDX[3216], "p": .07}, {"i": IDX[4400], "p": .03}, {"i": IDX[3214], "p": .01}]),
       json.dumps(json.dumps(FINDS)), os.environ.get("VERSION", ""))


class Handler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass


def serve():
    h = functools.partial(Handler, directory=ASSETS)
    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 8765), h)
    threading.Thread(target=srv.serve_forever, daemon=True).start()


async def main():
    serve()
    os.makedirs(OUT, exist_ok=True)
    async with async_playwright() as p:
        b = await p.chromium.launch()
        for dark in (False, True):
            ctx = await b.new_context(viewport={"width": 360, "height": 743}, device_scale_factor=1.5)
            await ctx.add_init_script(("window.__dark=true;" if dark else "") + MOCK)
            await ctx.route("**/model/labels.json", lambda r: r.fulfill(body=json.dumps(LABELS), content_type="application/json"))
            await ctx.route("**/model/meta.json", lambda r: r.fulfill(body='{"classes":1604}', content_type="application/json"))
            await ctx.route("**/photos/p1*", lambda r: r.fulfill(path=os.path.join(ASSETS, "photos", "3213.webp"), content_type="image/webp"))
            page = await ctx.new_page()
            await page.goto("http://127.0.0.1:8765/index.html")
            await page.wait_for_timeout(1500)
            if dark:
                await page.evaluate("openSpecies(2979)"); await page.wait_for_timeout(1500)
                await page.screenshot(path=f"{OUT}/screenshot-dark.png")
                break
            await page.screenshot(path=f"{OUT}/screenshot-species.png")
            await page.evaluate("openSpecies(3213)"); await page.wait_for_timeout(1500)
            await page.screenshot(path=f"{OUT}/screenshot-species-page.png")
            await page.evaluate("const s=document.getElementById('s-species'); s.scrollTop = document.getElementById('sd-map').offsetTop - 260")
            await page.wait_for_timeout(5000)
            await page.screenshot(path=f"{OUT}/screenshot-distribution.png")
            await page.evaluate("back(); showView('identify'); Android.takePhoto()"); await page.wait_for_timeout(1200)
            await page.evaluate("document.getElementById('id-area').scrollIntoView()"); await page.wait_for_timeout(500)
            await page.screenshot(path=f"{OUT}/screenshot-identify.png")
            await page.evaluate("showView('finds')"); await page.wait_for_timeout(5000)
            await page.screenshot(path=f"{OUT}/screenshot-finds.png")
            # Hitta hem on the aerial map: start by the lake, you a bit into the forest.
            await page.evaluate("""localStorage.setItem('startPos', JSON.stringify({lat:57.6905, lon:12.0330, t:Date.now()-3*3600e3}));
                localStorage.setItem('homeTarget','start'); localStorage.setItem('mapBase','flyg'); showView('home');
                onTrack({lat:57.6978, lon:12.0461, acc:6}); onHeading(20)""")
            await page.wait_for_timeout(5000)
            await page.screenshot(path=f"{OUT}/screenshot-home.png")
            await page.evaluate("localStorage.setItem('mapBase','karta')")
            # The key: a red cap with white flakes, a ring and white gills, under birch.
            await page.evaluate("session = null; showView('identify')"); await page.wait_for_timeout(300)
            await page.evaluate("openKey()"); await page.wait_for_timeout(1200)
            await page.evaluate("keyAns = {t:'G', sub:'m', hab:['bjork'], cap:'#c8281e', size:'100-150', sp:1, ri:1, gc:'#f4f1ea', gd:'t', at:'f'}; goStep(2)")
            await page.wait_for_timeout(500)
            await page.evaluate("document.getElementById('s-key').scrollTop = 0"); await page.wait_for_timeout(300)
            await page.screenshot(path=f"{OUT}/screenshot-key.png")
            await page.evaluate("goStep(99)"); await page.wait_for_timeout(1500)
            await page.screenshot(path=f"{OUT}/screenshot-key-results.png")
            await ctx.close()
        await b.close()


asyncio.run(main())
