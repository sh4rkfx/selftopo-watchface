import Toybox.Lang;
import Toybox.Test;

// Midnight of an arbitrary day and the sun times used by the sun tests, in epoch seconds.
const T_MIDNIGHT = 1797379200;
const T_RISE = T_MIDNIGHT + 7 * 3600 + 41 * 60;
const T_SET = T_MIDNIGHT + 16 * 3600 + 18 * 60;
const T_RISE_TOMORROW = T_MIDNIGHT + 86400 + 7 * 3600 + 42 * 60;

function assertSunEvent(event as Array?, time as Number, isSunrise as Boolean) as Void {
    Test.assert(event != null);
    Test.assertMessage(((event as Array)[0] as Number) == time, "unexpected sun event time");
    Test.assertMessage(((event as Array)[1] as Boolean) == isSunrise, "unexpected sun event kind");
}

// Compares nullable values, which Test.assertEqual does not accept under strict type checking.
function assertSame(actual as Object?, expected as Object?) as Void {
    Test.assertMessage(actual == expected, "expected " + expected + ", got " + actual);
}

// #14-AC1 | Given Body Battery values 0, 4, 25, 26, 50, 51, 75, 76 and 100 | When their level is computed | Then each gets the level of its range
(:test)
function bodyBatteryLevelBoundaries(logger as Test.Logger) as Boolean {
    assertSame(Rules.bodyBatteryLevel(0), Rules.LEVEL_1);
    assertSame(Rules.bodyBatteryLevel(4), Rules.LEVEL_1);
    assertSame(Rules.bodyBatteryLevel(25), Rules.LEVEL_1);
    assertSame(Rules.bodyBatteryLevel(26), Rules.LEVEL_2);
    assertSame(Rules.bodyBatteryLevel(50), Rules.LEVEL_2);
    assertSame(Rules.bodyBatteryLevel(51), Rules.LEVEL_3);
    assertSame(Rules.bodyBatteryLevel(75), Rules.LEVEL_3);
    assertSame(Rules.bodyBatteryLevel(76), Rules.LEVEL_4);
    assertSame(Rules.bodyBatteryLevel(100), Rules.LEVEL_4);
    return true;
}

// #14-AC2 | Given a Body Battery value that is null, below 0 or above 100 | When its level is computed | Then there is no level
(:test)
function bodyBatteryLevelOutOfRange(logger as Test.Logger) as Boolean {
    Test.assert(Rules.bodyBatteryLevel(null) == null);
    Test.assert(Rules.bodyBatteryLevel(-1) == null);
    Test.assert(Rules.bodyBatteryLevel(101) == null);
    Test.assert(Rules.sanitize(-1) == null);
    Test.assert(Rules.sanitize(101) == null);
    assertSame(Rules.sanitize(0), 0);
    assertSame(Rules.sanitize(100), 100);
    return true;
}

// #14-AC3 | Given stress values 0, 25, 26, 50, 51, 75, 76 and 100 | When their level is computed | Then each gets the level of its range
(:test)
function stressLevelBoundaries(logger as Test.Logger) as Boolean {
    assertSame(Rules.stressLevel(0), Rules.LEVEL_1);
    assertSame(Rules.stressLevel(25), Rules.LEVEL_1);
    assertSame(Rules.stressLevel(26), Rules.LEVEL_2);
    assertSame(Rules.stressLevel(50), Rules.LEVEL_2);
    assertSame(Rules.stressLevel(51), Rules.LEVEL_3);
    assertSame(Rules.stressLevel(75), Rules.LEVEL_3);
    assertSame(Rules.stressLevel(76), Rules.LEVEL_4);
    assertSame(Rules.stressLevel(100), Rules.LEVEL_4);
    return true;
}

// #14-AC4 | Given a stress value that is null, below 0 or above 100 | When its level is computed | Then there is no level
(:test)
function stressLevelOutOfRange(logger as Test.Logger) as Boolean {
    Test.assert(Rules.stressLevel(null) == null);
    Test.assert(Rules.stressLevel(-1) == null);
    Test.assert(Rules.stressLevel(101) == null);
    return true;
}

