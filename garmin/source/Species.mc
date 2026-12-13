// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Species names and seasons, bundled from the phone app's species list
// (resources/jsondata/species.json, rows [id, name, first month, last month]).
// Loaded only while a list is open, to save memory.
module Species {

    function month() {
        return Gregorian.info(Time.now(), Time.FORMAT_SHORT).month;
    }

    // Rows in season this month, sorted by name.
    function inSeason() {
        var rows = WatchUi.loadResource(Rez.JsonData.Species) as Lang.Array;
        var m = month();
        var out = [];
        for (var i = 0; i < rows.size(); i++) {
            var r = rows[i];
            var a = r[2];
            var b = r[3];
            var ok = (a <= b) ? (m >= a && m <= b) : (m >= a || m <= b);
            if (ok) {
                out.add(r);
            }
        }
        return out;
    }
}
