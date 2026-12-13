// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Timer;
import Toybox.WatchUi;

// Start screen: GPS state, distance to the start point, spots and finds
// waiting for the phone. START (or MENU / tap) opens the menu.
class HomeView extends WatchUi.View {

    hidden var _timer = null;

    function initialize() {
        View.initialize();
    }

    function onShow() {
        _timer = new Timer.Timer();
        _timer.start(method(:tick), 2000, true);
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

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var a = app();
        dc.setColor(Theme.bg, Theme.bg);
        dc.clear();

        // five lines; pushed down below the sub-screen where there is one
        var t = Theme.top(h);
        var ys = [0.17, 0.32, 0.5, 0.67, 0.83];
        if (t > 0) {
            var step = (0.9 - t) / 5;
            for (var i = 0; i < 5; i++) {
                ys[i] = t + step * (i + 0.5);
            }
        }

        var big = [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY];
        var small = [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
        Theme.fitText(dc, h * ys[0], WatchUi.loadResource(Rez.Strings.AppName), (t > 0) ? small : big, Theme.accent);

        var gps;
        if (a.fix == null) {
            gps = WatchUi.loadResource(Rez.Strings.Searching);
        } else if (a.quality >= Position.QUALITY_USABLE) {
            gps = WatchUi.loadResource(Rez.Strings.GpsOk);
        } else {
            gps = WatchUi.loadResource(Rez.Strings.GpsWeak);
        }
        var gpsColor = Theme.dim;
        if (Trip.active()) {
            // a trip is recording: time, distance and finds instead of the GPS state
            gps = (Trip.recording() ? "" : "|| ") + Trip.summary() + " · " + Trip.finds.toString()
                + " " + WatchUi.loadResource(Rez.Strings.FindsUnit);
            gpsColor = Theme.accent;
        }
        Theme.fitText(dc, h * ys[1], gps, small, gpsColor);

        // distance back to the start
        var s = Store.start;
        var startText = WatchUi.loadResource(Rez.Strings.Start) + "  ";
        if (s == null) {
            startText += WatchUi.loadResource(Rez.Strings.NotSet);
        } else {
            var d = Geo.from(s[0], s[1]);
            startText += (d == null) ? "–" : Geo.format(d);
        }
        Theme.fitText(dc, h * ys[2], startText, big, Theme.fg);

        var line = WatchUi.loadResource(Rez.Strings.Spots) + ": " + Store.spots.size().toString();
        if (Store.pending.size() > 0) {
            line += " · " + Store.pending.size().toString() + " " + WatchUi.loadResource(Rez.Strings.ToSync);
        }
        Theme.fitText(dc, h * ys[3], line, small, Theme.green);

        // a spot reminder from the last two minutes, else the button hint
        var near = Nearby.recent();
        var hint = WatchUi.loadResource(Rez.Strings.StartHint);
        var hintColor = Theme.dim;
        if (near != null) {
            hint = WatchUi.loadResource(Rez.Strings.Near) + " " + near[0];
            hintColor = Theme.green;
        }
        Theme.fitText(dc, h * ys[4], hint, small, hintColor);
    }
}

class HomeDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() {
        MainMenu.open();
        return true;
    }

    function onMenu() {
        MainMenu.open();
        return true;
    }

    // Leaving while a trip records: save it, throw it away or keep going.
    function onBack() {
        if (Trip.active()) {
            TripEnd.open(true);
            return true;
        }
        return false;
    }
}
