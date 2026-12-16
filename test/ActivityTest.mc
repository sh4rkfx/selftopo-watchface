import Toybox.Lang;
import Toybox.Test;

// #53-AC1 | Given a steps text 36 px wide and a calories text 30 px wide | When the pair is placed | Then the steps icon starts at x 71, the steps text at 90, the calories icon at 140 and the calories text at 159, so the pair spans x 71 to 189 around the centre x 130
(:test)
function activityPairPlaces(logger as Test.Logger) as Boolean {
    var xs = Layout.activityPlaces(36, 30);
    var expected = [71, 90, 140, 159];
    for (var i = 0; i < 4; i++) {
        Test.assertMessage(xs[i] == expected[i], "place " + i + ": " + xs[i]);
    }
    return true;
}

// #53-AC2 | Given text widths from a dash (5 px) up to 60 px for either value | When the pair is placed | Then its left edge and its right edge are equally far from x 130, within 1 px
(:test)
function activityPairCentred(logger as Test.Logger) as Boolean {
    var widths = [5, 17, 36, 60];
    for (var i = 0; i < widths.size(); i++) {
        for (var j = 0; j < widths.size(); j++) {
            var xs = Layout.activityPlaces(widths[i], widths[j]);
            var left = 130 - xs[0];
            var right = xs[3] + widths[j] - 130;
            Test.assertMessage(left - right <= 1 && right - left <= 1, widths[i] + "/" + widths[j] + ": " + left + " vs " + right);
        }
    }
    return true;
}
