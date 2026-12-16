import Toybox.Lang;

// Geometry of the face on the 260 × 260 fēnix 7 display, from the spec's layout table.
// Positions are targets; they may shift by a few pixels for real font metrics.
module Layout {
    // Mountain chart: x spans 24 hours, y spans Body Battery 0–100.
    const CHART_X0 = 27;
    const CHART_X1 = 234;
    const CHART_Y_TOP = 127;
    const CHART_Y_BASE = 199;
    const SECONDS_PER_DAY = 86400;
    const BUCKET_SECONDS = 1800;

    // Watch: battery arc and label.
    const BATTERY_ARC_RADIUS = 121;
    const BATTERY_ARC_WIDTH = 7;
    const BATTERY_ARC_FROM_DEG = 318;
    const BATTERY_ARC_TO_DEG = 42;
    const BATTERY_LABEL_Y = 40; // spec 32 until 16 Dec 2026; lower and smaller, clear of the clock
    // Battery icon: body with a 1 px outline and a 1 px gap around the fill, terminal nub on the right.
    const BATTERY_ICON_WIDTH = 14;
    const BATTERY_ICON_HEIGHT = 8;
    const BATTERY_NUB_WIDTH = 2;
    const BATTERY_NUB_HEIGHT = 4;
    const BATTERY_FILL_MAX = 10; // BATTERY_ICON_WIDTH minus outline and gap on both sides

    // Time: date column, clock, sun column.
    const DATE_X = 45;
    const DATE_WEEKDAY_Y = 64;
    const DATE_DAY_Y = 86;
    const DATE_MONTH_Y = 98;
    const CLOCK_X = 130;
    const CLOCK_Y = 90;
    const SUN_X = 215;
    const SUN_ICON_Y = 66;
    const SUN_TIME_Y = 86;
    const SUN_LABEL_Y = 98;

    // Outside: weather and altitude.
    const WEATHER_X = 74;
    const ALTITUDE_X = 140;
    const OUTSIDE_Y = 118; // spec 113 until 16 Dec 2026; lower so the lowered sun label clears it

    // Body: time axis and vitals column.
    const AXIS_BAR_Y = 200; // spec 202: directly under the mountain so the 4 px bar clears the labels
    const SMALL_DIGIT_HEIGHT = 11; // cap height of the digits11 font
    const AXIS_BAR_HEIGHT = 4;
    const AXIS_LABEL_Y = 216; // spec 213: hour labels in the 11 px digit font below the bar
    const VITALS_ICON_X = 202;
    const VITALS_VALUE_X = 221;
    const VITALS_Y = [143, 165, 186];

    // Activity: steps and calories.
    const ACTIVITY_Y = 233;

    // Seconds since midnight (0–86400) to an x position on the chart, truncated to whole pixels.
    function timeToX(secondsSinceMidnight as Number) as Number {
        return CHART_X0 + (secondsSinceMidnight * (CHART_X1 - CHART_X0)) / SECONDS_PER_DAY;
    }

    // Body Battery 0–100 to a y position on the chart.
    function bbToY(value as Number) as Number {
        return CHART_Y_BASE - (value * (CHART_Y_BASE - CHART_Y_TOP) + 50) / 100;
    }

    function bucketCentreX(index as Number) as Number {
        return timeToX(index * BUCKET_SECONDS + BUCKET_SECONDS / 2);
    }

    // Polygon of the mountain: one ridge point per bucket at its centre, then the base corners
    // under the last and the first ridge point. At most 48 + 2 points; empty for no buckets.
    function mountainOutline(buckets as Array<Array>) as Array<Array> {
        var points = [];
        if (buckets.size() == 0) {
            return points;
        }
        for (var i = 0; i < buckets.size(); i++) {
            points.add([bucketCentreX(buckets[i][0] as Number), bbToY(buckets[i][1] as Number)]);
        }
        points.add([bucketCentreX(buckets[buckets.size() - 1][0] as Number), CHART_Y_BASE]);
        points.add([bucketCentreX(buckets[0][0] as Number), CHART_Y_BASE]);
        return points;
    }

