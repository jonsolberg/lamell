# Lamell

A field guide to Swedish mushrooms that works offline: 264 species with edibility, look-alikes, season and GBIF distribution maps, on-device image recognition, and a private log of your finds with GPS positions on an OpenStreetMap map. Only the maps need internet. The app is in Swedish, with a companion app for Garmin watches.

> **Lamell is an aid, not a guarantee.** Image recognition and descriptions can be wrong, and several deadly mushrooms look like edible ones. Never eat a mushroom you have not identified with certainty yourself. Suspected poisoning in Sweden: call 112 and ask for Giftinformation (non-urgent: 010-456 67 00).

<p align="center">
  <img src="docs/screenshot-species.png" width="200" alt="Lamell species list">
  <img src="docs/screenshot-species-page.png" width="200" alt="Lamell species page for the chanterelle">
  <img src="docs/screenshot-distribution.png" width="200" alt="Distribution map from GBIF on a species page">
  <br>
  <img src="docs/screenshot-identify.png" width="200" alt="Lamell image recognition suggestions">
  <img src="docs/screenshot-finds.png" width="200" alt="Your finds on an OpenStreetMap map">
  <img src="docs/screenshot-home.png" width="200" alt="Hitta hem: arrow and distance back to the start, on an aerial photo">
  <br>
  <img src="docs/screenshot-key.png" width="200" alt="Describing a mushroom in the key">
  <img src="docs/screenshot-key-results.png" width="200" alt="Suggestions from the key">
  <img src="docs/screenshot-dark.png" width="200" alt="Lamell in dark mode, death cap page">
</p>

- **Species (Arter):** 264 Swedish mushrooms, 136 of them edible, with photos, edibility, look-alikes, season, red-list status and a GBIF distribution map. Search, filter and sort; every species links to Artfakta and GBIF.
- **Identify (Identifiera):** photo recognition on the phone (2,829 species) – add several photos and Lamell combines them; species out of season weigh a little less.
- **Describe the mushroom (Beskriv svampen):** a step-by-step key (shape, habitat, cap, underside, stem …) with a picture of the mushroom drawn from your answers. Works on its own or together with the photos, and covers about 860 species.
- **Finds (Fynd):** save your finds with GPS, photos and notes, see them on a map (map, aerial photo or terrain, full screen), find your way back to the start or home, share a find with photo and map link, or export everything as GPX or CSV.
- **Help (Hjälp):** what to do on suspected poisoning, with 112, the Poisons Information Centre and 1177.
- **Books (Böcker):** Swedish field guides, sources and societies.
- No account, no ads, no tracking. Everything stays on your phone (and your own Garmin watch); only maps and the optional update check go online.

## Download

