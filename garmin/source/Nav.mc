// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.Timer;
import Toybox.WatchUi;

module Nav {
    function open(name, lat, lon) {
        var v = new NavView(name, lat, lon);
        WatchUi.pushView(v, new NavDelegate(v), WatchUi.SLIDE_LEFT);
    }
}

// An arrow to a spot (or the start point) and the distance. The arrow
// follows the compass; without a heading it is drawn north-up with an N.
class NavView extends WatchUi.View {

    var name;
    var lat;
    var lon;
    hidden var _timer = null;
    hidden var _arrived = false;

    const ARRIVED_M = 20;

    function initialize(name_, lat_, lon_) {
        View.initialize();
        name = name_;
        lat = lat_;
        lon = lon_;
    }

    function onShow() {
        _timer = new Timer.Timer();
        _timer.start(method(:tick), 500, true);
    }

    function onHide() {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    function tick() as Void {
        WatchUi.requestUpdate();
    }

    hidden function heading() {
        var si = Sensor.getInfo();
        if (si != null && (si has :heading) && si.heading != null) {
            return si.heading;
        }
        var pi = Position.getInfo();
        if (pi != null && pi.heading != null && pi.speed != null && pi.speed > 0.7) {
            return pi.heading;
        }
        return null;
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Theme.bg, Theme.bg);
        dc.clear();

        var t = Theme.top(h);
        dc.setColor(Theme.accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (t > 0) ? h * (t + 0.04) : h * 0.14, Graphics.FONT_XTINY, name,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var f = app().fix;
        if (f == null) {
            dc.setColor(Theme.dim, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h / 2, Graphics.FONT_SMALL, WatchUi.loadResource(Rez.Strings.Searching),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var d = Geo.distance(f[0], f[1], lat, lon);
        var b = Geo.bearing(f[0], f[1], lat, lon);
        var hd = heading();
        var angle = (hd == null) ? b : b - hd;

        var cx = w / 2;
        var cy = (t > 0) ? h * (t + 0.79) / 2 : h * 0.46;
        var r = (t > 0) ? h * (0.79 - t) * 0.38 : h * 0.2;
        if (d > ARRIVED_M) {
            drawArrow(dc, cx, cy, r, angle);
            _arrived = false;
        } else {
            dc.setColor(Theme.green, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy, r * 0.45);
            if (!_arrived) {
                _arrived = true;
                Marker.buzz();
            }
        }
        if (hd == null) {
            // north-up: mark north on the edge
            dc.setColor(Theme.dim, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, cy - r - h * 0.07, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.North),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        dc.setColor(Theme.fg, Graphics.COLOR_TRANSPARENT);
        var text = (d > ARRIVED_M) ? Geo.format(d) : WatchUi.loadResource(Rez.Strings.Arrived);
        dc.drawText(w / 2, h * 0.79, Graphics.FONT_MEDIUM, text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Arrow pointing up at angle 0, turned clockwise by angle (radians).
    hidden function drawArrow(dc, cx, cy, r, angle) {
        var pts = [[0, -r], [r * 0.6, r * 0.7], [0, r * 0.35], [-r * 0.6, r * 0.7]];
        var c = Math.cos(angle);
        var s = Math.sin(angle);
        var poly = new [4];
        for (var i = 0; i < 4; i++) {
            var x = pts[i][0];
            var y = pts[i][1];
            poly[i] = [cx + x * c - y * s, cy + x * s + y * c];
        }
        dc.setColor(Theme.accent, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(poly);
    }
}

class NavDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    // START shows the spot on the map, where the watch has maps.
    function onSelect() {
        if (WatchUi has :MapView) {
            MapScreen.open([_view.name, _view.lat, _view.lon]);
        }
        return true;
    }
}
