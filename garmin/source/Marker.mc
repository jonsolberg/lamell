// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

// Marking a find: save the position, buzz, then ask which species.
module Marker {

    function start() {
        var f = app().goodFix();
        if (f != null) {
            save(f);
        } else {
            var v = new WaitGpsView();
            WatchUi.pushView(v, new WaitGpsDelegate(v), WatchUi.SLIDE_UP);
        }
    }

    function save(f) {
        var now = Time.now().value();
        var id = "w" + now.toString();
        Store.pending.add([id, now, f[0], f[1], 0]);
        Store.save();
        Trip.addFind();
        buzz();
        new SpeciesPicker(id).open();
    }

    function buzz() {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(80, 250)]);
        }
    }
}

// Asks which species the find is: unknown, the user's favourites from the
// phone, then everything in season.
class SpeciesPicker {

    hidden var _findId;
    hidden var _ids = [];

    function initialize(findId) {
        _findId = findId;
    }

    function open() {
        var names = [WatchUi.loadResource(Rez.Strings.Unknown)];
        _ids = [0];
        for (var i = 0; i < Store.fav.size(); i++) {
            var f = Store.fav[i];
            if (f instanceof Lang.Array && f.size() >= 2) {
                _ids.add(f[0]);
                names.add(f[1].toString());
            }
        }
        var rows = Species.inSeason();
        for (var i = 0; i < rows.size(); i++) {
            if (!known(rows[i][0])) {
                _ids.add(rows[i][0]);
                names.add(rows[i][1]);
            }
        }
        Lists.open(WatchUi.loadResource(Rez.Strings.WhichSpecies), names, null, self, :species);
    }

    hidden function known(id) {
        for (var i = 0; i < _ids.size(); i++) {
            if (_ids[i] == id) {
                return true;
            }
        }
        return false;
    }

    function onPicked(tag, index) {
        if (index > 0) {
            for (var i = 0; i < Store.pending.size(); i++) {
                var p = Store.pending[i];
                if (p[0].equals(_findId)) {
                    p[4] = _ids[index];
                }
            }
            Store.save();
        }
        Sync.send();
    }
}

// Shown when there is no good position yet. Saves as soon as the GPS is
// good enough; START saves the best position there is right away.
class WaitGpsView extends WatchUi.View {

    hidden var _timer = null;

    function initialize() {
        View.initialize();
    }

    function onShow() {
        _timer = new Timer.Timer();
        _timer.start(method(:tick), 1000, true);
    }

    function onHide() {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    function tick() as Void {
        var f = app().goodFix();
        if (f != null) {
            onHide();
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            Marker.save(f);
        } else {
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Theme.bg, Theme.bg);
        dc.clear();
        dc.setColor(Theme.accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.4, Graphics.FONT_SMALL, WatchUi.loadResource(Rez.Strings.WaitGps),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        if (app().fix != null) {
            dc.setColor(Theme.dim, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, h * 0.6, Graphics.FONT_XTINY, WatchUi.loadResource(Rez.Strings.SaveAnyway),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}

class WaitGpsDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() {
        var f = app().fix;
        if (f != null) {
            _view.onHide();
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            Marker.save(f);
        }
        return true;
    }
}
