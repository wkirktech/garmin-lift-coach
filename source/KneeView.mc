import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Tonight's IT band moves with their looping animation.
// START = done (jumps to the next), UP/DOWN = browse, hold UP = night A/B/C or level.
class KneeView extends WatchUi.View {

    var cursor as Number = 0;
    private var _anim as Anim = new Anim();

    function initialize() {
        View.initialize();
    }

    function onShow() as Void { _anim.start(); }
    function onHide() as Void { _anim.stop(); }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = workout();
        Ui.clear(dc);
        var title = "KNEE " + Program.nightLetter(w.night) + (w.kneeAdv ? " · ADV" : "");
        Ui.center(dc, 38, Graphics.FONT_XTINY, title, w.kneeAdv ? Ui.ORANGE : Ui.GREEN);
        if (cursor >= w.kneeTicks.size()) { cursor = 0; }
        var m = w.kneeMoves()[cursor] as Array;
        _anim.draw(dc, m[2] as Number, 105, 58, m[3] as String);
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
        var w = workout();
        var m = new WatchUi.Menu2({ :title => "Knee" });
        m.addItem(new WatchUi.MenuItem("Night A", "Split squat, hips, Copenhagen", 0, null));
        m.addItem(new WatchUi.MenuItem("Night B", "Bridges, TKE, hamstrings", 1, null));
        m.addItem(new WatchUi.MenuItem("Night C", "Single leg, calves, shins", 2, null));
        m.addItem(new WatchUi.MenuItem(w.kneeAdv ? "Level: Advanced" : "Level: Base",
            "Switch (advanced = 2 weeks pain-free)", 3, null));
        WatchUi.pushView(m, new KneeMenuDelegate(_v), WatchUi.SLIDE_UP);
        return true;
    }
}

class KneeMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _v as KneeView;

    function initialize(v as KneeView) {
        Menu2InputDelegate.initialize();
        _v = v;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as Number;
        if (id == 3) {
            workout().toggleKneeLevel();
        } else {
            workout().setNight(id);
        }
        _v.cursor = 0;
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
