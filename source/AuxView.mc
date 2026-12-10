import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Aux circuit: pair A x3 rounds, then pair B x3. START = next exercise. No rest timer.
class AuxView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = workout();
        Ui.clear(dc);
        if (w.auxDone) {
            Ui.center(dc, 195, Graphics.FONT_MEDIUM, "Aux done", Ui.GREEN);
            return;
        }
        var pair = w.auxStep / 6;
        Ui.center(dc, 60, Graphics.FONT_SMALL, "AUX " + (pair == 0 ? "A" : "B"), Ui.GREEN);
        Ui.center(dc, 105, Graphics.FONT_SMALL, "Round " + w.auxRound() + " / 3", Ui.GREY);
        var ex = w.auxCurrent();
        Ui.center(dc, 180, Graphics.FONT_MEDIUM, ex[0] as String, Ui.WHITE);
        Ui.center(dc, 235, Graphics.FONT_LARGE, ex[1] as String, Ui.WHITE);
        var other = w.auxPairs()[pair * 2 + (1 - w.auxStep % 2)] as Array;
        Ui.center(dc, 295, Graphics.FONT_XTINY, (w.auxStep % 2 == 0 ? "then " : "after: ") + other[0], Ui.GREY);
        Ui.dots(dc, 340, w.auxTotal(), w.auxStep, null);
    }
}

class AuxDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        var w = workout();
        w.auxNext();
        if (w.auxDone) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        WatchUi.requestUpdate();
        return true;
    }
}
