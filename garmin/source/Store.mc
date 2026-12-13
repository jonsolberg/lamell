// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Application;
import Toybox.Lang;

// Everything the watch keeps between runs. All lists are plain arrays so
// they can be stored and sent to the phone as they are.
//   spots    [[name, lat, lon, month, place], ...]  from the phone
//   fav      [[speciesId, name], ...]               the user's most found species
//   pending  [[id, time, lat, lon, speciesId], ...]  finds not yet on the phone
//   start    [lat, lon, time] or null
module Store {

    var spots = [];
    var fav = [];
    var pending = [];
    var start = null;
    var lastSync = 0;

    function load() {
        spots = arrayOr(Application.Storage.getValue("spots"));
        fav = arrayOr(Application.Storage.getValue("fav"));
        pending = arrayOr(Application.Storage.getValue("pending"));
        var s = Application.Storage.getValue("start");
        start = (s instanceof Lang.Array && s.size() == 3) ? s : null;
        var t = Application.Storage.getValue("lastSync");
        lastSync = (t instanceof Lang.Number) ? t : 0;
        var r = Application.Storage.getValue("remind");
        Nearby.on = (r instanceof Lang.Boolean) ? r : true;
    }

    function save() {
        Application.Storage.setValue("spots", spots);
        Application.Storage.setValue("fav", fav);
        Application.Storage.setValue("pending", pending);
        Application.Storage.setValue("start", start);
        Application.Storage.setValue("lastSync", lastSync);
        Application.Storage.setValue("remind", Nearby.on);
    }

    function arrayOr(v) {
        return (v instanceof Lang.Array) ? v : [];
    }
}