// #14-AC5 | Given a watch battery of 0, 1, 50, 89 and 100 percent | When the lit arc segments are counted | Then the counts are 0, 0, 18, 32 and 36
(:test)
function litSegmentsPerPercent(logger as Test.Logger) as Boolean {
    Test.assertEqual(Rules.litSegments(0), 0);
    Test.assertEqual(Rules.litSegments(1), 0);
    Test.assertEqual(Rules.litSegments(50), 18);
    Test.assertEqual(Rules.litSegments(89), 32);
    Test.assertEqual(Rules.litSegments(100), 36);
    return true;
}

// #14-AC6 | Given no watch battery value | When the lit arc segments are counted | Then the count is 0
(:test)
function litSegmentsWithoutValue(logger as Test.Logger) as Boolean {
    Test.assertEqual(Rules.litSegments(null), 0);
    return true;
}

// #14-AC7 | Given a watch battery of 10, 11 percent or no value | When the critical state is checked | Then only 10 percent is critical
(:test)
function batteryCriticalAtTenPercent(logger as Test.Logger) as Boolean {
    Test.assertEqual(Rules.batteryCritical(10), true);
    Test.assertEqual(Rules.batteryCritical(11), false);
    Test.assertEqual(Rules.batteryCritical(null), false);
    return true;
}

// #14-AC8 | Given a time before today's sunrise | When the next sun event is chosen | Then it is today's sunrise
(:test)
function nextSunEventBeforeSunrise(logger as Test.Logger) as Boolean {
    assertSunEvent(Rules.nextSunEvent(T_MIDNIGHT + 6 * 3600, T_RISE, T_SET, T_RISE_TOMORROW), T_RISE, true);
    return true;
}

// #14-AC9 | Given a time between today's sunrise and sunset | When the next sun event is chosen | Then it is today's sunset
(:test)
function nextSunEventDuringDay(logger as Test.Logger) as Boolean {
    assertSunEvent(Rules.nextSunEvent(T_MIDNIGHT + 12 * 3600, T_RISE, T_SET, T_RISE_TOMORROW), T_SET, false);
    return true;
}

// #14-AC10 | Given a time after today's sunset | When the next sun event is chosen | Then it is tomorrow's sunrise
(:test)
function nextSunEventAfterSunset(logger as Test.Logger) as Boolean {
    assertSunEvent(Rules.nextSunEvent(T_MIDNIGHT + 17 * 3600, T_RISE, T_SET, T_RISE_TOMORROW), T_RISE_TOMORROW, true);
    return true;
}

// #14-AC11 | Given no sun times | When the next sun event is chosen | Then there is none
(:test)
function nextSunEventWithoutData(logger as Test.Logger) as Boolean {
    Test.assert(Rules.nextSunEvent(T_MIDNIGHT + 6 * 3600, null, null, null) == null);
    return true;
}

// #14-AC12 | Given the 24-hour setting and the times 19:02 and 00:30 | When the clock is formatted | Then the texts are 19:02 and 00:30
(:test)
function formatClock24h(logger as Test.Logger) as Boolean {
    Test.assertEqual(Rules.formatClock(19, 2, true), "19:02");
    Test.assertEqual(Rules.formatClock(0, 30, true), "00:30");
    return true;
}

// #14-AC13 | Given the 12-hour setting and the times 19:02 and 00:30 | When the clock is formatted | Then the texts are 07:02 and 12:30
(:test)
function formatClock12h(logger as Test.Logger) as Boolean {
    Test.assertEqual(Rules.formatClock(19, 2, false), "07:02");
    Test.assertEqual(Rules.formatClock(0, 30, false), "12:30");
    return true;
}

// #14-AC14 | Given the numbers 8412, 2130 and 999 and the separator . | When they are formatted | Then the texts are 8.412, 2.130 and 999
(:test)
function formatThousandsWithSeparator(logger as Test.Logger) as Boolean {
    Test.assertEqual(Rules.formatThousands(8412, "."), "8.412");
    Test.assertEqual(Rules.formatThousands(2130, "."), "2.130");
    Test.assertEqual(Rules.formatThousands(999, "."), "999");
    return true;
}

// #14-AC15 | Given a missing number | When it is formatted | Then the text is a dash
(:test)
function formatMissingAsDash(logger as Test.Logger) as Boolean {
    Test.assertEqual(Rules.formatThousands(null, "."), "–");
    Test.assertEqual(Rules.dash(null), "–");
    Test.assertEqual(Rules.dash(42), "42");
    return true;
}
