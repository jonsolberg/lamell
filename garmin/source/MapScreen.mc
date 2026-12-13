// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Lang;
import Toybox.Position;
import Toybox.System;
import Toybox.WatchUi;

// The watch's own map with the spots as markers. Only on watches with
// WatchUi.MapView; everything here is checked with "has" first.
module MapScreen {

    // focus: [name, lat, lon] to centre on, or null for all nearby spots.
    function open(focus) {
        if (!(WatchUi has :MapView)) {
            return;
        }
        var view = new WatchUi.MapView();
        var f = app().fix;

        var markers = [];
        var minLat = 90.0;
        var maxLat = -90.0;
        var minLon = 180.0;
        var maxLon = -180.0;

        var spots = Store.spots;
        for (var i = 0; i < spots.size() && markers.size() < 60; i++) {
            var s = spots[i];
            var lat = s[1].toDouble();
            var lon = s[2].toDouble();
            // without a focus, show the spots within 3 km (all of them without GPS)
            var inView = (focus == null) &&
                (f == null || Geo.distance(f[0], f[1], lat, lon) < 3000);
            var m = new WatchUi.MapMarker(loc(lat, lon));
            m.setLabel(s[0].toString());
            markers.add(m);
            if (inView) {
                if (lat < minLat) { minLat = lat; }
                if (lat > maxLat) { maxLat = lat; }
                if (lon < minLon) { minLon = lon; }
                if (lon > maxLon) { maxLon = lon; }
            }
        }
        if (focus != null) {
            var fl = focus[1].toDouble();
            var fo = focus[2].toDouble();
            minLat = fl; maxLat = fl; minLon = fo; maxLon = fo;
        }
        if (f != null) {
            if (f[0] < minLat) { minLat = f[0]; }
            if (f[0] > maxLat) { maxLat = f[0]; }
            if (f[1] < minLon) { minLon = f[1]; }
            if (f[1] > maxLon) { maxLon = f[1]; }
        }
        if (minLat > maxLat) {
            // nothing to show
            return;
        }
        // margin, and at least a few hundred metres across
        var padLat = (maxLat - minLat) * 0.2 + 0.002;
        var padLon = (maxLon - minLon) * 0.2 + 0.004;

        view.setMapMode(WatchUi.MAP_MODE_PREVIEW);
        view.setMapVisibleArea(loc(maxLat + padLat, minLon - padLon), loc(minLat - padLat, maxLon + padLon));
        var ds = System.getDeviceSettings();
        view.setScreenVisibleArea(0, 0, ds.screenWidth, ds.screenHeight);
        if (markers.size() > 0) {
            view.setMapMarker(markers);
        }
        WatchUi.pushView(view, new MapScreenDelegate(view), WatchUi.SLIDE_UP);
    }

    function loc(lat, lon) {
        return new Position.Location({ :latitude => lat, :longitude => lon, :format => :degrees });
    }
}

// START switches between the still map and panning/zooming; BACK closes.
class MapScreenDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() {
        if (_view.getMapMode() == WatchUi.MAP_MODE_BROWSE) {
            _view.setMapMode(WatchUi.MAP_MODE_PREVIEW);
        } else {
            _view.setMapMode(WatchUi.MAP_MODE_BROWSE);
        }
        return true;
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
