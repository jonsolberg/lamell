// Lamell for Garmin - a companion to the Lamell field guide
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// A light scrolling list (Menu2 would need one object per row, too much for
// 150 species on older watches). UP/DOWN or swipe to move, START or tap to
// pick. The owner gets owner.onPicked(tag, index); a null owner makes the
// list read-only.
class PickList extends WatchUi.View {

    var title;
    var labels;
    var subs;
    var index = 0;

    function initialize(title_, labels_, subs_) {
        View.initialize();
        title = title_;
        labels = labels_;
        subs = subs_;
    }

    function move(step) {
        var n = labels.size();
        if (n == 0) {
            return;
        }
        index = (index + step + n) % n;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Theme.bg, Theme.bg);
        dc.clear();

        var t = Theme.top(h);
        var titleY = (t > 0) ? h * (t + 0.03) : h * 0.13;
        Theme.fitText(dc, titleY, title, [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY], Theme.accent);

        var n = labels.size();
        if (n == 0) {
            return;
        }
        var small = [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
        var big = [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY];
        if (t > 0) {
            // Instinct: little room below the sub-screen - just the chosen tea
            var y0 = h * (t + 0.2);
            Theme.fitText(dc, y0, labels[index], big, Theme.fg);
            if (subs != null && subs[index] != null) {
                Theme.fitText(dc, y0 + h * 0.17, subs[index], small, Theme.accent);
            }
            Theme.fitText(dc, h * 0.9, (index + 1).toString() + "/" + n.toString(), [Graphics.FONT_XTINY], Theme.dim);
            return;
        }

        // the chosen row in the middle, one row above and one below
        var cy = h * 0.55;
        var row = h * 0.23;

        if (index > 0) {
            Theme.fitText(dc, cy - row, labels[index - 1], small, Theme.dim);
        }
        if (index < n - 1) {
            Theme.fitText(dc, cy + row, labels[index + 1], small, Theme.dim);
        }

        var hasSub = subs != null && subs[index] != null && !subs[index].equals("");
        var ty = hasSub ? cy - row * 0.2 : cy;
        Theme.fitText(dc, ty, labels[index], big, Theme.fg);
        if (hasSub) {
            Theme.fitText(dc, cy + row * 0.27, subs[index], small, Theme.accent);
        }
        dc.setColor(Theme.green, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        var lw = Theme.widthAt(dc, cy - row / 2) / 2;
        dc.drawLine(w / 2 - lw, cy - row / 2, w / 2 + lw, cy - row / 2);
        lw = Theme.widthAt(dc, cy + row / 2) / 2;
        dc.drawLine(w / 2 - lw, cy + row / 2, w / 2 + lw, cy + row / 2);
        dc.setPenWidth(1);
    }
}

class PickListDelegate extends WatchUi.BehaviorDelegate {

    hidden var _view;
    hidden var _owner;
    hidden var _tag;

    function initialize(view, owner, tag) {
        BehaviorDelegate.initialize();
        _view = view;
        _owner = owner;
        _tag = tag;
    }

    function onNextPage() {
        _view.move(1);
        return true;
    }

    function onPreviousPage() {
        _view.move(-1);
        return true;
    }

    function onSelect() {
        if (_owner == null || _view.labels.size() == 0) {
            return true;
        }
        var i = _view.index;
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        _owner.onPicked(_tag, i);
        return true;
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        if (_owner != null) {
            _owner.onPicked(_tag, -1);
        }
        return true;
    }
}

module Lists {
    function open(title, labels, subs, owner, tag) {
        var v = new PickList(title, labels, subs);
        WatchUi.pushView(v, new PickListDelegate(v, owner, tag), WatchUi.SLIDE_LEFT);
    }
}