    // [x, y] of the newest bucket on the ridge, or null without buckets.
    function nowMarker(buckets as Array<Array>) as Array? {
        if (buckets.size() == 0) {
            return null;
        }
        var newest = buckets[buckets.size() - 1];
        return [bucketCentreX(newest[0] as Number), bbToY(newest[1] as Number)];
    }

    // Battery arc as [from, fillEnd, to] in compass degrees (0 at the top, clockwise): the arc runs
    // from BATTERY_ARC_FROM_DEG over the top to BATTERY_ARC_TO_DEG; it is filled from its start
    // to fillEnd. No value counts as empty.
    function batteryArc(percent as Number?) as Array<Float> {
        var p = percent == null ? 0 : (percent < 0 ? 0 : (percent > 100 ? 100 : percent));
        var span = (360 - BATTERY_ARC_FROM_DEG + BATTERY_ARC_TO_DEG).toFloat();
        var from = BATTERY_ARC_FROM_DEG.toFloat();
        return [from, wrapDegrees(from + span * p / 100.0), BATTERY_ARC_TO_DEG.toFloat()];
    }

    function wrapDegrees(deg as Float) as Float {
        return deg >= 360.0 ? deg - 360.0 : deg;
    }

    // The clock digits span CLOCK_DIGIT_HEIGHT above the baseline.
    const CLOCK_DIGIT_HEIGHT = 44;

    // Upper edge of Body Battery band i (0 is the bottom band, 25 points each).
    function bandTop(index as Number) as Number {
        return bbToY((index + 1) * 25);
    }

    // Daylight bar on the time axis as [x0, x1], or null when a sun time is missing.
    function daylightBar(sunrise as Number?, sunset as Number?, midnight as Number) as Array<Number>? {
        if (sunrise == null || sunset == null) {
            return null;
        }
        return [timeToX(clampDay(sunrise - midnight)), timeToX(clampDay(sunset - midnight))];
    }

    function clampDay(seconds as Number) as Number {
        return seconds < 0 ? 0 : (seconds > SECONDS_PER_DAY ? SECONDS_PER_DAY : seconds);
    }

    // Left edge of the altitude group: its layout position, or ALTITUDE_GAP after the weather
    // text when wide temperatures (Fahrenheit, below zero) reach further.
    const ALTITUDE_GAP = 6;

    function altitudeX(weatherEnd as Number) as Number {
        var after = weatherEnd + ALTITUDE_GAP;
        return after > ALTITUDE_X ? after : ALTITUDE_X;
    }

    // Width of the fill inside the battery icon, rounded; no value counts as empty.
    function batteryFillWidth(percent as Number?) as Number {
        var p = percent == null ? 0 : (percent < 0 ? 0 : (percent > 100 ? 100 : percent));
        return (p * BATTERY_FILL_MAX + 50) / 100;
    }

    // Steps and calories as a pair centred on the face: [steps icon, steps text, calories icon,
    // calories text] x positions for the given text widths. Icons are 14 px, 5 px from their text;
    // ACTIVITY_GAP separates the two groups.
    const ACTIVITY_ICON = 14;
    const ACTIVITY_ICON_GAP = 5;
    const ACTIVITY_GAP = 14;

    function activityPlaces(stepsWidth as Number, caloriesWidth as Number) as Array<Number> {
        var group = ACTIVITY_ICON + ACTIVITY_ICON_GAP;
        var total = group + stepsWidth + ACTIVITY_GAP + group + caloriesWidth;
        var x = 130 - total / 2;
        var caloriesX = x + group + stepsWidth + ACTIVITY_GAP;
        return [x, x + group, caloriesX, caloriesX + group];
    }
}
