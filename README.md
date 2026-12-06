# Lamell (Android)

A field guide to Swedish mushrooms that works offline: 250 species with edibility, look-alikes, season and GBIF distribution maps, on-device image recognition, and a private log of your finds with GPS positions on an OpenStreetMap map. Only the maps need internet. The app is in Swedish.

> **Lamell is an aid, not a guarantee.** Image recognition and descriptions can be wrong, and several deadly mushrooms look like edible ones. Never eat a mushroom you have not identified with certainty yourself. Suspected poisoning in Sweden: call 112 and ask for Giftinformation (non-urgent: 010-456 67 00).

<p align="center">
  <img src="docs/screenshot-species.png" width="200" alt="Lamell species list">
  <img src="docs/screenshot-species-page.png" width="200" alt="Lamell species page for the chanterelle">
  <img src="docs/screenshot-distribution.png" width="200" alt="Distribution map from GBIF on a species page">
  <br>
  <img src="docs/screenshot-identify.png" width="200" alt="Lamell image recognition suggestions">
  <img src="docs/screenshot-finds.png" width="200" alt="Your finds on an OpenStreetMap map">
  <img src="docs/screenshot-dark.png" width="200" alt="Lamell in dark mode, death cap page">
  <br>
  <img src="docs/screenshot-key.png" width="200" alt="Describing a mushroom in the key">
  <img src="docs/screenshot-key-results.png" width="200" alt="Suggestions from the key">
</p>

