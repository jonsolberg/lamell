// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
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

    // Top of the free screen area as a fraction of the height: below the
    // round sub-screen on Instinct watches, 0 elsewhere.
    function top(h) {
        if (WatchUi has :getSubscreen) {
            var r = WatchUi.getSubscreen();
            if (r != null) {
                return (r.y + r.height).toFloat() / h + 0.03;
            }
        }
        return 0.0;
    }

    // Width that is free on the screen at height y: on round screens the
    // chord of the circle, less a margin.
    function widthAt(dc, y) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        if (System.getDeviceSettings().screenShape != System.SCREEN_SHAPE_ROUND) {
            return w * 0.92;
        }
        var r = w / 2.0;
        var d = y - h / 2.0;
        if (d < 0) { d = -d; }
        if (d >= r) {
            return 0;
        }
        return 2 * Math.sqrt(r * r - d * d) * 0.88;
    }

    // Draws text centred at (w/2, y) in the largest of the fonts that fits.
    function fitText(dc, y, text, fonts, color) {
        var max = widthAt(dc, y);
        var f = fonts[fonts.size() - 1];
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(text, fonts[i]) <= max) {
                f = fonts[i];
                break;
            }
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, y, f, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function apply() {
        mono = WatchUi.loadResource(Rez.JsonData.MonoDisplay).equals("mono");
        if (mono) {
            dim = Graphics.COLOR_WHITE;
            accent = Graphics.COLOR_WHITE;
            green = Graphics.COLOR_WHITE;
        }
    }
}
