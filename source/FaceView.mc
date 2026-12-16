import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Until the renderer exists, the face prints the snapshot as text so each value can be checked.
class FaceView extends WatchUi.WatchFace {
    private var _provider as DataProvider = new DataProvider();

    function initialize() {
        WatchFace.initialize();
    }

    // Formats hour and minute as HH:MM with two digits each.
    static function timeText(hour as Number, minute as Number) as String {
        return hour.format("%02d") + ":" + minute.format("%02d");
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var d = _provider.read();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var clock = Rules.formatClock(d.hour as Number, d.minute as Number, d.is24h);
        dc.drawText(130, 40, Graphics.FONT_NUMBER_MEDIUM, clock, Graphics.TEXT_JUSTIFY_CENTER);
        var sun = Rules.nextSunEvent(d.now as Number, d.sunriseToday, d.sunsetToday, d.sunriseTomorrow);
        var lines = [
            d.weekday + " " + Rules.dash(d.day) + " " + d.month + "  bat " + Rules.dash(d.batteryPercent),
            "wx " + Rules.dash(d.conditionCode) + " " + Rules.dash(d.temperature) + "/" + Rules.dash(d.temperatureLow) + "  alt " + Rules.dash(d.altitude),
            "sun " + (sun == null ? Rules.DASH : (((sun as Array)[1] as Boolean) ? "rise " : "set ") + (((sun as Array)[0] as Number) - (d.midnight as Number)) / 60 + "min"),
            "bb " + Rules.dash(d.bodyBattery) + " (" + d.bodyBatteryHistory.size() + " pts)  hr " + Rules.dash(d.heartRate),
            "stress " + Rules.dash(d.stress) + "  steps " + Rules.dash(d.steps) + "  kcal " + Rules.dash(d.calories)
        ];
        for (var i = 0; i < lines.size(); i++) {
            dc.drawText(130, 100 + i * 24, Graphics.FONT_XTINY, lines[i], Graphics.TEXT_JUSTIFY_CENTER);
        }
    }
}
