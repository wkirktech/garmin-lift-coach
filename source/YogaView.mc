import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Yoga flow: one pose per screen with its looping clip. START or DOWN = next pose, UP = back.
// You move at your own pace (no timer); each pose you finish is logged.
class YogaView extends WatchUi.View {

    private var _anim as Anim = new Anim();

    function initialize() {
        View.initialize();
    }

    function onShow() as Void { _anim.start(); }
    function onHide() as Void { _anim.stop(); }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = workout();
        Ui.clear(dc);
        if (w.yogaDone) {
            Ui.center(dc, 170, Graphics.FONT_MEDIUM, "Namaste", Ui.GREEN);
            Ui.center(dc, 215, Graphics.FONT_XTINY, "Yoga done. BACK to save.", Ui.GREY);
            return;
        }
        var n = Program.YOGA_FLOW.size();
        var st = Program.YOGA_FLOW[w.yogaStep] as Array;
        var pose = w.yogaPose();
        Ui.center(dc, 38, Graphics.FONT_XTINY, "YOGA  ·  " + (w.yogaStep + 1) + "/" + n, Ui.GREEN);
        _anim.draw(dc, pose[2] as Number, 75, 56, pose[1] as String);
        Ui.center(dc, 262, Graphics.FONT_SMALL, pose[0] as String, Ui.WHITE);
        Ui.center(dc, 292, Graphics.FONT_XTINY, st[1] as String, Ui.ORANGE);
        Ui.center(dc, 318, Graphics.FONT_XTINY, pose[1] as String, Ui.GREY);
        if (w.yogaStep + 1 < n) {
            var nx = Program.YOGA_POSES[(Program.YOGA_FLOW[w.yogaStep + 1] as Array)[0] as Number] as Array;
            Ui.center(dc, 346, Graphics.FONT_XTINY, "Next: " + nx[0], Ui.GREY);
        }
    }
}

class YogaDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        var w = workout();
        if (w.yogaDone) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        w.yogaNext();
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        return onSelect();
    }

    function onPreviousPage() as Boolean {
        workout().yogaBack();
        WatchUi.requestUpdate();
        return true;
    }
}
