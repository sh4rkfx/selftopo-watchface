import Toybox.Lang;
import Toybox.System;
import Toybox.Test;
import Toybox.Time;

const D_MIDNIGHT = 1797379200;

// #22-AC1 | Given the watch in any state | When the provider reads a snapshot | Then the snapshot holds the current hour and minute
(:test)
function providerReadsClock(logger as Test.Logger) as Boolean {
    var data = new DataProvider().read();
    var clock = System.getClockTime();
    Test.assertMessage(data.hour == clock.hour, "hour " + data.hour + " vs " + clock.hour);
    Test.assert(data.minute != null && (data.minute as Number) >= 0 && (data.minute as Number) <= 59);
    return true;
}

// #22-AC2 | Given the watch's Body Battery history | When it is read since midnight | Then no returned sample is older than midnight
(:test)
function historySinceMidnight(logger as Test.Logger) as Boolean {
    var midnight = Time.today().value();
    var samples = DataProvider.bodyBatterySince(midnight);
    logger.debug("samples since midnight: " + samples.size());
    for (var i = 0; i < samples.size(); i++) {
        Test.assert((samples[i][0] as Number) >= midnight);
    }
    return true;
}

// #22-AC3 | Given newest-first samples with null values, values outside 0–100 and a value of 87.6 | When the current value is taken | Then it is the newest valid sample, rounded to 88
(:test)
function newestValidSample(logger as Test.Logger) as Boolean {
    var samples = [[D_MIDNIGHT + 300, null], [D_MIDNIGHT + 200, 120], [D_MIDNIGHT + 100, 87.6], [D_MIDNIGHT, 50]];
    Test.assertMessage(Rules.newestValid(samples) == 88, "got " + Rules.newestValid(samples));
    Test.assert(Rules.newestValid([[D_MIDNIGHT, null]]) == null);
    return true;
}

// #22-AC4 | Given 20 °C | When it is converted for statute and for metric units | Then the results are 68 and 20
(:test)
function temperatureUnits(logger as Test.Logger) as Boolean {
    Test.assert(Rules.temperatureFor(20, System.UNIT_STATUTE) == 68);
    Test.assert(Rules.temperatureFor(20.0, System.UNIT_METRIC) == 20);
    Test.assert(Rules.temperatureFor(null, System.UNIT_METRIC) == null);
    return true;
}

// #22-AC5 | Given an altitude of 1000 m | When it is converted for statute and for metric units | Then the results are 3281 and 1000
(:test)
function altitudeUnits(logger as Test.Logger) as Boolean {
    Test.assert(Rules.altitudeFor(1000.0, System.UNIT_STATUTE) == 3281);
    Test.assert(Rules.altitudeFor(1000, System.UNIT_METRIC) == 1000);
    Test.assert(Rules.altitudeFor(null, System.UNIT_METRIC) == null);
    return true;
}

// #22-AC6 | Given a sunrise complication value of 27660 seconds and midnight | When it is turned into sun times | Then today's sunrise is midnight plus 27660 seconds and tomorrow's is one day later
(:test)
function sunTimesFromComplication(logger as Test.Logger) as Boolean {
    Test.assert(Rules.sunTime(27660, D_MIDNIGHT) == D_MIDNIGHT + 27660);
    Test.assert(Rules.sunTime(27660, D_MIDNIGHT + 86400) == D_MIDNIGHT + 86400 + 27660);
    Test.assert(Rules.sunTime(null, D_MIDNIGHT) == null);
    return true;
}
