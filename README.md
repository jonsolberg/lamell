# Lamell

An offline field guide to Swedish mushrooms for Android, in Swedish, with a companion app for Garmin watches.

> **Lamell is an aid, not a guarantee.** Never eat a mushroom you have not identified with certainty yourself. Suspected poisoning in Sweden: call 112 and ask for Giftinformation (non-urgent: 010-456 67 00).

<p align="center">
  <img src="docs/screenshot-species.png" width="200" alt="Species list">
  <img src="docs/screenshot-species-page.png" width="200" alt="Species page for the chanterelle">
  <img src="docs/screenshot-identify.png" width="200" alt="Image recognition suggestions">
  <br>
  <img src="docs/screenshot-key.png" width="200" alt="Describing a mushroom step by step">
  <img src="docs/screenshot-finds.png" width="200" alt="Your finds on a map">
  <img src="docs/screenshot-home.png" width="200" alt="Arrow and distance back to the start">
</p>

- **Species:** 264 Swedish mushrooms (136 edible) with photos, look-alikes, season, red-list status and a GBIF distribution map.
- **Identify:** on-device photo recognition (2,829 species), or a step-by-step key that draws the mushroom from your answers – or both together.
- **Finds:** your finds with GPS, photos and notes on a map (map, aerial photo or terrain), a way back to your start or home, sharing and GPX/CSV export.
- **Help:** what to do on suspected poisoning, plus Swedish field guides.
- No account, no ads, no tracking. Only the maps need internet.

**[Download the latest APK](https://github.com/jonsolberg/lamell/releases/latest/download/Lamell.apk)** · [all releases](https://github.com/jonsolberg/lamell/releases). Allow *install unknown apps* when Android asks.

## Lamell for Garmin

<p align="center">
  <img src="docs/garmin-home.png" width="150" alt="Start screen">
  <img src="docs/garmin-arrow.png" width="150" alt="Arrow and distance to a spot">
  <img src="docs/garmin-map.png" width="150" alt="Spots on the watch map">
</p>

Mark finds with one press, get an arrow back to your spots and your start point, see what is in season and record the trip. Finds and spots sync with the phone through Garmin Connect. Get it from the [Connect IQ Store](https://apps.garmin.com/apps/a2a65977-61ce-4b84-b74c-97d8dbea0b26).

## How it works

The interface is a single page in a WebView (`app/src/main/assets/index.html`); `MainActivity.java` adds camera, GPS and storage, `Classifier.java` runs the image model with ONNX Runtime and `Watch.java` talks to the watch app in `garmin/`.

- **Species data:** `data/species.json`, keyed by Dyntaxa taxon ids. `scripts/fetch_gbif.py` adds GBIF keys and `scripts/fetch_photos.py` picks openly licensed photos from Wikimedia Commons.
- **Key:** `data/traits.json`, built by `scripts/build_traits.py` from Daniel Persson's [fungi-machinelearning-dataset](https://github.com/bolddp/fungi-machinelearning-dataset), scored with a simple naive Bayes model.
- **Image model:** [FungiTastic](https://github.com/BohemianVRA/FungiTastic) EfficientNetV2-B3. `scripts/build_model.py` downloads it, converts it to ONNX and tests it on Commons photos during the build.

## Building

Pushing to GitHub builds the model, the APK and the watch app, and publishes a release. Locally: `pip install -r scripts/requirements.txt`, `python scripts/build_model.py`, then *Build → Build APK(s)* in Android Studio. Signing and Garmin builds use repository secrets (`SIGNING_*`, `GARMIN_*`, `CIQ_DEVELOPER_KEY_B64`).

## Credits

- Image recognition: FungiTastic by Lukáš Picek, Klára Janoušková, Milan Šulc and Jiří Matas (2024). Model weights under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/), not covered by the GPL.
- Photos: [Wikimedia Commons](https://commons.wikimedia.org/) photographers (CC0, CC BY, CC BY-SA), credited under every photo.
- Key descriptions: [fungi-machinelearning-dataset](https://github.com/bolddp/fungi-machinelearning-dataset) by Daniel Persson (MIT). Thank you!
- Taxon ids and red list: [Artfakta](https://artfakta.se/), SLU Artdatabanken.
- Maps: © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors (ODbL), Esri, [OpenTopoMap](https://opentopomap.org) (CC-BY-SA), [CyclOSM](https://www.cyclosm.org) and [HOT](https://www.hotosm.org/); occurrences from [GBIF](https://www.gbif.org/); [Leaflet](https://leafletjs.com/) (BSD-2).
- [ONNX Runtime](https://onnxruntime.ai/) (MIT), [AndroidX](https://developer.android.com/jetpack/androidx) (Apache 2.0), [Connect IQ Mobile SDK](https://github.com/garmin/connectiq-android-sdk).

## Support

Lamell is free, open source and has no ads. If you find it useful, you can
[support me on Ko-fi](https://ko-fi.com/jonsolberg) ❤️

[![Support me on Ko-fi](https://img.shields.io/badge/Ko--fi-support%20me-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/jonsolberg)

## License

Copyright © 2026 Jon Solberg

This program is free software: you can redistribute it and/or modify it under the terms of the
GNU General Public License as published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without
even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
[GNU General Public License](LICENSE) for more details.

Additional permission under GNU GPL version 3 section 7: if you modify this program, or any covered
work, by linking or combining it with the Garmin Connect IQ Mobile SDK (or a modified version of that
library), containing parts covered by the terms of the Connect IQ SDK license, the licensors of this
program grant you additional permission to convey the resulting work.
