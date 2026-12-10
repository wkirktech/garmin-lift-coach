import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Mobility warm-up checklist: START ticks the move and moves on. No timers.
class WarmupView extends WatchUi.View {

    var cursor as Number = 0;

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = workout();
        var moves = w.warmMoves();
        Ui.clear(dc);
        Ui.center(dc, 50, Graphics.FONT_SMALL, "WARM-UP", Ui.GREEN);
        var first = cursor - 2;
        if (first < 0) { first = 0; }
        if (first > moves.size() - 5) { first = moves.size() - 5; }
        for (var r = 0; r < 5 && first + r < moves.size(); r++) {
            var i = first + r;
            var y = 105 + r * 50;
            if (i == cursor) { Ui.highlight(dc, y, 44); }
            Ui.check(dc, 60, y, w.warmTicks[i]);
            Ui.text(dc, 80, y, Graphics.FONT_XTINY, moves[i], Ui.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
        }
        Ui.center(dc, 355, Graphics.FONT_XTINY, "START = done", Ui.GREY);
    }
}

class WarmupDelegate extends WatchUi.BehaviorDelegate {

    private var _v as WarmupView;

    function initialize(v as WarmupView) {
        BehaviorDelegate.initialize();
        _v = v;
    }

    function onSelect() as Boolean {
        var w = workout();
        w.ensureRecording();
        w.warmTicks[_v.cursor] = !w.warmTicks[_v.cursor];
        var all = true;
        for (var i = 0; i < w.warmTicks.size(); i++) {
            if (!w.warmTicks[i]) { all = false; }
        }
        if (all && !w.warmDone) {
            w.warmDone = true;
            w.lap(0, 0, 4);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        w.warmDone = all;
        // jump to the next unticked move
        var n = w.warmTicks.size();
        for (var k = 1; k <= n; k++) {
            var j = (_v.cursor + k) % n;
            if (!w.warmTicks[j]) { _v.cursor = j; break; }
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        _v.cursor = (_v.cursor + 1) % workout().warmTicks.size();
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        var n = workout().warmTicks.size();
        _v.cursor = (_v.cursor + n - 1) % n;
        WatchUi.requestUpdate();
        return true;
    }
}
