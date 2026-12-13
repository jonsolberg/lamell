// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see <https://www.gnu.org/licenses/>.

import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;
import Toybox.WatchUi;

class LamellApp extends Application.AppBase {

    // Latest position as [lat, lon] in degrees, its quality and when it came.
    var fix = null;
    var quality = 0;
    var fixTime = 0;
    hidden var _startChecked = false;

    // A start point older than this is replaced by the first good fix.
    const START_MAX_AGE = 36000;   // 10 hours

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
        Store.load();
        Theme.apply();
        seedDemo();
        Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
        if (Communications has :registerForPhoneAppMessages) {
            Communications.registerForPhoneAppMessages(method(:onPhone));
        }
        // Says hello to the phone and sends finds that have not been synced.
        Sync.send();
    }

    (:debug)
    function seedDemo() as Void {
        Demo.seed(self);
    }

    (:release)
    function seedDemo() as Void {
    }

    function onStop(state) {
        // A trip still running when the app closes is saved, never lost.
        if (Trip.active()) {
            Trip.save();
        }
        Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
        Store.save();
    }

    function getInitialView() {
        return [new HomeView(), new HomeDelegate()];
    }

    function onPosition(info as Position.Info) as Void {
        if (info == null || info.position == null || info.accuracy == null) {
            return;
        }
        if (info.accuracy < Position.QUALITY_POOR) {
            return;
        }
        fix = info.position.toDegrees();
        quality = info.accuracy;
        fixTime = Time.now().value();
        if (quality >= Position.QUALITY_USABLE) {
            Nearby.check(fix);
        }

        if (!_startChecked && quality >= Position.QUALITY_USABLE) {
            _startChecked = true;
            var s = Store.start;
            if (s == null || fixTime - s[2] > START_MAX_AGE) {
                Store.start = [fix[0], fix[1], fixTime];
                Store.save();
            }
        }
        WatchUi.requestUpdate();
    }

    function onPhone(msg as Communications.PhoneAppMessage) as Void {
        if (msg != null) {
            Sync.receive(msg.data);
        }
    }

    // A position good enough to save a find, or null.
    function goodFix() {
        if (fix == null || quality < Position.QUALITY_USABLE) {
            return null;
        }
        if (Time.now().value() - fixTime > 30) {
            return null;
        }
        return fix;
    }
}

function app() {
    return Application.getApp();
}
