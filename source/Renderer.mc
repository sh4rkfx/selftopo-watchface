import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Draws the five groups of the face from one snapshot. Positions come from Layout, colours
// from Palette. Until epic #6 the digits use system fonts and the icons simple shapes.
class Renderer {
    private const CENTRE = 130;
    // System fonts until epic #6, measured on the fēnix 7: NUMBER_MEDIUM has about 44 px
    // digits, TINY about 15 px, XTINY about 11 px.
    private const FONT_CLOCK = Graphics.FONT_NUMBER_MEDIUM;
    private const FONT_MEDIUM = Graphics.FONT_TINY;
    private const FONT_SMALL = Graphics.FONT_XTINY;
    private const FONT_LABEL = Graphics.FONT_XTINY;
    private const CLOCK_LEFT = 62;
    private const CLOCK_RIGHT = 198;

    function initialize() {
    }

    function draw(dc as Graphics.Dc, data as FaceData) as Void {
        dc.setColor(Palette.BLACK, Palette.BLACK);
        dc.clear();
        drawWatch(dc, data);
        drawTime(dc, data);
        drawOutside(dc, data);
        drawBody(dc, data);
        drawActivity(dc, data);
    }

    // Battery arc and label.
    function drawWatch(dc as Graphics.Dc, data as FaceData) as Void {
        var lit = Rules.litSegments(data.batteryPercent);
        var litColour = Palette.batteryLit(data.batteryPercent);
        dc.setPenWidth(Layout.BATTERY_ARC_WIDTH);
        for (var i = 0; i < Layout.BATTERY_ARC_SEGMENTS; i++) {
            var segment = Layout.batterySegment(i);
            dc.setColor(i < lit ? litColour : Palette.GREY_4, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(CENTRE, CENTRE, Layout.BATTERY_ARC_RADIUS, Graphics.ARC_CLOCKWISE, toArcDegrees(segment[0]), toArcDegrees(segment[1]));
        }
        dc.setPenWidth(1);

        var label = Rules.dash(data.batteryPercent) + "%";
        var width = dc.getTextWidthInPixels(label, FONT_SMALL);
        var iconX = CENTRE - (width + 16) / 2;
        var top = Layout.BATTERY_LABEL_Y - 9;
        dc.setColor(Palette.GREY_1, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(iconX, top, 12, 8);
        dc.fillRectangle(iconX + 12, top + 2, 2, 4);
        dc.fillRectangle(iconX + 2, top + 2, ((data.batteryPercent == null ? 0 : data.batteryPercent as Number) * 8) / 100, 4);
        text(dc, iconX + 16, Layout.BATTERY_LABEL_Y, FONT_SMALL, label, Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
    }

    // Date, clock with layered minutes and cuts, next sun event.
    function drawTime(dc as Graphics.Dc, data as FaceData) as Void {
        drawDate(dc, data);
        drawClock(dc, data);
        drawSun(dc, data);
    }

    // Weather and altitude.
    function drawOutside(dc as Graphics.Dc, data as FaceData) as Void {
        var y = Layout.OUTSIDE_Y;
        Icons.weather(dc, Layout.WEATHER_X, y, Rules.weatherIcon(data.conditionCode));
        var x = Layout.WEATHER_X + 18;
        x = textRun(dc, x, y, FONT_SMALL, Rules.dash(data.temperature) + "°", Palette.WHITE);
        textRun(dc, x + 3, y, FONT_LABEL, Rules.dash(data.temperatureLow) + "°", Palette.GREY_3);

        Icons.mountain(dc, Layout.ALTITUDE_X, y, Palette.GREY_2);
        x = textRun(dc, Layout.ALTITUDE_X + 18, y, FONT_SMALL, Rules.dash(data.altitude), Palette.WHITE);
        textRun(dc, x + 3, y, FONT_LABEL, data.altitudeStatute ? "ft" : "m", Palette.GREY_3);
    }

    // Mountain, time axis and vitals.
    function drawBody(dc as Graphics.Dc, data as FaceData) as Void {
        var level = Rules.bodyBatteryLevel(data.bodyBattery);
        var accent = level == null ? Palette.GREY_3 : Palette.bodyBatteryAccent(level);
        drawMountain(dc, data, level == null ? Rules.LEVEL_4 : level, accent);
        drawAxis(dc, data);

        var ys = Layout.VITALS_Y;
        Icons.bolt(dc, Layout.VITALS_ICON_X, ys[0] as Number, accent);
        text(dc, Layout.VITALS_VALUE_X, ys[0] as Number, FONT_MEDIUM, Rules.dash(data.bodyBattery), accent, Graphics.TEXT_JUSTIFY_LEFT);
        Icons.heart(dc, Layout.VITALS_ICON_X, ys[1] as Number, Palette.HEART);
        text(dc, Layout.VITALS_VALUE_X, ys[1] as Number, FONT_SMALL, Rules.dash(data.heartRate), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
        var stressLevel = Rules.stressLevel(data.stress);
        Icons.stress(dc, Layout.VITALS_ICON_X, ys[2] as Number, stressLevel == null ? Palette.GREY_3 : Palette.stressColor(stressLevel));
        text(dc, Layout.VITALS_VALUE_X, ys[2] as Number, FONT_SMALL, Rules.dash(data.stress), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
    }

    // Steps and calories.
    function drawActivity(dc as Graphics.Dc, data as FaceData) as Void {
        var separator = Rules.thousandsSeparator(System.getDeviceSettings().systemLanguage);
        var y = Layout.ACTIVITY_Y;
        Icons.steps(dc, Layout.STEPS_X, y, Palette.TERRACOTTA);
        text(dc, Layout.STEPS_X + 18, y, FONT_SMALL, Rules.formatThousands(data.steps, separator), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
        Icons.flame(dc, Layout.CALORIES_X, y, Palette.TERRACOTTA);
        text(dc, Layout.CALORIES_X + 18, y, FONT_SMALL, Rules.formatThousands(data.calories, separator), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawDate(dc as Graphics.Dc, data as FaceData) as Void {
        var x = Layout.DATE_X;
        var weekday = data.weekday == null ? Rules.DASH : data.weekday as String;
        var width = dc.getTextWidthInPixels(weekday, FONT_LABEL) + 12;
        var height = Graphics.getFontHeight(FONT_LABEL);
        dc.setColor(Palette.PILL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x - width / 2, Layout.DATE_WEEKDAY_Y - height + 2, width, height, height / 2);
        text(dc, x, Layout.DATE_WEEKDAY_Y, FONT_LABEL, weekday, Palette.PILL_TEXT, Graphics.TEXT_JUSTIFY_CENTER);
        text(dc, x, Layout.DATE_DAY_Y, FONT_MEDIUM, Rules.dash(data.day), Palette.WHITE, Graphics.TEXT_JUSTIFY_CENTER);
        text(dc, x, Layout.DATE_MONTH_Y, FONT_LABEL, data.month == null ? Rules.DASH : data.month as String, Palette.GREY_2, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawClock(dc as Graphics.Dc, data as FaceData) as Void {
        var hours = Rules.DASH + Rules.DASH;
        var minutes = hours;
        if (data.hour != null && data.minute != null) {
            var clock = Rules.formatClock(data.hour as Number, data.minute as Number, data.is24h);
            hours = clock.substring(0, 2) as String;
            minutes = clock.substring(3, 5) as String;
        }
        var colonHalf = dc.getTextWidthInPixels(":", FONT_CLOCK) / 2;
        var x = Layout.CLOCK_X;
        text(dc, x - colonHalf, Layout.CLOCK_Y, FONT_CLOCK, hours, Palette.WHITE, Graphics.TEXT_JUSTIFY_RIGHT);
        var layers = Layout.minuteLayers();
        for (var i = 0; i < layers.size(); i++) {
            var layer = layers[i];
            var top = layer[0] as Number;
            dc.setClip(x - colonHalf, top, CLOCK_RIGHT - x + colonHalf + 1, (layer[1] as Number) - top);
            text(dc, x, Layout.CLOCK_Y, FONT_CLOCK, ":", layer[2] as Number, Graphics.TEXT_JUSTIFY_CENTER);
            text(dc, x + colonHalf, Layout.CLOCK_Y, FONT_CLOCK, minutes, layer[2] as Number, Graphics.TEXT_JUSTIFY_LEFT);
        }
        dc.clearClip();
        dc.setColor(Palette.BLACK, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < Layout.CUT_LINES.size(); i++) {
            dc.fillRectangle(CLOCK_LEFT, (Layout.CUT_LINES[i] as Number) - 1, CLOCK_RIGHT - CLOCK_LEFT, 2);
        }
    }

    private function drawSun(dc as Graphics.Dc, data as FaceData) as Void {
        var x = Layout.SUN_X;
        var event = data.now == null ? null : Rules.nextSunEvent(data.now as Number, data.sunriseToday, data.sunsetToday, data.sunriseTomorrow);
        if (event == null) {
            Icons.sun(dc, x, Layout.SUN_TIME_Y - 20, true, Palette.GREY_3);
            text(dc, x, Layout.SUN_TIME_Y, FONT_MEDIUM, Rules.DASH, Palette.WHITE, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }
        var isSunrise = event[1] as Boolean;
        var seconds = (event[0] as Number) - (data.midnight as Number);
        var minuteOfDay = (seconds / 60) % (24 * 60);
        Icons.sun(dc, x, Layout.SUN_TIME_Y - 20, isSunrise, Palette.TERRACOTTA);
        text(dc, x, Layout.SUN_TIME_Y, FONT_MEDIUM, Rules.formatClock(minuteOfDay / 60, minuteOfDay % 60, data.is24h), Palette.WHITE, Graphics.TEXT_JUSTIFY_CENTER);
        text(dc, x, Layout.SUN_LABEL_Y, FONT_LABEL, WatchUi.loadResource(Rules.sunLabel(isSunrise)) as String, Palette.GREY_2, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawMountain(dc as Graphics.Dc, data as FaceData, level as Rules.Level, accent as Number) as Void {
        var x0 = Layout.CHART_X0;
        var width = Layout.CHART_X1 - x0;
        dotted(dc, x0, Layout.CHART_X1, Layout.CHART_Y_TOP, Palette.GREY_4);
        var outline = Layout.mountainOutline(data.bodyBatteryHistory);
        if (outline.size() < 3) {
            return;
        }
        var bands = Palette.bodyBatteryBands(level);
        var bottom = Layout.CHART_Y_BASE;
        for (var band = 0; band < 4; band++) {
            var top = Layout.bandTop(band);
            dc.setClip(x0, top, width + 1, bottom - top + 1);
            dc.setColor(bands[3 - band], Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(outline as Array<[Numeric, Numeric]>);
            bottom = top;
        }
        dc.clearClip();

        // The ridge is the outline without its two base corners.
        dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        for (var i = 0; i + 1 < outline.size() - 2; i++) {
            dc.drawLine(outline[i][0] as Number, outline[i][1] as Number, outline[i + 1][0] as Number, outline[i + 1][1] as Number);
        }
        dc.setPenWidth(1);

        var marker = Layout.nowMarker(data.bodyBatteryHistory);
        if (marker != null) {
            var mx = marker[0] as Number;
            var my = marker[1] as Number;
            dc.setColor(Palette.WHITE, Graphics.COLOR_TRANSPARENT);
            for (var y = my + 6; y < Layout.CHART_Y_BASE; y += 4) {
                dc.drawLine(mx, y, mx, y + 2);
            }
            dc.setColor(accent, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(mx, my, 6);
            dc.setColor(Palette.WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(mx, my, 3);
        }
    }

    private function drawAxis(dc as Graphics.Dc, data as FaceData) as Void {
        var y = Layout.AXIS_BAR_Y;
        dc.setColor(Palette.GREY_4, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(Layout.CHART_X0, y, Layout.CHART_X1 - Layout.CHART_X0, 3);
        if (data.midnight != null) {
            var bar = Layout.daylightBar(data.sunriseToday, data.sunsetToday, data.midnight as Number);
            if (bar != null) {
                dc.setColor(Palette.TERRACOTTA, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(bar[0], y, bar[1] - bar[0], 3);
            }
        }
        for (var hour = 6; hour <= 18; hour += 6) {
            text(dc, Layout.timeToX(hour * 3600), Layout.AXIS_LABEL_Y, FONT_LABEL, hour.toString(), Palette.GREY_3, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    // Compass degrees (0 at the top, clockwise) to drawArc degrees (0 at three o'clock,
    // counter-clockwise).
    private function toArcDegrees(compass as Float) as Float {
        var deg = 90.0 - compass;
        return deg < 0.0 ? deg + 360.0 : deg;
    }

    private function dotted(dc as Graphics.Dc, x0 as Number, x1 as Number, y as Number, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        for (var x = x0; x <= x1; x += 4) {
            dc.drawPoint(x, y);
        }
    }

    // Draws text with its baseline at y.
    private function text(dc as Graphics.Dc, x as Number, baseline as Number, font as Graphics.FontType, value as String, colour as Number, justify as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, baseline - Graphics.getFontAscent(font), font, value, justify);
    }

    // Draws left-aligned text with its baseline at y and returns the x after it.
    private function textRun(dc as Graphics.Dc, x as Number, baseline as Number, font as Graphics.FontType, value as String, colour as Number) as Number {
        text(dc, x, baseline, font, value, colour, Graphics.TEXT_JUSTIFY_LEFT);
        return x + dc.getTextWidthInPixels(value, font);
    }
}
