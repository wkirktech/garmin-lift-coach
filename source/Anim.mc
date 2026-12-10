import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

// Plays a move's frames at 3 fps. Keeps only the current frame in memory.
class Anim {

    private var _frame as Number = 0;
    private var _timer as Timer.Timer?;
    private var _bmp as WatchUi.BitmapResource?;
    private var _key as String = "";

    function initialize() {
    }

    function start() as Void {
        _timer = new Timer.Timer();
        (_timer as Timer.Timer).start(method(:tick), 333, true);
    }

    function stop() as Void {
        if (_timer != null) {
            (_timer as Timer.Timer).stop();
            _timer = null;
        }
        _bmp = null;
        _key = "";
    }

    function tick() as Void {
        _frame += 1;
        WatchUi.requestUpdate();
    }

    // Draws the move (180x240) with its top-left at x, y. media < 0 draws a cue card.
    function draw(dc as Graphics.Dc, media as Number, x as Number, y as Number, cue as String) as Void {
        if (media < 0) {
            dc.setColor(Ui.DIM, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x, y, 180, 240, 18);
            var txt = cue.length() > 0 ? cue : "No video yet";
            var fit = Graphics.fitTextToArea(txt, Graphics.FONT_XTINY, 160, 220, true);
            dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x + 90, y + 120, Graphics.FONT_XTINY, fit,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }
        var frames = Media.frames(media);
        var f = _frame % frames.size();
        var key = media + "_" + f;
        if (!key.equals(_key)) {
            _bmp = null;   // free the old frame before loading the next
            _bmp = WatchUi.loadResource(frames[f]) as WatchUi.BitmapResource;
            _key = key;
        }
        dc.drawBitmap(x, y, _bmp as WatchUi.BitmapResource);
    }
}
