import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

function near(actual as Float, expected as Float) as Boolean {
    var d = actual - expected;
    return d < 0.01 && d > -0.01;
}

// #25-AC1 | Given the 36 battery segments | When their angles are computed | Then the first starts at 318° and the last ends at 42°, running clockwise over the top
(:test)
function batterySegmentsSpanTheTop(logger as Test.Logger) as Boolean {
    var first = Layout.batterySegment(0);
    var last = Layout.batterySegment(Layout.BATTERY_ARC_SEGMENTS - 1);
    Test.assertMessage(near(first[0], 318.0), "first starts at " + first[0]);
    Test.assertMessage(near(last[1], 42.0), "last ends at " + last[1]);
    var middle = Layout.batterySegment(18);
    Test.assertMessage(middle[0] < 10.0 || middle[0] > 350.0, "middle segment not at the top: " + middle[0]);
    return true;
}

// #25-AC2 | Given a battery of 10 % and one of 11 % | When the lit segment colour is chosen | Then it is red for 10 % and light grey for 11 %
(:test)
function batteryLitColour(logger as Test.Logger) as Boolean {
    Test.assert(Palette.batteryLit(10) == Palette.RED);
    Test.assert(Palette.batteryLit(11) == Palette.GREY_1);
    return true;
}

// #25-AC3 | Given every weather condition code of the SDK and null | When each is mapped to an icon | Then each code maps to one of the seven icons clear, partly cloudy, cloudy, rain, snow, thunderstorm and fog, and null maps to no icon
(:test)
function weatherIconForEveryCode(logger as Test.Logger) as Boolean {
    for (var code = 0; code <= 53; code++) {
        var icon = Rules.weatherIcon(code);
        Test.assertMessage(icon != null && (icon as Number) >= Rules.ICON_CLEAR && (icon as Number) <= Rules.ICON_FOG, "code " + code);
    }
    Test.assert(Rules.weatherIcon(0) == Rules.ICON_CLEAR);
    Test.assert(Rules.weatherIcon(1) == Rules.ICON_PARTLY_CLOUDY);
    Test.assert(Rules.weatherIcon(20) == Rules.ICON_CLOUDY);
    Test.assert(Rules.weatherIcon(3) == Rules.ICON_RAIN);
    Test.assert(Rules.weatherIcon(4) == Rules.ICON_SNOW);
    Test.assert(Rules.weatherIcon(6) == Rules.ICON_THUNDERSTORM);
    Test.assert(Rules.weatherIcon(8) == Rules.ICON_FOG);
    Test.assert(Rules.weatherIcon(null) == null);
    return true;
}

// #25-AC4 | Given a next sun event that is a sunrise and one that is a sunset | When the label is chosen | Then it is the string "Sunrise" for the first and "Sunset" for the second
(:test)
function sunLabelPerEvent(logger as Test.Logger) as Boolean {
    Test.assert(Rules.sunLabel(true) == Rez.Strings.Sunrise);
    Test.assert(Rules.sunLabel(false) == Rez.Strings.Sunset);
    return true;
}

// #25-AC5 | Given the device language German and the device language English | When the thousands separator is chosen | Then it is "." for German and "," for English
(:test)
function thousandsSeparatorPerLanguage(logger as Test.Logger) as Boolean {
    Test.assert(Rules.thousandsSeparator(System.LANGUAGE_DEU).equals("."));
    Test.assert(Rules.thousandsSeparator(System.LANGUAGE_ENG).equals(","));
    return true;
}

// #25-AC6 | Given the clock area | When the four minute layers are computed | Then they meet at the cut lines y 57, 68 and 79, and their colours run from the lightest on top to the darkest at the bottom
(:test)
function minuteLayersMeetAtCuts(logger as Test.Logger) as Boolean {
    var layers = Layout.minuteLayers();
    Test.assert(layers.size() == 4);
    for (var i = 0; i < 3; i++) {
        Test.assert(cell(layers, i, 1) == (Layout.CUT_LINES[i] as Number));
        Test.assert(cell(layers, i + 1, 0) == (Layout.CUT_LINES[i] as Number));
    }
    for (var i = 0; i < 4; i++) {
        Test.assert(cell(layers, i, 2) == (Palette.MINUTES[i] as Number));
    }
    return true;
}

// #25-AC7 | Given the four Body Battery bands | When their upper edges are computed | Then they are at y 181, 163, 145 and 127
(:test)
function bandTops(logger as Test.Logger) as Boolean {
    var expected = [181, 163, 145, 127];
    for (var i = 0; i < 4; i++) {
        Test.assertMessage(Layout.bandTop(i) == expected[i], "band " + i + ": " + Layout.bandTop(i));
    }
    return true;
}

// #25-AC8 | Given sunrise at 07:30 and sunset at 16:00, and a day without sunset | When the daylight bar is computed | Then it runs from x 91 to x 165 on the first day and is left out on the second
(:test)
function daylightBar(logger as Test.Logger) as Boolean {
    var midnight = 1797379200;
    var bar = Layout.daylightBar(midnight + 27000, midnight + 57600, midnight);
    Test.assert(bar != null);
    Test.assertMessage(((bar as Array)[0] as Number) == 91, "from " + ((bar as Array)[0] as Number));
    Test.assertMessage(((bar as Array)[1] as Number) == 165, "to " + ((bar as Array)[1] as Number));
    Test.assert(Layout.daylightBar(midnight + 27000, null, midnight) == null);
    return true;
}

// #25-AC9 | Given the six demo snapshots and an empty snapshot | When each is drawn into a 260 × 260 bitmap | Then no drawing throws
(:test)
function rendererDrawsEveryState(logger as Test.Logger) as Boolean {
    var bitmap = Graphics.createBufferedBitmap({ :width => 260, :height => 260 }).get() as Graphics.BufferedBitmap;
    var dc = bitmap.getDc();
    var renderer = new Renderer();
    var states = DemoStates.NAMES;
    for (var i = 0; i < states.size(); i++) {
        renderer.draw(dc, DemoStates.get(states[i] as String));
    }
    renderer.draw(dc, new FaceData());
    return true;
}
