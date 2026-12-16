import Toybox.Graphics;
import Toybox.Lang;

// Placeholder icons from simple shapes, 14 px high, left edge at x and bottom at baseline.
// Epic #6 replaces them with an icon font.
module Icons {
    function weather(dc as Graphics.Dc, x as Number, baseline as Number, icon as Number?) as Void {
        var top = baseline - 14;
        dc.setColor(Palette.GREY_2, Graphics.COLOR_TRANSPARENT);
        if (icon == null) {
            return;
        }
        if (icon == Rules.ICON_CLEAR) {
            dc.setColor(Palette.TERRACOTTA, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x + 7, top + 7, 4);
            dc.drawCircle(x + 7, top + 7, 6);
            return;
        }
        if (icon == Rules.ICON_PARTLY_CLOUDY) {
            dc.setColor(Palette.TERRACOTTA, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x + 10, top + 4, 3);
            dc.setColor(Palette.GREY_2, Graphics.COLOR_TRANSPARENT);
        }
        cloud(dc, x, top + 2);
        if (icon == Rules.ICON_RAIN) {
            for (var i = 0; i < 3; i++) {
                dc.drawLine(x + 3 + i * 4, top + 11, x + 2 + i * 4, top + 14);
            }
        } else if (icon == Rules.ICON_SNOW) {
            for (var i = 0; i < 3; i++) {
                dc.fillRectangle(x + 2 + i * 4, top + 12, 2, 2);
            }
        } else if (icon == Rules.ICON_THUNDERSTORM) {
            dc.setColor(Palette.YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[x + 7, top + 9], [x + 5, top + 13], [x + 7, top + 13], [x + 6, top + 16], [x + 10, top + 11], [x + 8, top + 11], [x + 9, top + 9]]);
        } else if (icon == Rules.ICON_FOG) {
            dc.drawLine(x + 1, top + 12, x + 13, top + 12);
            dc.drawLine(x + 3, top + 14, x + 11, top + 14);
        }
    }

    function cloud(dc as Graphics.Dc, x as Number, top as Number) as Void {
        dc.drawCircle(x + 5, top + 6, 3);
        dc.drawCircle(x + 9, top + 5, 4);
        dc.drawLine(x + 2, top + 9, x + 13, top + 9);
    }

    function mountain(dc as Graphics.Dc, x as Number, baseline as Number, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x, baseline, x + 7, baseline - 12);
        dc.drawLine(x + 7, baseline - 12, x + 14, baseline);
        dc.drawLine(x, baseline, x + 14, baseline);
        dc.drawLine(x + 4, baseline - 6, x + 7, baseline - 4);
        dc.drawLine(x + 7, baseline - 4, x + 10, baseline - 6);
    }

    function sun(dc as Graphics.Dc, centreX as Number, bottom as Number, isSunrise as Boolean, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centreX, bottom, 5, Graphics.ARC_COUNTER_CLOCKWISE, 0, 180);
        dc.drawLine(centreX - 9, bottom, centreX + 10, bottom);
        var tip = isSunrise ? bottom - 12 : bottom - 7;
        var tail = isSunrise ? bottom - 7 : bottom - 12;
        dc.drawLine(centreX, tail, centreX, tip);
        dc.drawLine(centreX - 2, tip + (isSunrise ? 2 : -2), centreX, tip);
        dc.drawLine(centreX + 2, tip + (isSunrise ? 2 : -2), centreX, tip);
    }

    function bolt(dc as Graphics.Dc, x as Number, baseline as Number, colour as Number) as Void {
        var t = baseline - 14;
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[x + 8, t], [x + 2, t + 8], [x + 6, t + 8], [x + 5, t + 14], [x + 11, t + 6], [x + 7, t + 6]]);
    }

    function heart(dc as Graphics.Dc, x as Number, baseline as Number, colour as Number) as Void {
        var t = baseline - 13;
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x + 4, t + 4, 4);
        dc.fillCircle(x + 10, t + 4, 4);
        dc.fillPolygon([[x, t + 5], [x + 14, t + 5], [x + 7, t + 13]]);
    }

    function stress(dc as Graphics.Dc, x as Number, baseline as Number, colour as Number) as Void {
        var t = baseline - 14;
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(x + 4, t + 5, 3);
        dc.drawCircle(x + 10, t + 5, 3);
        dc.drawCircle(x + 4, t + 10, 3);
        dc.drawCircle(x + 10, t + 10, 3);
    }

    function steps(dc as Graphics.Dc, x as Number, baseline as Number, colour as Number) as Void {
        var t = baseline - 14;
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x + 8, t + 2, 2);
        dc.drawLine(x + 7, t + 5, x + 5, t + 10);
        dc.drawLine(x + 5, t + 10, x + 2, t + 14);
        dc.drawLine(x + 5, t + 10, x + 9, t + 14);
        dc.drawLine(x + 7, t + 6, x + 11, t + 8);
        dc.drawLine(x + 7, t + 6, x + 3, t + 8);
    }

    function flame(dc as Graphics.Dc, x as Number, baseline as Number, colour as Number) as Void {
        var t = baseline - 14;
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(x + 7, t + 9, 5);
        dc.drawLine(x + 7, t, x + 3, t + 6);
        dc.drawLine(x + 7, t, x + 11, t + 6);
    }
}
