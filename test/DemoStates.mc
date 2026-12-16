import Toybox.Lang;

// Fixed snapshots for the renderer test and the demo build: the mock-up's example values at
// 19:02 and the five variations of plan Task 5. Debug builds only.
(:debug)
module DemoStates {
    const NAMES = ["all", "noweather", "nohistory", "battery9", "bb40", "bb20"];
    const MIDNIGHT = 1797379200;
    const NOW_SECONDS = 68520; // 19:02
    const NEWEST_BUCKET = 38; // 19:00–19:29

    function get(name as String) as FaceData {
        var d = new FaceData();
        d.midnight = MIDNIGHT;
        d.now = MIDNIGHT + NOW_SECONDS;
        d.hour = 19;
        d.minute = 2;
        d.weekday = "Tue";
        d.day = 15;
        d.month = "Dec";
        d.is24h = true;
        d.batteryPercent = name.equals("battery9") ? 9 : 89;
        if (!name.equals("noweather")) {
            d.conditionCode = 20; // cloudy
            d.temperature = 4;
            d.temperatureLow = 1;
        }
        d.sunriseToday = MIDNIGHT + 27600; // 07:40
        d.sunsetToday = MIDNIGHT + 58800; // 16:20
        d.sunriseTomorrow = MIDNIGHT + 86400 + 27660; // 07:41
        d.altitude = 424;
        d.heartRate = 61;
        d.stress = 24;
        d.steps = 8412;
        d.calories = 2130;
        if (!name.equals("nohistory")) {
            var current = name.equals("bb40") ? 40 : (name.equals("bb20") ? 20 : 68);
            d.bodyBattery = current;
            d.bodyBatteryHistory = history(current);
        }
        return d;
    }

    // Recharge overnight to a peak at 07:00, then drain to the current value, scaled so the
    // newest bucket equals current.
    function history(current as Number) as Array<Array> {
        var buckets = [] as Array<Array>;
        for (var i = 0; i <= NEWEST_BUCKET; i++) {
            var shape = i <= 14 ? 22 + (63 * i) / 14 : 85 - (17 * (i - 14)) / (NEWEST_BUCKET - 14);
            buckets.add([i, (shape * current) / 68]);
        }
        return buckets;
    }
}
