import Toybox.Graphics;
import Toybox.Lang;

// Demo state "palette": every shade of the face as it appears on the display, for the check on
// the watch. Rows: minutes, the bands of each level, accents, stress colours, greys and four
// candidates for terracotta (T1 is the one in use). Debug builds only.
(:debug)
module PaletteStrip {
    function draw(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        var rows = [
            ["MIN", [Palette.MINUTE, Palette.PILL_TEXT, Palette.PILL, Palette.WHITE]],
            ["GRN", Palette.BANDS_GREEN],
            ["ORG", Palette.BANDS_ORANGE],
            ["RED", Palette.BANDS_RED],
            ["ACC", [Palette.ACCENT_GREEN, Palette.ACCENT_ORANGE, Palette.ACCENT_RED, Palette.HEART]],
            ["STR", [Palette.BLUE, Palette.YELLOW, Palette.ORANGE, Palette.RED]],
            ["GRY", [Palette.WHITE, Palette.GREY_1, Palette.GREY_4, Palette.PILL]],
            ["T1-4", [Palette.TERRACOTTA, 0xFF5500, 0xAA5555, 0xFFAA55]]
        ];
        var top = 38;
        for (var r = 0; r < rows.size(); r++) {
            var row = rows[r] as Array;
            var y = top + r * 23;
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(62, y + 1, Graphics.FONT_XTINY, row[0] as String, Graphics.TEXT_JUSTIFY_RIGHT);
            var colours = row[1] as Array<Number>;
            for (var i = 0; i < colours.size(); i++) {
                // Raw candidates (the T row) are device colours already; device() keeps them.
                dc.setColor(Palette.device(colours[i]), Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(68 + i * 36, y + 2, 32, 18);
            }
        }
    }
}
