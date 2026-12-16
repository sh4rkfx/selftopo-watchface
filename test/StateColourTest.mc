import Toybox.Lang;
import Toybox.Test;

// #37-AC1 | Given Body Battery 75 | When the colour of the bolt and the number is chosen | Then it is the device green #00FF00
(:test)
function bodyBatteryColourAt75(logger as Test.Logger) as Boolean {
    var c = Palette.bodyBatteryColour(75);
    Test.assertMessage(c == 0x00FF00, "got " + c.format("%06X"));
    return true;
}

// #37-AC2 | Given stress 38 | When the colour of the stress icon is chosen | Then it is the device yellow #FFFF00
(:test)
function stressColourAt38(logger as Test.Logger) as Boolean {
    var c = Palette.stressIconColour(38);
    Test.assertMessage(c == 0xFFFF00, "got " + c.format("%06X"));
    return true;
}

// #37-AC3 | Given the four stress levels | When their colours are mapped with Palette.device | Then each has one channel at 0xFF and one at 0x00, and all four differ
(:test)
function stressColoursSaturated(logger as Test.Logger) as Boolean {
    var colours = [] as Array<Number>;
    for (var level = Rules.LEVEL_1; level <= Rules.LEVEL_4; level++) {
        var c = Palette.device(Palette.stressColor(level as Rules.Level));
        var hasFull = false;
        var hasNone = false;
        for (var shift = 0; shift <= 16; shift += 8) {
            hasFull = hasFull || channel(c, shift) == 0xFF;
            hasNone = hasNone || channel(c, shift) == 0;
        }
        Test.assertMessage(hasFull && hasNone, "level " + level + ": " + c.format("%06X"));
        Test.assertMessage(colours.indexOf(c) < 0, "level " + level + " repeats " + c.format("%06X"));
        colours.add(c);
    }
    return true;
}

// #37-AC4 | Given no Body Battery and no stress value | When the colours are chosen | Then both are the device grey #AAAAAA
(:test)
function stateColoursWithoutValue(logger as Test.Logger) as Boolean {
    Test.assert(Palette.bodyBatteryColour(null) == 0xAAAAAA);
    Test.assert(Palette.stressIconColour(null) == 0xAAAAAA);
    return true;
}
