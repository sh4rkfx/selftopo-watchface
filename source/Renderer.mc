import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Draws the five groups of the face from one snapshot. Positions come from Layout, colours
// from Palette, mapped to the display with Palette.device. Digits and icons use the bitmap
// fonts in resources/fonts; labels and units use the system font.
class Renderer {
    private const CENTRE = 130;
    private const FONT_LABEL = Graphics.FONT_XTINY;
    private const CLOCK_LEFT = 62;
    private const CLOCK_RIGHT = 198;
    private const ICON = 14;

    private var _clock as Graphics.FontType;
    private var _medium as Graphics.FontType;
    private var _small as Graphics.FontType;
    private var _icons as Graphics.FontType;

    function initialize() {
        _clock = WatchUi.loadResource(Rez.Fonts.Digits44) as Graphics.FontType;
        _medium = WatchUi.loadResource(Rez.Fonts.Digits15) as Graphics.FontType;
        _small = WatchUi.loadResource(Rez.Fonts.Digits11) as Graphics.FontType;
        _icons = WatchUi.loadResource(Rez.Fonts.Icons14) as Graphics.FontType;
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

    // Battery arc (filled and empty part) and label.
    function drawWatch(dc as Graphics.Dc, data as FaceData) as Void {
        var arc = Layout.batteryArc(data.batteryPercent);
        var from = toArcDegrees(arc[0]);
        var fillEnd = toArcDegrees(arc[1]);
        var to = toArcDegrees(arc[2]);
        dc.setPenWidth(Layout.BATTERY_ARC_WIDTH);
        if (fillEnd != to) {
            ink(dc, Palette.GREY_4);
            dc.drawArc(CENTRE, CENTRE, Layout.BATTERY_ARC_RADIUS, Graphics.ARC_CLOCKWISE, fillEnd, to);
        }
        if (fillEnd != from) {
            ink(dc, Palette.batteryLit(data.batteryPercent));
            dc.drawArc(CENTRE, CENTRE, Layout.BATTERY_ARC_RADIUS, Graphics.ARC_CLOCKWISE, from, fillEnd);
        }
        dc.setPenWidth(1);

        drawBatteryLabel(dc, data.batteryPercent);
    }

    // Battery icon (body, nub, fill by percent) and the percent in the small digits, centred.
    private function drawBatteryLabel(dc as Graphics.Dc, percent as Number?) as Void {
        var label = Rules.dash(percent) + "%";
        var iconWidth = Layout.BATTERY_ICON_WIDTH + Layout.BATTERY_NUB_WIDTH;
        var x = CENTRE - (iconWidth + 4 + dc.getTextWidthInPixels(label, _small)) / 2;
        var baseline = Layout.BATTERY_LABEL_Y;
        var top = baseline - Layout.SMALL_DIGIT_HEIGHT + (Layout.SMALL_DIGIT_HEIGHT - Layout.BATTERY_ICON_HEIGHT) / 2;
        ink(dc, Palette.GREY_1);
        dc.drawRectangle(x, top, Layout.BATTERY_ICON_WIDTH, Layout.BATTERY_ICON_HEIGHT);
        dc.fillRectangle(x + Layout.BATTERY_ICON_WIDTH, top + (Layout.BATTERY_ICON_HEIGHT - Layout.BATTERY_NUB_HEIGHT) / 2, Layout.BATTERY_NUB_WIDTH, Layout.BATTERY_NUB_HEIGHT);
        var fill = Layout.batteryFillWidth(percent);
        if (fill > 0) {
            ink(dc, Palette.batteryLit(percent));
            dc.fillRectangle(x + 2, top + 2, fill, Layout.BATTERY_ICON_HEIGHT - 4);
        }
        text(dc, x + iconWidth + 4, baseline, _small, label, Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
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
        var weather = Rules.weatherIcon(data.conditionCode);
        if (weather != null) {
            icon(dc, Layout.WEATHER_X, y, Icons.weatherGlyph(weather), Palette.GREY_2);
        }
        var x = textRun(dc, Layout.WEATHER_X + ICON + 5, y, _medium, Rules.dash(data.temperature) + "°", Palette.WHITE);
        x = textRun(dc, x + 4, y, _small, Rules.dash(data.temperatureLow) + "°", Palette.GREY_3);

        var altitudeX = Layout.altitudeX(x);
        icon(dc, altitudeX, y, Icons.glyph(Icons.ROLE_MOUNTAIN), Palette.GREY_2);
        x = textRun(dc, altitudeX + ICON + 5, y, _medium, Rules.dash(data.altitude), Palette.WHITE);
        textRun(dc, x + 3, y, FONT_LABEL, data.altitudeStatute ? "ft" : "m", Palette.GREY_3);
    }

    // Mountain, time axis and vitals.
    function drawBody(dc as Graphics.Dc, data as FaceData) as Void {
        var level = Rules.bodyBatteryLevel(data.bodyBattery);
        var accent = level == null ? Palette.GREY_3 : Palette.bodyBatteryAccent(level);
        drawMountain(dc, data, level == null ? Rules.LEVEL_4 : level, accent);
        drawAxis(dc, data);

        var ys = Layout.VITALS_Y;
        var x = Layout.VITALS_ICON_X;
        var valueX = Layout.VITALS_VALUE_X;
        var stateColour = Palette.bodyBatteryColour(data.bodyBattery);
        icon(dc, x, ys[0] as Number, Icons.glyph(Icons.ROLE_BOLT), stateColour);
        text(dc, valueX, ys[0] as Number, _medium, Rules.dash(data.bodyBattery), stateColour, Graphics.TEXT_JUSTIFY_LEFT);
        icon(dc, x, ys[1] as Number, Icons.glyph(Icons.ROLE_HEART), Palette.HEART);
        text(dc, valueX, ys[1] as Number, _medium, Rules.dash(data.heartRate), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
        icon(dc, x, ys[2] as Number, Icons.glyph(Icons.ROLE_STRESS), Palette.stressIconColour(data.stress));
        text(dc, valueX, ys[2] as Number, _medium, Rules.dash(data.stress), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
    }

    // Steps and calories.
    function drawActivity(dc as Graphics.Dc, data as FaceData) as Void {
        var separator = Rules.thousandsSeparator(System.getDeviceSettings().systemLanguage);
        var y = Layout.ACTIVITY_Y;
        icon(dc, Layout.STEPS_X, y, Icons.glyph(Icons.ROLE_STEPS), Palette.TERRACOTTA);
        text(dc, Layout.STEPS_X + ICON + 5, y, _medium, Rules.formatThousands(data.steps, separator), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
        icon(dc, Layout.CALORIES_X, y, Icons.glyph(Icons.ROLE_CALORIES), Palette.TERRACOTTA);
        text(dc, Layout.CALORIES_X + ICON + 5, y, _medium, Rules.formatThousands(data.calories, separator), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawDate(dc as Graphics.Dc, data as FaceData) as Void {
        var x = Layout.DATE_X;
        var weekday = data.weekday == null ? Rules.DASH : data.weekday as String;
        var width = dc.getTextWidthInPixels(weekday, FONT_LABEL) + 12;
        var height = Graphics.getFontHeight(FONT_LABEL);
        ink(dc, Palette.PILL);
        dc.fillRoundedRectangle(x - width / 2, Layout.DATE_WEEKDAY_Y - height + 3, width, height, height / 2);
        text(dc, x, Layout.DATE_WEEKDAY_Y, FONT_LABEL, weekday, Palette.PILL_TEXT, Graphics.TEXT_JUSTIFY_CENTER);
        text(dc, x, Layout.DATE_DAY_Y, _medium, Rules.dash(data.day), Palette.WHITE, Graphics.TEXT_JUSTIFY_CENTER);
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
        var colonHalf = dc.getTextWidthInPixels(":", _clock) / 2 + 1;
        var x = Layout.CLOCK_X;
        text(dc, x - colonHalf, Layout.CLOCK_Y, _clock, hours, Palette.WHITE, Graphics.TEXT_JUSTIFY_RIGHT);
        var layers = Layout.minuteLayers();
        for (var i = 0; i < layers.size(); i++) {
            var layer = layers[i];
            var top = layer[0] as Number;
            dc.setClip(x - colonHalf, top, CLOCK_RIGHT - x + colonHalf + 1, (layer[1] as Number) - top);
            text(dc, x, Layout.CLOCK_Y, _clock, ":", layer[2] as Number, Graphics.TEXT_JUSTIFY_CENTER);
            text(dc, x + colonHalf, Layout.CLOCK_Y, _clock, minutes, layer[2] as Number, Graphics.TEXT_JUSTIFY_LEFT);
        }
        dc.clearClip();
        ink(dc, Palette.BLACK);
        for (var i = 0; i < Layout.CUT_LINES.size(); i++) {
            dc.fillRectangle(CLOCK_LEFT, (Layout.CUT_LINES[i] as Number) - 1, CLOCK_RIGHT - CLOCK_LEFT, 2);
        }
    }

    private function drawSun(dc as Graphics.Dc, data as FaceData) as Void {
        var x = Layout.SUN_X;
        var iconBaseline = Layout.SUN_TIME_Y - 20;
        var event = data.now == null ? null : Rules.nextSunEvent(data.now as Number, data.sunriseToday, data.sunsetToday, data.sunriseTomorrow);
        if (event == null) {
            icon(dc, x - ICON / 2, iconBaseline, Icons.glyph(Icons.ROLE_SUNRISE), Palette.GREY_3);
            text(dc, x, Layout.SUN_TIME_Y, _medium, Rules.DASH, Palette.WHITE, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }
        var isSunrise = event[1] as Boolean;
        var seconds = (event[0] as Number) - (data.midnight as Number);
        var minuteOfDay = (seconds / 60) % (24 * 60);
        icon(dc, x - ICON / 2, iconBaseline, Icons.glyph(isSunrise ? Icons.ROLE_SUNRISE : Icons.ROLE_SUNSET), Palette.TERRACOTTA);
        text(dc, x, Layout.SUN_TIME_Y, _medium, Rules.formatClock(minuteOfDay / 60, minuteOfDay % 60, data.is24h), Palette.WHITE, Graphics.TEXT_JUSTIFY_CENTER);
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
            ink(dc, bands[3 - band]);
            dc.fillPolygon(outline as Array<[Numeric, Numeric]>);
            bottom = top;
        }
        dc.clearClip();

        // The ridge is the outline without its two base corners.
        ink(dc, accent);
        dc.setPenWidth(2);
        for (var i = 0; i + 1 < outline.size() - 2; i++) {
            dc.drawLine(outline[i][0] as Number, outline[i][1] as Number, outline[i + 1][0] as Number, outline[i + 1][1] as Number);
        }
        dc.setPenWidth(1);

        var marker = Layout.nowMarker(data.bodyBatteryHistory);
        if (marker != null) {
            var mx = marker[0] as Number;
            var my = marker[1] as Number;
            ink(dc, Palette.WHITE);
            for (var y = my + 6; y < Layout.CHART_Y_BASE; y += 4) {
                dc.drawLine(mx, y, mx, y + 2);
            }
            ink(dc, accent);
            dc.drawCircle(mx, my, 6);
            ink(dc, Palette.WHITE);
            dc.fillCircle(mx, my, 3);
        }
    }

    private function drawAxis(dc as Graphics.Dc, data as FaceData) as Void {
        var y = Layout.AXIS_BAR_Y;
        var height = Layout.AXIS_BAR_HEIGHT;
        ink(dc, Palette.NIGHT);
        dc.fillRectangle(Layout.CHART_X0, y, Layout.CHART_X1 - Layout.CHART_X0, height);
        if (data.midnight != null) {
            var bar = Layout.daylightBar(data.sunriseToday, data.sunsetToday, data.midnight as Number);
            if (bar != null) {
                ink(dc, Palette.DAYLIGHT);
                dc.fillRectangle(bar[0], y, bar[1] - bar[0], height);
            }
        }
        for (var hour = 6; hour <= 18; hour += 6) {
            text(dc, Layout.timeToX(hour * 3600), Layout.AXIS_LABEL_Y, _small, hour.toString(), Palette.GREY_3, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    // Compass degrees (0 at the top, clockwise) to drawArc degrees (0 at three o'clock,
    // counter-clockwise).
    private function toArcDegrees(compass as Float) as Float {
        var deg = 90.0 - compass;
        return deg < 0.0 ? deg + 360.0 : deg;
    }

    private function dotted(dc as Graphics.Dc, x0 as Number, x1 as Number, y as Number, colour as Number) as Void {
        ink(dc, colour);
        for (var x = x0; x <= x1; x += 4) {
            dc.drawPoint(x, y);
        }
    }

    // Sets a palette colour, mapped to the display.
    private function ink(dc as Graphics.Dc, colour as Number) as Void {
        dc.setColor(Palette.device(colour), Graphics.COLOR_TRANSPARENT);
    }

    // Draws an icon of the icon font with its left edge at x and its bottom at baseline.
    private function icon(dc as Graphics.Dc, x as Number, baseline as Number, glyph as String, colour as Number) as Void {
        ink(dc, colour);
        dc.drawText(x, baseline - ICON, _icons, glyph, Graphics.TEXT_JUSTIFY_LEFT);
    }

    // Draws text with its baseline at y.
    private function text(dc as Graphics.Dc, x as Number, baseline as Number, font as Graphics.FontType, value as String, colour as Number, justify as Number) as Void {
        ink(dc, colour);
        dc.drawText(x, baseline - Graphics.getFontAscent(font), font, value, justify);
    }

    // Draws left-aligned text with its baseline at y and returns the x after it.
    private function textRun(dc as Graphics.Dc, x as Number, baseline as Number, font as Graphics.FontType, value as String, colour as Number) as Number {
        text(dc, x, baseline, font, value, colour, Graphics.TEXT_JUSTIFY_LEFT);
        return x + dc.getTextWidthInPixels(value, font);
    }
}
