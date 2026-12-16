import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;
import Toybox.WatchUi;

// #28-AC1 | Given the face's resources | When the fonts Digits44, Digits15, Digits11 and Icons14 are loaded | Then each of them loads
(:test)
function fontsLoad(logger as Test.Logger) as Boolean {
    var ids = [Rez.Fonts.Digits44, Rez.Fonts.Digits15, Rez.Fonts.Digits11, Rez.Fonts.Icons14];
    for (var i = 0; i < ids.size(); i++) {
        Test.assert(WatchUi.loadResource(ids[i] as ResourceId) != null);
    }
    return true;
}

// #28-AC2 | Given the icon roles battery, sunrise, sunset, the seven weather icons, mountain, bolt, stress, steps, calories and heart | When each is mapped to its character in the icon font | Then every role has its own character
(:test)
function iconRolesHaveOwnCharacters(logger as Test.Logger) as Boolean {
    var glyphs = [] as Array<String>;
    for (var role = Icons.ROLE_BATTERY; role <= Icons.ROLE_HEART; role++) {
        glyphs.add(Icons.glyph(role));
    }
    for (var icon = Rules.ICON_CLEAR; icon <= Rules.ICON_FOG; icon++) {
        glyphs.add(Icons.weatherGlyph(icon));
    }
    Test.assertMessage(glyphs.size() == 16, "roles: " + glyphs.size());
    for (var i = 0; i < glyphs.size(); i++) {
        Test.assert(glyphs[i].length() == 1);
        for (var j = i + 1; j < glyphs.size(); j++) {
            Test.assertMessage(!glyphs[i].equals(glyphs[j]), "same character for " + i + " and " + j);
        }
    }
    return true;
}

// #28-AC3 | Given every colour in Palette | When it is mapped with Palette.device | Then each channel is 0x00, 0x55, 0xAA or 0xFF, so the 64-colour display shows it unchanged
(:test)
function paletteUsesDeviceColours(logger as Test.Logger) as Boolean {
    var colours = Palette.all();
    for (var i = 0; i < colours.size(); i++) {
        var c = Palette.device(colours[i]);
        for (var shift = 0; shift <= 16; shift += 8) {
            var channel = (c >> shift) & 0xFF;
            Test.assertMessage(channel % 0x55 == 0, "colour " + c.format("%06X") + " is not a device colour");
        }
    }
    return true;
}

// #28-AC4 | Given the four minute shades and the four band shades of each Body Battery level | When neighbouring shades are mapped with Palette.device and compared | Then no two neighbours are the same colour
(:test)
function neighbouringShadesDiffer(logger as Test.Logger) as Boolean {
    var sets = [Palette.MINUTES, Palette.BANDS_GREEN, Palette.BANDS_ORANGE, Palette.BANDS_RED];
    for (var s = 0; s < sets.size(); s++) {
        var shades = sets[s] as Array<Number>;
        Test.assert(shades.size() == 4);
        for (var i = 0; i + 1 < shades.size(); i++) {
            Test.assertMessage(Palette.device(shades[i]) != Palette.device(shades[i + 1]), "set " + s + " shade " + i);
        }
    }
    return true;
}

// #28-AC5 | Given the face after drawing every demo state with all fonts loaded | When the memory in use is read | Then it is below 90 % of the 131,072 bytes a watch face may use on the fēnix 7
(:test)
function memoryHeadroom(logger as Test.Logger) as Boolean {
    var dc = (Graphics.createBufferedBitmap({ :width => 260, :height => 260 }).get() as Graphics.BufferedBitmap).getDc();
    var renderer = new Renderer();
    for (var i = 0; i < DemoStates.NAMES.size(); i++) {
        renderer.draw(dc, DemoStates.get(DemoStates.NAMES[i] as String));
    }
    var stats = System.getSystemStats();
    // The test runner has more memory than a watch face; the limit comes from the device's
    // compiler.json (README, section Memory).
    var faceLimit = 131072;
    logger.debug("memory used " + stats.usedMemory + " of " + faceLimit);
    Test.assert(stats.usedMemory * 10 < faceLimit * 9);
    return true;
}
