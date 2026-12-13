// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Communications;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// Talks to the Lamell app on the phone through Garmin Connect.
//
// Watch -> phone: { "t" => "finds", "v" => 1, "finds" => Store.pending }
//   Sent when the app starts and after every new find. It doubles as a
//   hello: the phone always answers with a sync message.
// Phone -> watch: { "t" => "sync", "spots" => [...], "fav" => [...], "ack" => [ids] }
//   "ack" lists the finds the phone has saved; they are removed here.
//
// Nothing goes anywhere else: the phone only answers when Lamell is open.
module Sync {

    enum { IDLE, SENDING, SENT, FAILED }

    var state = IDLE;

    (:release)
    function send() {
        sendNow();
    }

    // Debug builds (simulator screenshots with demo data) never talk to a phone:
    // the simulator would stop on a "no data connection" dialog.
    (:debug)
    function send() {
    }

    function sendNow() {
        if (!(Communications has :transmit)) {
            return;
        }
        state = SENDING;
        var msg = { "t" => "finds", "v" => 1, "finds" => Store.pending };
        Communications.transmit(msg, null, new SyncListener());
    }

    function receive(data) {
        if (!(data instanceof Lang.Dictionary)) {
            return;
        }
        var t = data["t"];
        if (t == null || !t.equals("sync")) {
            return;
        }
        var spots = data["spots"];
        if (spots instanceof Lang.Array) {
            Store.spots = spots;
        }
        var fav = data["fav"];
        if (fav instanceof Lang.Array) {
            Store.fav = fav;
        }
        var ack = data["ack"];
        if (ack instanceof Lang.Array && ack.size() > 0) {
            var keep = [];
            for (var i = 0; i < Store.pending.size(); i++) {
                var p = Store.pending[i];
                if (!contains(ack, p[0])) {
                    keep.add(p);
                }
            }
            Store.pending = keep;
        }
        Store.lastSync = Time.now().value();
        Store.save();
        WatchUi.requestUpdate();
    }

    function contains(list, id) {
        for (var i = 0; i < list.size(); i++) {
            if (list[i] != null && list[i].toString().equals(id.toString())) {
                return true;
            }
        }
        return false;
    }
}

class SyncListener extends Communications.ConnectionListener {

    function initialize() {
        ConnectionListener.initialize();
    }

    function onComplete() {
        Sync.state = Sync.SENT;
        WatchUi.requestUpdate();
    }

    function onError() {
        Sync.state = Sync.FAILED;
        WatchUi.requestUpdate();
    }
}
