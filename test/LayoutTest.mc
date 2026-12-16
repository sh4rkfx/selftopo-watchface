import Toybox.Lang;
import Toybox.Test;

// #17-AC9 | Given the times 00:00, 12:00 and 24:00 | When they are mapped to the chart | Then the x positions are 27, 130 and 234
(:test)
function timeToXCorners(logger as Test.Logger) as Boolean {
    Test.assertEqual(Layout.timeToX(0), 27);
    Test.assertEqual(Layout.timeToX(43200), 130);
    Test.assertEqual(Layout.timeToX(86400), 234);
    return true;
}

// #17-AC10 | Given the Body Battery values 0 and 100 | When they are mapped to the chart | Then the y positions are 199 and 127
(:test)
function bbToYCorners(logger as Test.Logger) as Boolean {
    Test.assertEqual(Layout.bbToY(0), 199);
    Test.assertEqual(Layout.bbToY(100), 127);
    return true;
}

// #17-AC11 | Given 48 buckets | When the mountain outline is built | Then it has at most 50 points
(:test)
function outlineMaxPoints(logger as Test.Logger) as Boolean {
    var buckets = [];
    for (var i = 0; i < 48; i++) {
        buckets.add([i, 50 + i]);
    }
    Test.assert(Layout.mountainOutline(buckets).size() <= 50);
    return true;
}

// #17-AC12 | Given three buckets | When the mountain outline is built | Then it is the three ridge points at the bucket centres followed by the base corners under the last and the first point
(:test)
function outlineShape(logger as Test.Logger) as Boolean {
    var outline = Layout.mountainOutline([[2, 0], [3, 100], [5, 50]]);
    var x2 = Layout.timeToX(2 * 1800 + 900);
    var x3 = Layout.timeToX(3 * 1800 + 900);
    var x5 = Layout.timeToX(5 * 1800 + 900);
    Test.assertEqual(outline.size(), 5);
    Test.assertEqual(cell(outline, 0, 0), x2);
    Test.assertEqual(cell(outline, 0, 1), 199);
    Test.assertEqual(cell(outline, 1, 0), x3);
    Test.assertEqual(cell(outline, 1, 1), 127);
    Test.assertEqual(cell(outline, 2, 0), x5);
    Test.assertEqual(cell(outline, 2, 1), Layout.bbToY(50));
    Test.assertEqual(cell(outline, 3, 0), x5);
    Test.assertEqual(cell(outline, 3, 1), Layout.CHART_Y_BASE);
    Test.assertEqual(cell(outline, 4, 0), x2);
    Test.assertEqual(cell(outline, 4, 1), Layout.CHART_Y_BASE);
    return true;
}

// #17-AC13 | Given buckets whose newest has the index 33 | When the now marker is placed | Then it sits at the centre of that bucket on the ridge
(:test)
function nowMarkerUsesNewestBucket(logger as Test.Logger) as Boolean {
    var marker = Layout.nowMarker([[10, 80], [33, 30]]);
    Test.assert(marker != null);
    Test.assertEqual(((marker as Array)[0] as Number), Layout.timeToX(33 * 1800 + 900));
    Test.assertEqual(((marker as Array)[1] as Number), Layout.bbToY(30));
    return true;
}

// #17-AC14 | Given no buckets | When the now marker is placed | Then there is no now marker
(:test)
function nowMarkerEmpty(logger as Test.Logger) as Boolean {
    Test.assert(Layout.nowMarker([]) == null);
    return true;
}

// #32-AC1 | Given weather text that ends at x 120 | When the altitude group is placed | Then its icon starts at the layout position x 140
(:test)
function altitudeKeepsItsPlace(logger as Test.Logger) as Boolean {
    Test.assertMessage(Layout.altitudeX(120) == 140, "got " + Layout.altitudeX(120));
    return true;
}

// #32-AC2 | Given weather text that ends at x 141, as with -12° and a low of -15° | When the altitude group is placed | Then its icon starts at x 147, 6 px after the weather
(:test)
function altitudeMovesAfterWideWeather(logger as Test.Logger) as Boolean {
    Test.assertMessage(Layout.altitudeX(141) == 147, "got " + Layout.altitudeX(141));
    return true;
}
