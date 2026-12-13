// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

module Geo {

    const R = 6371000.0;

    // Metres between two points in degrees.
    function distance(lat1, lon1, lat2, lon2) {
        var p1 = Math.toRadians(lat1.toDouble());
        var p2 = Math.toRadians(lat2.toDouble());
        var dp = p2 - p1;
        var dl = Math.toRadians(lon2.toDouble() - lon1.toDouble());
        var a = Math.sin(dp / 2) * Math.sin(dp / 2)
              + Math.cos(p1) * Math.cos(p2) * Math.sin(dl / 2) * Math.sin(dl / 2);
        return 2 * R * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    }

    // Direction from point 1 to point 2, radians clockwise from north.
    function bearing(lat1, lon1, lat2, lon2) {
        var p1 = Math.toRadians(lat1.toDouble());
        var p2 = Math.toRadians(lat2.toDouble());
        var dl = Math.toRadians(lon2.toDouble() - lon1.toDouble());
        var y = Math.sin(dl) * Math.cos(p2);
        var x = Math.cos(p1) * Math.sin(p2) - Math.sin(p1) * Math.cos(p2) * Math.cos(dl);
        return Math.atan2(y, x);
    }

    // "80 m", "450 m", "1,2 km", "14 km"
    function format(m) {
        if (m < 100) {
            return (Math.round(m / 5) * 5).toNumber().toString() + " m";
        }
        if (m < 1000) {
            return (Math.round(m / 10) * 10).toNumber().toString() + " m";
        }
        if (m < 10000) {
            var tenths = Math.round(m / 100).toNumber();
            return (tenths / 10).toString() + WatchUi.loadResource(Rez.Strings.DecimalSep)
                + (tenths % 10).toString() + " km";
        }
        return Math.round(m / 1000).toNumber().toString() + " km";
    }

    // Distance from the watch's position, or null without a fix.
    function from(lat, lon) {
        var f = app().fix;
        if (f == null) {
            return null;
        }
        return distance(f[0], f[1], lat, lon);
    }
}
