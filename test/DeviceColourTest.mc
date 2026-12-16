import Toybox.Lang;
import Toybox.Test;

function channel(colour as Number, shift as Number) as Number {
    return (colour >> shift) & 0xFF;
}

// 2 × red + 7 × green + blue.
function brightness(colour as Number) as Number {
    return 2 * channel(colour, 16) + 7 * channel(colour, 8) + channel(colour, 0);
}

function assertDarkerDownwards(shades as Array<Number>) as Void {
    for (var i = 0; i + 1 < shades.size(); i++) {
        Test.assertMessage(brightness(Palette.device(shades[i])) > brightness(Palette.device(shades[i + 1])), "band " + i + " not brighter than band " + (i + 1));
    }
}

// #35-AC1 | Given the four green bands | When they are mapped with Palette.device | Then green is the strongest channel of each and they get darker from top to bottom
(:test)
function greenBandsOnDevice(logger as Test.Logger) as Boolean {
    var bands = Palette.BANDS_GREEN;
    for (var i = 0; i < bands.size(); i++) {
        var c = Palette.device(bands[i]);
        Test.assertMessage(channel(c, 8) > channel(c, 16) && channel(c, 8) > channel(c, 0), "band " + i + ": " + c.format("%06X"));
    }
    assertDarkerDownwards(bands);
    return true;
}

// #35-AC2 | Given the four orange bands | When they are mapped with Palette.device | Then red > green ≥ blue in each and they get darker from top to bottom
(:test)
function orangeBandsOnDevice(logger as Test.Logger) as Boolean {
    var bands = Palette.BANDS_ORANGE;
    for (var i = 0; i < bands.size(); i++) {
        var c = Palette.device(bands[i]);
        var r = channel(c, 16);
        var g = channel(c, 8);
        var b = channel(c, 0);
        Test.assertMessage(r > g && g >= b, "band " + i + ": " + c.format("%06X"));
    }
    assertDarkerDownwards(bands);
    return true;
}

// #35-AC3 | Given the four red bands | When they are mapped with Palette.device | Then red is the strongest channel of each, each is either full red (0xFF) or has neither green nor blue, and they get darker from top to bottom
(:test)
function redBandsOnDevice(logger as Test.Logger) as Boolean {
    var bands = Palette.BANDS_RED;
    for (var i = 0; i < bands.size(); i++) {
        var c = Palette.device(bands[i]);
        Test.assertMessage(channel(c, 16) > channel(c, 8) && channel(c, 16) > channel(c, 0), "band " + i + ": " + c.format("%06X"));
        Test.assertMessage(channel(c, 16) == 0xFF || (channel(c, 8) == 0 && channel(c, 0) == 0), "band " + i + " is a dull mixed tone: " + c.format("%06X"));
    }
    assertDarkerDownwards(bands);
    return true;
}

// #35-AC4 | Given the ridge colour of each level | When it is mapped with Palette.device | Then it has the level's strongest channel at 0xFF and at least one channel at 0x00, so it is saturated, not a pastel that looks white
(:test)
function ridgeColoursSaturated(logger as Test.Logger) as Boolean {
    var ridges = [Palette.ACCENT_GREEN, Palette.ACCENT_ORANGE, Palette.ACCENT_RED];
    var strongest = [8, 16, 16];
    for (var i = 0; i < ridges.size(); i++) {
        var c = Palette.device(ridges[i] as Number);
        Test.assertMessage(channel(c, strongest[i] as Number) == 0xFF, "ridge " + i + ": " + c.format("%06X"));
        Test.assertMessage(channel(c, 16) == 0 || channel(c, 8) == 0 || channel(c, 0) == 0, "ridge " + i + " is a pastel: " + c.format("%06X"));
    }
    return true;
}

// #41-AC1 | Given the daylight and night colours of the time axis | When they are mapped with Palette.device | Then daylight has one channel at 0xFF and one at 0x00, night is grey, and daylight is brighter by at least 200 (brightness 2 × red + 7 × green + blue)
(:test)
function daylightStandsOut(logger as Test.Logger) as Boolean {
    var day = Palette.device(Palette.DAYLIGHT);
    var night = Palette.device(Palette.NIGHT);
    var dayFull = channel(day, 16) == 0xFF || channel(day, 8) == 0xFF || channel(day, 0) == 0xFF;
    var dayNone = channel(day, 16) == 0 || channel(day, 8) == 0 || channel(day, 0) == 0;
    Test.assertMessage(dayFull && dayNone, "daylight " + day.format("%06X"));
    Test.assertMessage(channel(night, 16) == channel(night, 8) && channel(night, 8) == channel(night, 0), "night " + night.format("%06X"));
    Test.assertMessage(brightness(day) - brightness(night) >= 200, "difference " + (brightness(day) - brightness(night)));
    return true;
}

// #41-AC2 | Given the time axis | When its bar height is read | Then it is 4 px
(:test)
function axisBarHeight(logger as Test.Logger) as Boolean {
    Test.assert(Layout.AXIS_BAR_HEIGHT == 4);
    return true;
}

// #41-AC3 | Given the time axis with the hour labels in the 11 px digit font | When bar and labels are placed | Then the labels' digits start at least 1 px below the bar and end at least 2 px above the top of the steps and calories digits (y 218)
(:test)
function hourLabelsClearTheBar(logger as Test.Logger) as Boolean {
    var labelTop = Layout.AXIS_LABEL_Y - Layout.SMALL_DIGIT_HEIGHT;
    var barBottom = Layout.AXIS_BAR_Y + Layout.AXIS_BAR_HEIGHT - 1;
    Test.assertMessage(labelTop - barBottom >= 2, "label top " + labelTop + ", bar bottom " + barBottom);
    Test.assertMessage(Layout.ACTIVITY_Y - 15 - Layout.AXIS_LABEL_Y >= 2, "labels end at " + Layout.AXIS_LABEL_Y);
    return true;
}
