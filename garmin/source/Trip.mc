// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.FitContributor;
import Toybox.Lang;
import Toybox.WatchUi;

// Records a foraging trip as a hiking activity in Garmin Connect, with the
// number of finds marked on the watch as an extra field ("Finds").
module Trip {

    var session = null;
    var finds = 0;
    hidden var _field = null;

    function recording() {
        return session != null && session.isRecording();
    }

    function active() {
        return session != null;
    }

    function start() {
        if (session == null) {
            finds = 0;
            session = ActivityRecording.createSession({
                :name => WatchUi.loadResource(Rez.Strings.TripName),
                :sport => Activity.SPORT_HIKING
            });
            _field = session.createField("finds", 0, FitContributor.DATA_TYPE_UINT16,
                { :mesgType => FitContributor.MESG_TYPE_SESSION, :units => "" });
            _field.setData(0);
        }
        session.start();
    }

    function pause() {
        if (recording()) {
            session.stop();
        }
    }

    function addFind() {
        if (session != null) {
            finds++;
            if (_field != null) {
                _field.setData(finds);
            }
        }
    }

    function save() {
        if (session != null) {
            if (session.isRecording()) {
                session.stop();
            }
            session.save();
        }
        session = null;
        _field = null;
    }

    function discard() {
        if (session != null) {
            if (session.isRecording()) {
                session.stop();
            }
            session.discard();
        }
        session = null;
        _field = null;
    }

    // "1:05 · 2,4 km" from the running activity
    function summary() {
        var info = Activity.getActivityInfo();
        if (info == null) {
            return "";
        }
        var s = "";
        if (info.timerTime != null) {
            var sec = info.timerTime / 1000;
            var m = (sec / 60) % 60;
            s = (sec / 3600).toString() + ":" + m.format("%02d");
        }
        if (info.elapsedDistance != null) {
            s += " · " + Geo.format(info.elapsedDistance);
        }
        return s;
    }
}

// Asked when a trip ends: save it to Garmin Connect, throw it away or go on.
class TripEndDelegate extends WatchUi.Menu2InputDelegate {

    hidden var _exitAfter;

    function initialize(exitAfter) {
        Menu2InputDelegate.initialize();
        _exitAfter = exitAfter;
    }

    function onSelect(item) {
        var id = item.getId();
        if (id == :save) {
            Trip.save();
            Marker.buzz();
        } else if (id == :discard) {
            Trip.discard();
        } else {
            Trip.start();
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        if (_exitAfter && id != :resume) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function onBack() {
        Trip.start();
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

module TripEnd {
    function open(exitAfter) {
        Trip.pause();
        var menu = new WatchUi.Menu2({ :title => WatchUi.loadResource(Rez.Strings.TripEnd) });
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.TripSave),
            Trip.finds.toString() + " " + WatchUi.loadResource(Rez.Strings.FindsUnit), :save, null));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.TripResume), null, :resume, null));
        menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.TripDiscard), null, :discard, null));
        WatchUi.pushView(menu, new TripEndDelegate(exitAfter), WatchUi.SLIDE_UP);
    }
}
