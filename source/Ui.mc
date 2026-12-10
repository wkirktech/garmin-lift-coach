import Toybox.Graphics;
import Toybox.Lang;

// Shared colors and drawing helpers (390x390 AMOLED, black background).
module Ui {
    const GREEN  = 0x2ECC71;
    const ORANGE = 0xFF9F1C;
    const GREY   = 0x8A8F98;
    const DIM    = 0x30343C;
    const WHITE  = 0xFFFFFF;

    function clear(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
    }

    function text(dc as Graphics.Dc, x as Number, y as Number, font as Graphics.FontType,
            s as String, color as Number, just as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, s, just | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function center(dc as Graphics.Dc, y as Number, font as Graphics.FontType,
            s as String, color as Number) as Void {
        text(dc, dc.getWidth() / 2, y, font, s, color, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Round check: empty ring, or green disc with a tick.
    function check(dc as Graphics.Dc, x as Number, y as Number, on as Boolean) as Void {
        if (on) {
            dc.setColor(GREEN, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, 11);
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(3);
            dc.drawLine(x - 5, y, x - 1, y + 4);
            dc.drawLine(x - 1, y + 4, x + 6, y - 4);
        } else {
            dc.setColor(GREY, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawCircle(x, y, 11);
        }
        dc.setPenWidth(1);
    }

    // Highlight bar behind the selected row.
    function highlight(dc as Graphics.Dc, y as Number, h as Number) as Void {
        dc.setColor(DIM, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(45, y - h / 2, dc.getWidth() - 90, h, 14);
    }

    function weightLabel(kind as Number, w as Number) as String {
        if (kind == Program.KIND_BW) { return "BW"; }
        if (kind == Program.KIND_KB) { return "2x" + w; }
        return w.toString();
    }

    // Progress dots, centered at y.
    function dots(dc as Graphics.Dc, y as Number, n as Number, cur as Number,
            done as Array<Boolean>?) as Void {
        var gap = 16;
        var x0 = dc.getWidth() / 2 - (n - 1) * gap / 2;
        for (var i = 0; i < n; i++) {
            var on = done != null && (done as Array<Boolean>)[i];
            dc.setColor(on ? GREEN : (i == cur ? WHITE : DIM), Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x0 + i * gap, y, i == cur ? 5 : 4);
        }
    }
}
