// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Lang;
import Toybox.WatchUi;

// "My spots": the places from Lamell on the phone, nearest first.
module Spots {

    function open() {
        if (Store.spots.size() == 0) {
            Lists.open(WatchUi.loadResource(Rez.Strings.MySpots),
                [WatchUi.loadResource(Rez.Strings.NoSpots)], null, null, :none);
            return;
        }
        new SpotPicker().open();
    }
}

class SpotPicker {

    hidden var _order = [];

    function initialize() {
    }

    function open() {
        var spots = Store.spots;
        var n = spots.size();
        var dist = new [n];
        _order = new [n];
        for (var i = 0; i < n; i++) {
            _order[i] = i;
            var s = spots[i];
            var d = Geo.from(s[1], s[2]);
            dist[i] = (d == null) ? i : d;
        }
        // insertion sort by distance (or keep the phone's order without GPS)
        for (var i = 1; i < n; i++) {
            var k = _order[i];
            var j = i - 1;
            while (j >= 0 && dist[_order[j]] > dist[k]) {
                _order[j + 1] = _order[j];
                j--;
            }
            _order[j + 1] = k;
        }
        var labels = new [n];
        var subs = new [n];
        var hasFix = app().fix != null;
        for (var i = 0; i < n; i++) {
            var s = spots[_order[i]];
            labels[i] = s[0].toString();
            var sub = "";
            if (hasFix) {
                sub = Geo.format(dist[_order[i]]);
            }
            if (s.size() > 4 && s[4] != null && !s[4].toString().equals("")) {
                sub += (sub.equals("") ? "" : " · ") + s[4].toString();
            }
            subs[i] = sub;
        }
        Lists.open(WatchUi.loadResource(Rez.Strings.MySpots), labels, subs, self, :spot);
    }

    function onPicked(tag, index) {
        if (index < 0) {
            return;
        }
        var s = Store.spots[_order[index]];
        Nav.open(s[0].toString(), s[1], s[2]);
    }
}
