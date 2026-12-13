// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Attention;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// Spot reminder: buzzes once when you come within RADIUS of a saved spot
// whose find was made this month, last month or next month. Works while the
// app is open (Connect IQ apps cannot watch the position in the background).
module Nearby {

    const RADIUS = 100;
    var on = true;
    var hit = null;          // [name, metres] of the last reminder
    var hitTime = 0;
    hidden var _done = [];   // spots already reminded about in this run

    function check(fix) {
        if (!on || fix == null) {
            return;
        }
        var m = Species.month();
        var spots = Store.spots;
        for (var i = 0; i < spots.size(); i++) {
            var s = spots[i];
            if (s.size() < 4 || !inSeason(s[3], m)) {
                continue;
            }
            var d = Geo.distance(fix[0], fix[1], s[1], s[2]);
            if (d > RADIUS) {
                continue;
            }
            var key = s[0].toString() + s[1].toString() + s[2].toString();
            if (seen(key)) {
                continue;
            }
            _done.add(key);
            hit = [s[0].toString(), d];
            hitTime = Time.now().value();
            if (Attention has :vibrate) {
                Attention.vibrate([new Attention.VibeProfile(70, 300), new Attention.VibeProfile(0, 200),
                    new Attention.VibeProfile(70, 300)]);
            }
            if (WatchUi has :showToast) {
                WatchUi.showToast(s[0].toString() + " " + Geo.format(d), null);
            }
            WatchUi.requestUpdate();
            return;
        }
    }

    // Within one month of the month the find was made (0 = unknown: always).
    function inSeason(findMonth, now) {
        if (findMonth == null || findMonth == 0) {
            return true;
        }
        var diff = (now - findMonth + 12) % 12;
        return diff <= 1 || diff >= 11;
    }

    function seen(key) {
        for (var i = 0; i < _done.size(); i++) {
            if (_done[i].equals(key)) {
                return true;
            }
        }
        return false;
    }

    // The reminder to show on the start screen, for two minutes.
    function recent() {
        if (hit != null && Time.now().value() - hitTime < 120) {
            return hit;
        }
        return null;
    }
}
