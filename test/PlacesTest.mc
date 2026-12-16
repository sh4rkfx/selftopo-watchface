import Toybox.Lang;
import Toybox.Test;

// #47-AC1 | Given the date | When its places are read | Then weekday, day and month sit on baselines y 64, 86 and 98, 6 px lower than before
(:test)
function datePlaces(logger as Test.Logger) as Boolean {
    Test.assert(Layout.DATE_WEEKDAY_Y == 64);
    Test.assert(Layout.DATE_DAY_Y == 86);
    Test.assert(Layout.DATE_MONTH_Y == 98);
    return true;
}

// #47-AC2 | Given the next sun event | When its places are read | Then the icon ends at y 66 and time and label sit on baselines y 86 and 98, 6 px lower than before
(:test)
function sunPlaces(logger as Test.Logger) as Boolean {
    Test.assert(Layout.SUN_ICON_Y == 66);
    Test.assert(Layout.SUN_TIME_Y == 86);
    Test.assert(Layout.SUN_LABEL_Y == 98);
    return true;
}

// #47-AC3 | Given the lowered sun label and the weather and altitude row | When they are compared | Then the label's lowest pixel (baseline plus 3 px for descenders such as the g of "Untergang") is at least 2 px above the top of the row's digits (baseline minus 15)
(:test)
function sunLabelClearsOutsideRow(logger as Test.Logger) as Boolean {
    var labelBottom = Layout.SUN_LABEL_Y + 3;
    var rowTop = Layout.OUTSIDE_Y - 15;
    Test.assertMessage(rowTop - labelBottom >= 2, "label ends at " + labelBottom + ", row starts at " + rowTop);
    return true;
}
