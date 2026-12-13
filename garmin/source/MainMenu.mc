// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

module MainMenu {

    function str(id) {
        return WatchUi.loadResource(id);
    }

    function open() {
        var menu = new WatchUi.Menu2({ :title => str(Rez.Strings.AppName) });
        menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.MarkFind), null, :mark, null));
        menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.MySpots), Store.spots.size().toString(), :spots, null));
        menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.BackToStart), startLabel(), :start, null));
        if (WatchUi has :MapView) {
            menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.Map), null, :map, null));
        }
        if (Trip.active()) {
            menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.TripStop), Trip.summary(), :trip, null));
        } else {
            menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.TripStart), str(Rez.Strings.TripStartSub), :trip, null));
        }
        menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.InSeason), null, :season, null));
        menu.addItem(new WatchUi.ToggleMenuItem(str(Rez.Strings.Remind), str(Rez.Strings.RemindSub), :remind, Nearby.on, null));
        menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.NewStart), null, :newstart, null));
        menu.addItem(new WatchUi.MenuItem(str(Rez.Strings.Sync), syncLabel(), :sync, null));
        WatchUi.pushView(menu, new MainMenuDelegate(), WatchUi.SLIDE_UP);
    }

    function startLabel() {
        var s = Store.start;
        if (s == null) {
            return str(Rez.Strings.NotSet);
        }
        var d = Geo.from(s[0], s[1]);
        return d == null ? null : Geo.format(d);
    }

    function syncLabel() {
        if (Sync.state == Sync.SENT || Store.lastSync > 0) {
            return str(Rez.Strings.Synced);
        }
        return str(Rez.Strings.SyncHint);
    }
}

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var id = item.getId();
        if (id == :mark) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            Marker.start();
        } else if (id == :spots) {
            Spots.open();
        } else if (id == :start) {
            var s = Store.start;
            if (s != null) {
                Nav.open(WatchUi.loadResource(Rez.Strings.Start), s[0], s[1]);
            }
        } else if (id == :map) {
            MapScreen.open(null);
        } else if (id == :trip) {
            if (Trip.active()) {
                WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
                TripEnd.open(false);
            } else {
                Trip.start();
                Marker.buzz();
                WatchUi.popView(WatchUi.SLIDE_DOWN);
            }
        } else if (id == :remind) {
            Nearby.on = (item as WatchUi.ToggleMenuItem).isEnabled();
            Store.save();
        } else if (id == :season) {
            var rows = Species.inSeason();
            var names = [];
            for (var i = 0; i < rows.size(); i++) {
                names.add(rows[i][1]);
            }
            Lists.open(WatchUi.loadResource(Rez.Strings.InSeason), names, null, null, :season);
        } else if (id == :newstart) {
            var f = app().fix;
            if (f != null) {
                Store.start = [f[0], f[1], Time.now().value()];
                Store.save();
                Marker.buzz();
                item.setSubLabel(WatchUi.loadResource(Rez.Strings.StartSet));
            } else {
                item.setSubLabel(WatchUi.loadResource(Rez.Strings.Searching));
            }
        } else if (id == :sync) {
            Sync.send();
            item.setSubLabel(WatchUi.loadResource(Rez.Strings.SyncHint));
        }
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
