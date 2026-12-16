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
    const BATTERY_ARC_SEGMENTS = 36;
    const BATTERY_LABEL_Y = 32;

    // Time: date column, clock, sun column.
    const DATE_X = 45;
    const DATE_WEEKDAY_Y = 58;
    const DATE_DAY_Y = 80;
    const DATE_MONTH_Y = 92;
    const CLOCK_X = 130;
    const CLOCK_Y = 90;
    const CUT_LINES = [57, 68, 79];
    const SUN_X = 215;
    const SUN_TIME_Y = 80;
    const SUN_LABEL_Y = 92;

    // Outside: weather and altitude.
    const WEATHER_X = 74;
    const ALTITUDE_X = 140;
    const OUTSIDE_Y = 113;

    // Body: time axis and vitals column.
    const AXIS_BAR_Y = 202;
    const AXIS_LABEL_Y = 213;
    const VITALS_ICON_X = 202;
    const VITALS_VALUE_X = 221;
    const VITALS_Y = [143, 165, 186];

    // Activity: steps and calories.
    const STEPS_X = 74;
    const CALORIES_X = 140;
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
}
