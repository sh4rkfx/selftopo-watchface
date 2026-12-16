import Toybox.Lang;

// Colours of the face as 0xRRGGBB, taken from the approved mock-up. Mapping to the
// 64-colour display happens in epic #6.
module Palette {
    const WHITE = 0xFFFFFF;
    const GREY_1 = 0xD1D1D1;
    const GREY_2 = 0xB3B3B3;
    const GREY_3 = 0x878787;
    const GREY_4 = 0x2C2C2C;
    const BLACK = 0x000000;

    // Minutes: one mint tone (the mock-up's #5DCAA5; four layered shades until 16 Dec 2026).
    const MINUTE = 0x5DCAA5;

    const PILL = 0x22383C;
    const PILL_TEXT = 0x9FE1CB;
    const TERRACOTTA = 0xC97B4A;
    const HEART = 0xE24B4A;

    // Time axis: daylight span and night. Daylight is a brighter terracotta than the icons, so it
    // stands out from the grey night on the reflective display.
    const DAYLIGHT = 0xFF5500;
    const NIGHT = GREY_4;

    // State colours for stress.
    const BLUE = 0x3B8FD9;
    const YELLOW = 0xE8C547;
    const ORANGE = 0xE8873A;
    const RED = 0xE24B4A;

    // Mountain bands per state, top first: green from the mock-up, orange and red in the same
    // light-to-dark pattern.
    const BANDS_GREEN = [0x639922, 0x3B6D11, 0x27500A, 0x173404];
    const BANDS_ORANGE = [0xD98A3A, 0xA8642A, 0x74431C, 0x45270F];
    const BANDS_RED = [0xD9534F, 0xA33B37, 0x6E2624, 0x401614];

    // Ridge line, bolt icon and Body Battery number per state.
    const ACCENT_GREEN = 0xC0DD97;
    const ACCENT_ORANGE = 0xF0B27A;
    const ACCENT_RED = 0xF09A97;

    // Very low is red, low orange, medium and high green.
    function bodyBatteryBands(level as Rules.Level) as Array<Number> {
        if (level == Rules.LEVEL_1) {
            return BANDS_RED;
        }
        if (level == Rules.LEVEL_2) {
            return BANDS_ORANGE;
        }
        return BANDS_GREEN;
    }

    function bodyBatteryAccent(level as Rules.Level) as Number {
        if (level == Rules.LEVEL_1) {
            return ACCENT_RED;
        }
        if (level == Rules.LEVEL_2) {
            return ACCENT_ORANGE;
        }
        return ACCENT_GREEN;
    }

    // Rest blue, low yellow, medium orange, high red.
    function stressColor(level as Rules.Level) as Number {
        if (level == Rules.LEVEL_1) {
            return BLUE;
        }
        if (level == Rules.LEVEL_2) {
            return YELLOW;
        }
        if (level == Rules.LEVEL_3) {
            return ORANGE;
        }
        return RED;
    }

    // Colour of the filled battery arc: red at or below the critical percent.
    function batteryLit(percent as Number?) as Number {
        return Rules.batteryCritical(percent) ? RED : GREY_1;
    }

    // The fēnix 7 shows 64 colours: each channel is 0x00, 0x55, 0xAA or 0xFF. device() maps a
    // mock-up colour to one of them. The reflective display shows mixed tones (0x55, 0xAA) dull
    // and light pastels almost white, so the shades that carry meaning are saturated and picked
    // by hand; every other colour is rounded per channel. The spec lists the device colours.
    const DEVICE = {
        0x5DCAA5 => 0x00FFAA, // minutes
        0x639922 => 0xAAFF00, 0x3B6D11 => 0x00FF00, 0x27500A => 0x00AA00, 0x173404 => 0x005500, // green bands
        0xD98A3A => 0xFFAA00, 0xA8642A => 0xFF5500, 0x74431C => 0xAA5500, 0x45270F => 0x550000, // orange bands
        0xD9534F => 0xFF5555, 0xA33B37 => 0xFF0000, 0x6E2624 => 0xAA0000, 0x401614 => 0x550000, // red bands
        0xC0DD97 => 0x00FF00, 0xF0B27A => 0xFFAA00, 0xF09A97 => 0xFF0000, // ridge and value per level
        0xC97B4A => 0xAA5500, // terracotta
        0x3B8FD9 => 0x00AAFF, // stress blue
        0xE8C547 => 0xFFFF00, // stress yellow
        0xE8873A => 0xFFAA00, // stress orange
        0xE24B4A => 0xFF0000 // stress red, heart, critical battery
    };

    function device(colour as Number) as Number {
        var picked = DEVICE[colour];
        if (picked != null) {
            return picked as Number;
        }
        var result = 0;
        for (var shift = 0; shift <= 16; shift += 8) {
            var channel = (colour >> shift) & 0xFF;
            result |= (((channel + 0x2A) / 0x55) * 0x55) << shift;
        }
        return result;
    }

    // Every colour of the palette.
    function all() as Array<Number> {
        var colours = [WHITE, MINUTE, GREY_1, GREY_2, GREY_3, GREY_4, BLACK, PILL, PILL_TEXT, TERRACOTTA, HEART,
            BLUE, YELLOW, ORANGE, RED, ACCENT_GREEN, ACCENT_ORANGE, ACCENT_RED] as Array<Number>;
        var sets = [BANDS_GREEN, BANDS_ORANGE, BANDS_RED];
        for (var i = 0; i < sets.size(); i++) {
            colours.addAll(sets[i] as Array<Number>);
        }
        return colours;
    }

    // Device colour of the bolt and the Body Battery number: the level's accent, grey without a value.
    function bodyBatteryColour(value as Number?) as Number {
        var level = Rules.bodyBatteryLevel(value);
        return device(level == null ? GREY_3 : bodyBatteryAccent(level));
    }

    // Device colour of the stress icon: the stress level's colour, grey without a value.
    function stressIconColour(value as Number?) as Number {
        var level = Rules.stressLevel(value);
        return device(level == null ? GREY_3 : stressColor(level));
    }

    // Device colours of the clock: [hours, minutes and colon].
    function clockColours() as Array<Number> {
        return [device(WHITE), device(MINUTE)];
    }
}
