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

    // Minute shades, top to bottom.
    const MINUTES = [0x9FE1CB, 0x7DD5B8, 0x5DCAA5, 0x3FB48D];

    const PILL = 0x22383C;
    const PILL_TEXT = 0x9FE1CB;
    const TERRACOTTA = 0xC97B4A;
    const HEART = 0xE24B4A;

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

    // Colour of the lit battery segments: red at or below the critical percent.
    function batteryLit(percent as Number?) as Number {
        return Rules.batteryCritical(percent) ? RED : GREY_1;
    }
}
