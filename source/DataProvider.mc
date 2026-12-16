import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

// The only part of the face that touches sensors. Every source is guarded: when one fails,
// only its own fields stay null.
class DataProvider {
    private const DAY_SECONDS = 86400;

    // Bucketed history of the last read, and the minute it belongs to.
    private var _history as Array<Array> = [] as Array<Array>;
    private var _bodyBattery as Number? = null;
    private var _historyMinute as Number = -1;

    function initialize() {
    }

    function read() as FaceData {
        var data = new FaceData();
        var nowMoment = Time.now();
        data.now = nowMoment.value();
        data.midnight = Time.today().value();
        var settings = System.getDeviceSettings();

        readClock(data, nowMoment, settings);
        readBattery(data);
        readWeather(data, settings);
        readSun(data);
        readAltitude(data, settings);
        readBodyBattery(data);
        readVitals(data);
        readActivity(data);
        return data;
    }

    // Body Battery samples since midnight as [[epochSeconds, value?], …], newest first. Reads
    // without a :period option and stops at the first sample before midnight.
    static function bodyBatterySince(midnight as Number) as Array<Array> {
        var samples = [] as Array<Array>;
        if (!((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory))) {
            return samples;
        }
        var iterator = SensorHistory.getBodyBatteryHistory({ :order => SensorHistory.ORDER_NEWEST_FIRST });
        var sample = iterator.next();
        while (sample != null) {
            var time = sample.when.value();
            if (time < midnight) {
                break;
            }
            samples.add([time, sample.data]);
            sample = iterator.next();
        }
        return samples;
    }

    private function readClock(data as FaceData, nowMoment as Time.Moment, settings as System.DeviceSettings) as Void {
        var clock = System.getClockTime();
        data.hour = clock.hour;
        data.minute = clock.min;
        data.is24h = settings.is24Hour;
        var info = Gregorian.info(nowMoment, Time.FORMAT_MEDIUM);
        data.weekday = info.day_of_week as String;
        data.day = info.day as Number;
        data.month = info.month as String;
    }

    private function readBattery(data as FaceData) as Void {
        data.batteryPercent = Rules.toNumber(complicationValue(Complications.COMPLICATION_TYPE_BATTERY));
        if (data.batteryPercent == null) {
            data.batteryPercent = Rules.toNumber(System.getSystemStats().battery);
        }
    }

    private function readWeather(data as FaceData, settings as System.DeviceSettings) as Void {
        if (!(Toybox has :Weather)) {
            return;
        }
        var conditions = Weather.getCurrentConditions();
        if (conditions == null) {
            return;
        }
        data.conditionCode = conditions.condition;
        data.temperature = Rules.temperatureFor(conditions.temperature, settings.temperatureUnits);
        data.temperatureLow = Rules.temperatureFor(conditions.lowTemperature, settings.temperatureUnits);
    }

    // Without the Positioning permission the weather has no location, so the sun times come from
    // the SUNRISE and SUNSET complications. Tomorrow's sunrise is today's plus one day.
    private function readSun(data as FaceData) as Void {
        var midnight = data.midnight as Number;
        var rise = Rules.toNumber(complicationValue(Complications.COMPLICATION_TYPE_SUNRISE));
        var set = Rules.toNumber(complicationValue(Complications.COMPLICATION_TYPE_SUNSET));
        data.sunriseToday = Rules.sunTime(rise, midnight);
        data.sunsetToday = Rules.sunTime(set, midnight);
        data.sunriseTomorrow = Rules.sunTime(rise, midnight + DAY_SECONDS);
    }

    private function readAltitude(data as FaceData, settings as System.DeviceSettings) as Void {
        var meters = Activity.getActivityInfo().altitude as Numeric?;
        if (meters == null) {
            meters = complicationValue(Complications.COMPLICATION_TYPE_ALTITUDE);
        }
        data.altitude = Rules.altitudeFor(meters, settings.elevationUnits);
        data.altitudeStatute = settings.elevationUnits == System.UNIT_STATUTE;
    }

    // The bucketed history is read at most once per minute; the current value is the newest
    // valid sample.
    private function readBodyBattery(data as FaceData) as Void {
        var minute = (data.now as Number) / 60;
        if (minute != _historyMinute) {
            var samples = bodyBatterySince(data.midnight as Number);
            _bodyBattery = Rules.newestValid(samples);
            _history = History.bucket(samples, data.midnight as Number, data.now as Number);
            _historyMinute = minute;
        }
        data.bodyBattery = _bodyBattery;
        data.bodyBatteryHistory = _history;
    }

    private function readVitals(data as FaceData) as Void {
        data.heartRate = Activity.getActivityInfo().currentHeartRate;
        if (!(Toybox has :SensorHistory)) {
            return;
        }
        if (data.heartRate == null && (SensorHistory has :getHeartRateHistory)) {
            data.heartRate = newestOf(SensorHistory.getHeartRateHistory({ :period => 5 }));
        }
        if (SensorHistory has :getStressHistory) {
            data.stress = newestOf(SensorHistory.getStressHistory({ :period => 5 }));
        }
    }

    private function readActivity(data as FaceData) as Void {
        var info = ActivityMonitor.getInfo();
        data.steps = info.steps;
        data.calories = info.calories;
    }

    // Newest valid value of a newest-first sensor history.
    private function newestOf(iterator as SensorHistory.SensorHistoryIterator) as Number? {
        var samples = [] as Array<Array>;
        var sample = iterator.next();
        while (sample != null) {
            samples.add([sample.when.value(), sample.data]);
            sample = iterator.next();
        }
        return Rules.newestValid(samples);
    }

    // Value of a native complication, or null when the watch does not offer it.
    private function complicationValue(type as Complications.Type) as Numeric? {
        if (!(Toybox has :Complications)) {
            return null;
        }
        try {
            var value = Complications.getComplication(new Complications.Id(type)).value;
            return value instanceof String ? null : value as Numeric?;
        } catch (e) {
            return null;
        }
    }
}
