import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

// Tonight's IT band moves with the looping animation from the reel.
// START = done (jumps to the next), UP/DOWN = browse, hold UP = switch night A/B/C.
class KneeView extends WatchUi.View {

    var cursor as Number = 0;
    private var _frame as Number = 0;
    private var _timer as Timer.Timer?;
    private var _bmp as WatchUi.BitmapResource?;
    private var _bmpKey as String = "";

    function initialize() {
        View.initialize();
    }

    function onShow() as Void {
        _timer = new Timer.Timer();
        (_timer as Timer.Timer).start(method(:tick), 333, true);
    }

    function onHide() as Void {
        if (_timer != null) {
            (_timer as Timer.Timer).stop();
            _timer = null;
        }
        _bmp = null;
        _bmpKey = "";
    }

    function tick() as Void {
        _frame += 1;
        WatchUi.requestUpdate();
    }

    function move() as Array {
        return workout().kneeMoves()[cursor] as Array;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = workout();
        Ui.clear(dc);
        Ui.center(dc, 38, Graphics.FONT_XTINY, "KNEE NIGHT " + Program.nightLetter(w.night), Ui.GREEN);
        var m = move();
        var media = m[2] as Number;
        if (media >= 0) {
            var frames = Media.frames(media);
            var f = _frame % frames.size();
            var key = media + "_" + f;
            if (!key.equals(_bmpKey)) {
                _bmp = null;   // free the old frame before loading the next
                _bmp = WatchUi.loadResource(frames[f]) as WatchUi.BitmapResource;
                _bmpKey = key;
            }
            dc.drawBitmap(105, 58, _bmp as WatchUi.BitmapResource);
        } else {
            dc.setColor(Ui.DIM, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(105, 58, 180, 240, 18);
            Ui.center(dc, 178, Graphics.FONT_SMALL, "no video", Ui.GREY);
        }
        if (w.kneeTicks[cursor]) {
            Ui.check(dc, 270, 75, true);
        }
        Ui.center(dc, 318, Graphics.FONT_SMALL, m[0] as String, Ui.WHITE);
        Ui.center(dc, 348, Graphics.FONT_XTINY, m[1] as String, Ui.GREY);
        Ui.dots(dc, 374, w.kneeTicks.size(), cursor, w.kneeTicks);
    }
}

class KneeDelegate extends WatchUi.BehaviorDelegate {

    private var _v as KneeView;

    function initialize(v as KneeView) {
        BehaviorDelegate.initialize();
        _v = v;
    }

    function onSelect() as Boolean {
        var w = workout();
        w.ensureRecording();
        if (!w.kneeTicks[_v.cursor]) {
            w.kneeTicks[_v.cursor] = true;
            w.lap(0, 0, 3);
        }
        var n = w.kneeTicks.size();
        var all = true;
        for (var i = 0; i < n; i++) {
            if (!w.kneeTicks[i]) { all = false; }
        }
        if (all) {
            w.kneeDone = true;
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        for (var k = 1; k <= n; k++) {
            var j = (_v.cursor + k) % n;
            if (!w.kneeTicks[j]) { _v.cursor = j; break; }
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        _v.cursor = (_v.cursor + 1) % workout().kneeTicks.size();
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        var n = workout().kneeTicks.size();
        _v.cursor = (_v.cursor + n - 1) % n;
        WatchUi.requestUpdate();
        return true;
    }

    function onMenu() as Boolean {
        workout().cycleNight();
        _v.cursor = 0;
        WatchUi.requestUpdate();
        return true;
    }
}
