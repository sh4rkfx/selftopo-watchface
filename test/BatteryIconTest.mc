import Toybox.Lang;
import Toybox.Test;

// #45-AC1 | Given a battery of 0 %, 9 %, 50 %, 100 % and no value | When the fill of the battery icon is computed | Then it is 0, 1, 5, 10 and 0 px of the 10 px inside the body
(:test)
function batteryIconFill(logger as Test.Logger) as Boolean {
    var percents = [0, 9, 50, 100, null];
    var widths = [0, 1, 5, 10, 0];
    for (var i = 0; i < percents.size(); i++) {
        var w = Layout.batteryFillWidth(percents[i] as Number?);
        Test.assertMessage(w == widths[i], percents[i] + " % fills " + w);
    }
    return true;
}

// #45-AC2 | Given the battery label at its new place, about 8 px lower than before | When its baseline is compared with the top of the clock digits | Then the baseline is y 40 and at least 4 px above the clock digits (y 46)
(:test)
function batteryLabelClearsClock(logger as Test.Logger) as Boolean {
    Test.assert(Layout.BATTERY_LABEL_Y == 40);
    Test.assert(Layout.CLOCK_Y - Layout.CLOCK_DIGIT_HEIGHT - Layout.BATTERY_LABEL_Y >= 4);
    return true;
}

// #45-AC3 | Given the battery icon | When its parts are measured | Then the body is 14 × 8 px with a 1 px outline and the terminal nub 2 × 4 px is centred on its right side
(:test)
function batteryIconShape(logger as Test.Logger) as Boolean {
    Test.assert(Layout.BATTERY_ICON_WIDTH == 14 && Layout.BATTERY_ICON_HEIGHT == 8);
    Test.assert(Layout.BATTERY_NUB_WIDTH == 2 && Layout.BATTERY_NUB_HEIGHT == 4);
    Test.assert((Layout.BATTERY_ICON_HEIGHT - Layout.BATTERY_NUB_HEIGHT) % 2 == 0);
    return true;
}
