// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Colours for the colour and black-and-white screens. The colours are
// multiples of 0x55 so they look the same on 64-colour screens.
module Theme {

    var mono = false;
    var bg = Graphics.COLOR_BLACK;
    var fg = Graphics.COLOR_WHITE;
    var dim = Graphics.COLOR_LT_GRAY;
    var accent = 0xFFAA55;   // mushroom cap
    var green = 0x55AA55;    // forest

    function apply() {
        mono = WatchUi.loadResource(Rez.JsonData.MonoDisplay).equals("mono");
        if (mono) {
            dim = Graphics.COLOR_WHITE;
            accent = Graphics.COLOR_WHITE;
            green = Graphics.COLOR_WHITE;
        }
    }
}
