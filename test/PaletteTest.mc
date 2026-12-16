import Toybox.Lang;
import Toybox.Test;

// #14-AC16 | Given the high Body Battery level | When its mountain band colours are read | Then they are the mock-up's colours, top first
(:test)
function bodyBatteryBandsHigh(logger as Test.Logger) as Boolean {
    var bands = Palette.bodyBatteryBands(Rules.LEVEL_4);
    Test.assertEqual(bands.size(), 4);
    Test.assertEqual(bands[0], 0x639922);
    Test.assertEqual(bands[1], 0x3B6D11);
    Test.assertEqual(bands[2], 0x27500A);
    Test.assertEqual(bands[3], 0x173404);
    return true;
}

// #14-AC17 | Given the four stress levels | When their colours are read | Then rest is blue, low yellow, medium orange and high red
(:test)
function stressColorsPerLevel(logger as Test.Logger) as Boolean {
    Test.assertEqual(Palette.stressColor(Rules.LEVEL_1), Palette.BLUE);
    Test.assertEqual(Palette.stressColor(Rules.LEVEL_2), Palette.YELLOW);
    Test.assertEqual(Palette.stressColor(Rules.LEVEL_3), Palette.ORANGE);
    Test.assertEqual(Palette.stressColor(Rules.LEVEL_4), Palette.RED);
    return true;
}
