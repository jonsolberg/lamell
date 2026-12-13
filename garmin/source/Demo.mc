// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;

// Demo data for the simulator screenshots (tools/screenshots.sh).
// Only in debug builds: release builds (-r) leave out (:debug) code and
// use the empty (:release) seedDemo() in LamellApp.mc.
(:debug)
module Demo {

    function seed(a) {
        Store.spots = [
            ["Kantarell", 57.6905, 12.0460, 8, "Vid bäcken"],
            ["Trattkantarell", 57.6838, 12.0391, 9, "Granskogen"],
            ["Karljohan", 57.6950, 12.0550, 8, "Hygget"],
            ["Svart trumpetsvamp", 57.6812, 12.0498, 9, ""],
            ["Fårticka", 57.6990, 12.0300, 9, "Tallmon"]
        ];
        Store.fav = [[3213, "Kantarell"], [3217, "Trattkantarell"], [245630, "Karljohan"]];
        Store.start = [57.6858, 12.0365, Time.now().value()];
        a.fix = [57.6870d, 12.0430d];
        a.quality = Position.QUALITY_GOOD;
        // a day ahead, so the demo position never counts as old
        a.fixTime = Time.now().value() + 86400;
    }
}