- **Species (Arter):** 250 Swedish mushrooms, 243 of them with an openly licensed photo – edible, inedible, poisonous and deadly – with key features, habitat, a season calendar, notes, look-alikes (tap to compare), taste rating, red-list status (Rödlistan 2025) and a distribution map of reported finds from [GBIF](https://www.gbif.org/), centred on where you are. Pinch to zoom and drag with two fingers to move the maps, so one finger still scrolls the page. Search by Swedish or scientific name; filter by edibility, family, "in season now" or red-listed; sort by name, scientific name, taste rating, edibility, season start, red-list category or family. Every species links to its page on Artfakta (SLU Artdatabanken) and GBIF.
- **Identify (Identifiera):** take a photo or pick one from the gallery (or share one to Lamell from another app). A neural network running on the phone suggests the most likely species. Add photos of the cap, the underside and the stem base, and Lamell combines them. Deadly and poisonous candidates are flagged, and so are uncertain results.
- **Describe the mushroom (Beskriv svampen):** a key for when a photo is not enough. Answer what you can see – shape (gills, pores, teeth, ridges, bracket, coral, morel …), where it grows and near which trees, colour of the cap, underside, stem, milk and spore print, cap size, scales, ring, smell and taste – and the suggestions update after every answer. The key goes step by step – shape, where it grows, cap, underside, stem, other features and finally the suggestions – and a picture of the mushroom stays at the top the whole time. It is drawn from your answers, seen from slightly below so the gills, pores, teeth or ridges show: the cap gets its colour, size, spots or scales, the stem its thickness and ring, milk drips from the gills, and the ground and trees behind follow where it grows. The part you just changed flashes briefly. If you have taken photos, Lamell weighs the description together with the image recognition, both in the key and on the photo results. Each species appears once, and each suggestion shows which of your answers it does not fit; tap it to open its page – for species outside Lamell's list, a page with their characteristics and links to Artfakta and GBIF. The key covers about 860 Swedish species, including the 250 in Lamell's list.
- **Finds (Fynd):** save where you found mushrooms, with date, GPS position and accuracy, place name, amount, notes and photos. See all your finds on an OpenStreetMap map, sort them by date, species or place, open a find in your map app, share its place as a map link (Google Maps and OpenStreetMap) through Android's share sheet, share the whole find with its photo, or export all finds as GPX (map apps) or CSV (spreadsheets). Everything stays on the phone.
- **Books (Böcker):** Swedish field guides with links to Libris (the Swedish libraries' joint catalogue), official sources (Giftinformationscentralen, Artfakta, Nationalnyckeln, Artportalen, 1177) and emergency numbers.
- **About (Om):** version, photo and model credits, licence, Support me, and settings (automatic, light or dark theme).
- No account, no ads, no tracking. The app goes online only for the optional daily check for new versions on GitHub (which you can turn off at first start) and for map tiles from OpenStreetMap and GBIF when you look at a map. Links open in your browser.

## Download

**[Download the latest APK](https://github.com/jonsolberg/lamell/releases/latest/download/Lamell.apk)** · [all releases](https://github.com/jonsolberg/lamell/releases)

To install the APK, allow your browser or file manager to *install unknown apps* when Android asks.

## How it works

The interface is a single page (`app/src/main/assets/index.html`) in a WebView. Native code (`MainActivity.java`) provides the camera, gallery, GPS and file storage. `Classifier.java` runs the image model with [ONNX Runtime](https://onnxruntime.ai/).

The photos are openly licensed photos from Wikimedia Commons (see Credits).

The species facts are in `app/src/main/assets/data/species.json`. The numeric species ids are the Swedish taxon ids (Dyntaxa), so the links to Artfakta point to the right pages. `scripts/fetch_gbif.py` (run by the *GBIF keys* workflow) looks up every species in the GBIF backbone taxonomy and writes `data/gbif.json`, used for the GBIF links and distribution maps.

The descriptions for the key are in `app/src/main/assets/data/traits.json`, built by `scripts/build_traits.py` from Daniel Persson's [fungi machine learning dataset](https://github.com/bolddp/fungi-machinelearning-dataset) (about 800 Swedish species with up to 35 attributes each). The script links the dataset to Lamell's list by scientific name and older synonyms; the 63 Lamell species the dataset lacks get hand-written basics (shape, colours, size, ring, milk, smell and taste). The key scores every species with a simple naive Bayes model: each answer gives a likelihood (colours are compared in CIELAB space along the species' colour range), and the image recognition, if there is any, adds its probability.

The image model is the [Danish Fungi 2020](https://github.com/BohemianVRA/DanishFungiDataset) EfficientNet-B3 classifier ([`BVRA/tf_efficientnet_b3.in1k_ft_df20_384`](https://huggingface.co/BVRA/tf_efficientnet_b3.in1k_ft_df20_384)). It recognises 1,604 species found in Denmark, most of which also grow in Sweden. The model is not kept in this repository. `scripts/build_model.py` downloads it, converts it to ONNX, writes the class labels from the dataset metadata and tests it on photos from Wikimedia Commons, so a wrong label order fails the build. `scripts/check_labels.py` reports which of Lamell's 250 species the model can recognise; older scientific names are matched through `data/synonyms.json`.

## Building

Push to GitHub. The workflow builds the model (cached after the first run) and the APK, and publishes `Lamell.apk` on the `apk` branch and as a release.

To build locally, run `pip install -r scripts/requirements.txt` and `python scripts/build_model.py`, then open the folder in Android Studio and choose *Build → Build APK(s)*. Without the model the app still works, but without image recognition.

Release builds are signed with the key in the repository secrets `SIGNING_KEYSTORE_B64`, `SIGNING_STORE_PASSWORD`, `SIGNING_KEY_ALIAS` and `SIGNING_KEY_PASSWORD`; without them the APK is debug-signed.

## Credits

- Image recognition: Danish Fungi 2020 by Lukáš Picek, Milan Šulc, Jiří Matas et al. (*Danish Fungi 2020 – Not Just Another Image Recognition Dataset*, WACV 2022). The model weights are licensed under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/) and may not be used commercially. They are not covered by the GPL licence below.
- Photos: [Wikimedia Commons](https://commons.wikimedia.org/) photographers, under CC0, public domain, CC BY or CC BY-SA. The photographer and licence are shown under every photo in the app and listed in `app/src/main/assets/data/photos.json`; `scripts/fetch_photos.py` picks them (the species' image on Wikidata, otherwise its Commons category).
- Descriptions for the key: [fungi-machinelearning-dataset](https://github.com/bolddp/fungi-machinelearning-dataset) by Daniel Persson (MIT licence, copy in `app/src/main/assets/data/traits-LICENSE.txt`), compiled from *Svampar i skog och mark* (Bo Nylén) and *Svampar – en fälthandbok* (Svengunnar Ryman and Ingmar Holmåsen). Thank you!
- Taxon ids and red-list categories: [Artfakta](https://artfakta.se/), SLU Artdatabanken.
- Maps: map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors (ODbL), occurrence maps from [GBIF](https://www.gbif.org/), shown with [Leaflet](https://leafletjs.com/) (BSD 2-Clause). When you look at a map, the tiles for that area are fetched from OpenStreetMap and GBIF; your finds, photos and notes never leave the phone.
- [ONNX Runtime](https://onnxruntime.ai/) (MIT) and [AndroidX](https://developer.android.com/jetpack/androidx) (Apache 2.0).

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
