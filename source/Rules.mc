import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Pure rules of the face: levels, battery segments, the next sun event and formats.
module Rules {
    // Level of a 0–100 value. For Body Battery LEVEL_1 is the worst, for stress it is rest.
    enum Level {
        LEVEL_1,
        LEVEL_2,
        LEVEL_3,
        LEVEL_4
    }

    const BATTERY_SEGMENTS = 36;
    const BATTERY_CRITICAL_PERCENT = 10;
    const DASH = "–";

    // A value from 0 to 100, or null when it is missing or outside that range.
    function sanitize(v as Number?) as Number? {
        if (v == null || v < 0 || v > 100) {
            return null;
        }
        return v;
    }

    // 0–25, 26–50, 51–75 and 76–100 become LEVEL_1 to LEVEL_4.
    function levelOf(v as Number?) as Level? {
        var value = sanitize(v);
        if (value == null) {
            return null;
        }
        if (value <= 25) {
            return LEVEL_1;
        }
        if (value <= 50) {
            return LEVEL_2;
        }
        if (value <= 75) {
            return LEVEL_3;
        }
        return LEVEL_4;
    }

    // Very low, low, medium, high. Values below 5 count as very low.
    function bodyBatteryLevel(v as Number?) as Level? {
        return levelOf(v);
    }

    // Rest, low, medium, high.
    function stressLevel(v as Number?) as Level? {
        return levelOf(v);
    }

    // round(percent / 100 × 36), clamped to 0–36; no value lights nothing.
    function litSegments(percent as Number?) as Number {
        if (percent == null) {
            return 0;
        }
        var p = percent < 0 ? 0 : (percent > 100 ? 100 : percent);
        return (p * BATTERY_SEGMENTS + 50) / 100;
    }

    function batteryCritical(percent as Number?) as Boolean {
        return percent != null && percent <= BATTERY_CRITICAL_PERCENT;
    }

    // The first of today's sunrise, today's sunset and tomorrow's sunrise that lies after now,
    // as [epochSeconds, isSunrise], or null. All times are epoch seconds.
    function nextSunEvent(now as Number, sunriseToday as Number?, sunsetToday as Number?, sunriseTomorrow as Number?) as Array? {
        var candidates = [[sunriseToday, true], [sunsetToday, false], [sunriseTomorrow, true]];
        for (var i = 0; i < candidates.size(); i++) {
            var time = candidates[i][0];
            if (time != null && (time as Number) > now) {
                return [time, candidates[i][1]];
            }
        }
        return null;
    }

    // HH:MM with two hour digits; the 12-hour setting maps 0 to 12 and 13–23 to 1–11.
    function formatClock(hour as Number, minute as Number, is24h as Boolean) as String {
        var h = hour;
        if (!is24h) {
            h = hour % 12;
            if (h == 0) {
                h = 12;
            }
        }
        return h.format("%02d") + ":" + minute.format("%02d");
    }

    // Whole number with a separator every three digits, or a dash when missing.
    function formatThousands(v as Number?, separator as String) as String {
        if (v == null) {
            return DASH;
        }
        var digits = (v < 0 ? -v : v).toString();
        var result = "";
        var count = 0;
        for (var i = digits.length() - 1; i >= 0; i--) {
            if (count > 0 && count % 3 == 0) {
                result = separator + result;
            }
            result = digits.substring(i, i + 1) + result;
            count++;
        }
        return v < 0 ? "-" + result : result;
    }

    // The value as text, or a dash when missing.
    function dash(v as Number?) as String {
        return v == null ? DASH : v.toString();
    }
    // A Number, Float, Long or Double rounded to a whole Number; null stays null.
    function toNumber(v as Numeric?) as Number? {
        if (v == null) {
            return null;
        }
        if (v instanceof Number) {
            return v;
        }
        return Math.round(v.toFloat()).toNumber();
    }