**[Download the latest APK](https://github.com/jonsolberg/lamell/releases/latest/download/Lamell.apk)** · [all releases](https://github.com/jonsolberg/lamell/releases)

To install the APK, allow your browser or file manager to *install unknown apps* when Android asks.

## Lamell for Garmin

A companion watch app for Garmin watches (fenix, epix, Forerunner, Venu, Instinct …), in `garmin/`:

<p align="center">
  <img src="docs/garmin-home.png" width="160" alt="Lamell for Garmin start screen">
  <img src="docs/garmin-arrow.png" width="160" alt="Arrow and distance to a spot">
  <img src="docs/garmin-map.png" width="160" alt="Spots on the watch map">
  <br>
  <img src="docs/garmin-spots.png" width="160" alt="My spots, nearest first">
  <img src="docs/garmin-species.png" width="160" alt="Picking the species after marking a find">
  <img src="docs/garmin-season.png" width="160" alt="Species in season now">
  <img src="docs/garmin-start.png" width="160" alt="Arrow back to the start point">
  <br>
  <img src="docs/garmin-trip.png" width="160" alt="Recording a trip">
  <img src="docs/garmin-reminder.png" width="160" alt="Spot reminder in the menu">
</p>

- **Mark find:** one press saves the position; pick the species afterwards (no edibility on the watch).
- **My spots:** your finds from the phone, nearest first, with an arrow and distance – and on the watch's map where it has maps.
- **Back to start:** the first good GPS fix is saved as the start point, with an arrow back to it.
- **In season now:** the species in season this month.
- **Record trip:** saves the trip as a hike in Garmin Connect, with the number of finds.
- **Spot reminder:** buzzes when you come within 100 m of a spot you found in this season (while the app is open).

Finds from the watch show up in Lamell when the app is open on the phone; the phone sends your spots and most found species back. Everything goes directly between phone and watch through Garmin Connect.

Get it from the [Connect IQ Store](https://apps.garmin.com/apps/a2a65977-61ce-4b84-b74c-97d8dbea0b26).

## How it works

The interface is a single page (`app/src/main/assets/index.html`) in a WebView. Native code (`MainActivity.java`) provides the camera, gallery, GPS and file storage. `Classifier.java` runs the image model with [ONNX Runtime](https://onnxruntime.ai/), and `Watch.java` talks to the watch app (`garmin/`, Monkey C) through the Connect IQ Mobile SDK.

The photos are openly licensed photos from Wikimedia Commons (see Credits).

The species facts are in `app/src/main/assets/data/species.json`. The numeric species ids are the Swedish taxon ids (Dyntaxa), so the links to Artfakta point to the right pages. `scripts/fetch_gbif.py` (run by the *GBIF keys* workflow) looks up every species in the GBIF backbone taxonomy and writes `data/gbif.json`, used for the GBIF links and distribution maps.

The descriptions for the key are in `app/src/main/assets/data/traits.json`, built by `scripts/build_traits.py` from Daniel Persson's [fungi machine learning dataset](https://github.com/bolddp/fungi-machinelearning-dataset) (about 800 Swedish species with up to 35 attributes each). The script links the dataset to Lamell's list by scientific name and older synonyms; the 63 Lamell species the dataset lacks get hand-written basics (shape, colours, size, ring, milk, smell and taste). The key scores every species with a simple naive Bayes model: each answer gives a likelihood (colours are compared in CIELAB space along the species' colour range), and the image recognition, if there is any, adds its probability.

The image model is the [FungiTastic](https://github.com/BohemianVRA/FungiTastic) EfficientNetV2-B3 classifier ([`BVRA/tf_efficientnetv2_b3.in1k_ft_fungitastic_384`](https://huggingface.co/BVRA/tf_efficientnetv2_b3.in1k_ft_fungitastic_384)), trained on the Atlas of Danish Fungi up to 2023. It recognises 2,829 species, most of which also grow in Sweden. The model is not kept in this repository. `scripts/build_model.py` downloads it, converts it to ONNX, writes the class labels from the dataset metadata and tests it on photos from Wikimedia Commons, so a wrong label order fails the build. `scripts/check_labels.py` reports which of Lamell's species the model can recognise; older scientific names are matched through `data/synonyms.json`.

## Building

Push to GitHub. The workflow builds the model (cached after the first run) and the APK, and publishes `Lamell.apk` on the `apk` branch and as a release.

To build locally, run `pip install -r scripts/requirements.txt` and `python scripts/build_model.py`, then open the folder in Android Studio and choose *Build → Build APK(s)*. Without the model the app still works, but without image recognition.

The *Garmin* workflow builds the watch app (`Lamell-fenix7.prg` and `Lamell.iq` for the Connect IQ Store) and adds them to the release. It needs the secrets `GARMIN_USERNAME`, `GARMIN_PASSWORD` and `CIQ_DEVELOPER_KEY_B64`.

Release builds are signed with the key in the repository secrets `SIGNING_KEYSTORE_B64`, `SIGNING_STORE_PASSWORD`, `SIGNING_KEY_ALIAS` and `SIGNING_KEY_PASSWORD`; without them the APK is debug-signed.

## Credits

- Image recognition: FungiTastic by Lukáš Picek, Klára Janoušková, Milan Šulc and Jiří Matas (*FungiTastic: A multi-modal dataset and benchmark for image categorization*, 2024), built on the Atlas of Danish Fungi. The model weights are licensed under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/) and may not be used commercially. They are not covered by the GPL licence below.
- Photos: [Wikimedia Commons](https://commons.wikimedia.org/) photographers, under CC0, public domain, CC BY or CC BY-SA. The photographer and licence are shown under every photo in the app and listed in `app/src/main/assets/data/photos.json`; `scripts/fetch_photos.py` picks them (the species' image on Wikidata, otherwise its Commons category).
- Descriptions for the key: [fungi-machinelearning-dataset](https://github.com/bolddp/fungi-machinelearning-dataset) by Daniel Persson (MIT licence, copy in `app/src/main/assets/data/traits-LICENSE.txt`), compiled from *Svampar i skog och mark* (Bo Nylén) and *Svampar – en fälthandbok* (Svengunnar Ryman and Ingmar Holmåsen). Thank you!
- Taxon ids and red-list categories: [Artfakta](https://artfakta.se/), SLU Artdatabanken.
- Maps: map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors (ODbL); aerial photos from Esri, terrain from [OpenTopoMap](https://opentopomap.org) (CC-BY-SA), trail and cycle map from [CyclOSM](https://www.cyclosm.org), humanitarian style from [HOT](https://www.hotosm.org/); occurrence maps from [GBIF](https://www.gbif.org/), shown with [Leaflet](https://leafletjs.com/) (BSD 2-Clause). When you look at a map, the tiles for that area are fetched from the chosen map source and GBIF; your finds, photos and notes never leave your phone and watch.
- [ONNX Runtime](https://onnxruntime.ai/) (MIT), [AndroidX](https://developer.android.com/jetpack/androidx) (Apache 2.0) and the [Connect IQ Mobile SDK](https://github.com/garmin/connectiq-android-sdk) (Garmin SDK licence).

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
