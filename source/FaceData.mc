import Toybox.Lang;

// One snapshot of every value the face shows. Any value can be null. Times are epoch seconds;
// temperature and altitude are already in the device's units.
class FaceData {
    var hour as Number?;
    var minute as Number?;
    var weekday as String?;
    var day as Number?;
    var month as String?;
    var is24h as Boolean = true;
    var batteryPercent as Number?;
    var conditionCode as Number?;
    var temperature as Number?;
    var temperatureLow as Number?;
    var sunriseToday as Number?;
    var sunsetToday as Number?;
    var sunriseTomorrow as Number?;
    var altitude as Number?;
    var altitudeStatute as Boolean = false;
    var bodyBattery as Number?;
    var bodyBatteryHistory as Array<Array> = [] as Array<Array>;
    var heartRate as Number?;
    var stress as Number?;
    var steps as Number?;
    var calories as Number?;
    var midnight as Number?;
    var now as Number?;

    function initialize() {
    }
}
