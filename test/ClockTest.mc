import Toybox.Lang;
import Toybox.Test;

// #49-AC1 | Given the clock | When the colours of hours and minutes are chosen | Then the hours are white #FFFFFF and all minute digits and the colon are one mint tone #00FFAA
(:test)
function clockColours(logger as Test.Logger) as Boolean {
    var colours = Palette.clockColours();
    Test.assertMessage(colours[0] == 0xFFFFFF, "hours " + colours[0].format("%06X"));
    Test.assertMessage(colours[1] == 0x00FFAA, "minutes " + colours[1].format("%06X"));
    return true;
}

// #49-AC2 | Given the mint tone of the minutes | When it is compared with the face's other colours on the device | Then green is 0xFF, red 0x00 and blue between, so it is saturated and differs from the green of the Body Battery
(:test)
function minuteMintSaturated(logger as Test.Logger) as Boolean {
    var mint = Palette.clockColours()[1];
    Test.assert(channel(mint, 8) == 0xFF && channel(mint, 16) == 0);
    Test.assert(channel(mint, 0) > 0 && channel(mint, 0) < 0xFF);
    Test.assert(mint != Palette.bodyBatteryColour(75));
    return true;
}
