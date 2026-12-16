import Toybox.Lang;
import Toybox.Test;

// #9-AC2 | Given the hour 7 and the minute 5 | When the face formats the time | Then the text is 07:05
(:test)
function timeTextPadsHourAndMinute(logger as Test.Logger) as Boolean {
    Test.assertEqual(FaceView.timeText(7, 5), "07:05");
    return true;
}
