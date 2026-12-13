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
        var titleY = (t > 0) ? h * t : h * 0.07;
        dc.setColor(Theme.accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, titleY, Graphics.FONT_XTINY, title, Graphics.TEXT_JUSTIFY_CENTER);

        var n = labels.size();
        if (n == 0) {
            return;
        }
        // rows centred in the space between the title and the counter
        var top = titleY + h * 0.1;
        var bottom = h * 0.86;
        var cy = (top + bottom) / 2;
        var row = (bottom - top) / 4.6;

        for (var k = -2; k <= 2; k++) {
            var i = index + k;
            if (i < 0 || i >= n) {
                continue;
            }
            var y = cy + k * row;
            if (k == 0) {
                dc.setColor(Theme.fg, Graphics.COLOR_TRANSPARENT);
                var hasSub = subs != null && subs[i] != null && !subs[i].equals("");
                var ty = hasSub ? y - row * 0.32 : y;
                dc.drawText(w / 2, ty, Graphics.FONT_SMALL, labels[i],
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
                if (hasSub) {
                    dc.setColor(Theme.accent, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(w / 2, y + row * 0.3, Graphics.FONT_XTINY, subs[i],
                        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
                }
                dc.setColor(Theme.green, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(2);
                dc.drawLine(w * 0.12, y - row / 2, w * 0.88, y - row / 2);
                dc.drawLine(w * 0.12, y + row / 2, w * 0.88, y + row / 2);
                dc.setPenWidth(1);
            } else {
                dc.setColor(Theme.dim, Graphics.COLOR_TRANSPARENT);
                dc.drawText(w / 2, y, Graphics.FONT_XTINY, labels[i],
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }

        // position, e.g. 12/150
        dc.setColor(Theme.dim, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 0.93, Graphics.FONT_XTINY, (index + 1).toString() + "/" + n.toString(),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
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