    // The newest valid value of newest-first samples [[epochSeconds, value?], …]: null and values
    // outside 0–100 are skipped, the result is rounded.
    function newestValid(samples as Array<Array>) as Number? {
        for (var i = 0; i < samples.size(); i++) {
            var value = sanitize(toNumber(samples[i][1] as Numeric?));
            if (value != null) {
                return value;
            }
        }
        return null;
    }

    // Celsius to the device's temperature unit, rounded.
    function temperatureFor(celsius as Numeric?, units as System.UnitsSystem) as Number? {
        if (celsius == null) {
            return null;
        }
        if (units == System.UNIT_STATUTE) {
            return toNumber(celsius.toFloat() * 9.0 / 5.0 + 32.0);
        }
        return toNumber(celsius);
    }

    // Meters to the device's elevation unit, rounded.
    function altitudeFor(meters as Numeric?, units as System.UnitsSystem) as Number? {
        if (meters == null) {
            return null;
        }
        if (units == System.UNIT_STATUTE) {
            return toNumber(meters.toFloat() * 3.28084);
        }
        return toNumber(meters);
    }

    // A sun complication value (seconds since local midnight) as epoch seconds on the day that
    // starts at midnight.
    function sunTime(secondsSinceMidnight as Number?, midnight as Number) as Number? {
        return secondsSinceMidnight == null ? null : midnight + secondsSinceMidnight;
    }

    // The seven weather icons of version 1.
    enum WeatherIcon {
        ICON_CLEAR,
        ICON_PARTLY_CLOUDY,
        ICON_CLOUDY,
        ICON_RAIN,
        ICON_SNOW,
        ICON_THUNDERSTORM,
        ICON_FOG
    }

    // Icon per Weather.CONDITION_* code 0–53, in code order.
    const WEATHER_ICONS = [
        ICON_CLEAR, ICON_PARTLY_CLOUDY, ICON_CLOUDY, ICON_RAIN, ICON_SNOW, // 0–4
        ICON_CLOUDY, ICON_THUNDERSTORM, ICON_SNOW, ICON_FOG, ICON_FOG, // 5–9
        ICON_SNOW, ICON_RAIN, ICON_THUNDERSTORM, ICON_RAIN, ICON_RAIN, // 10–14
        ICON_RAIN, ICON_SNOW, ICON_SNOW, ICON_SNOW, ICON_SNOW, // 15–19
        ICON_CLOUDY, ICON_SNOW, ICON_PARTLY_CLOUDY, ICON_CLEAR, ICON_RAIN, // 20–24
        ICON_RAIN, ICON_RAIN, ICON_RAIN, ICON_THUNDERSTORM, ICON_FOG, // 25–29
        ICON_FOG, ICON_RAIN, ICON_THUNDERSTORM, ICON_FOG, ICON_SNOW, // 30–34
        ICON_FOG, ICON_THUNDERSTORM, ICON_FOG, ICON_FOG, ICON_FOG, // 35–39
        ICON_CLEAR, ICON_THUNDERSTORM, ICON_THUNDERSTORM, ICON_SNOW, ICON_SNOW, // 40–44
        ICON_RAIN, ICON_SNOW, ICON_SNOW, ICON_SNOW, ICON_RAIN, // 45–49
        ICON_SNOW, ICON_SNOW, ICON_PARTLY_CLOUDY, ICON_CLOUDY // 50–53
    ];

    // Icon for a weather condition code; null or an unknown code gives no icon.
    function weatherIcon(code as Number?) as Number? {
        if (code == null || code < 0 || code >= WEATHER_ICONS.size()) {
            return null;
        }
        return WEATHER_ICONS[code] as Number;
    }

    // Label of the next sun event.
    function sunLabel(isSunrise as Boolean) as ResourceId {
        return isSunrise ? Rez.Strings.Sunrise : Rez.Strings.Sunset;
    }

    // Thousands separator for the device language: "." for German, "," otherwise.
    function thousandsSeparator(language as System.Language) as String {
        return language == System.LANGUAGE_DEU ? "." : ",";
    }
}
