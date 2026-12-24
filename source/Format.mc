import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;

module Format {
    function hourAndMinute(clock as System.ClockTime) as String {
        var hour = clock.hour;
        if (!System.getDeviceSettings().is24Hour) {
            hour = hour % 12 == 0 ? 12 : hour % 12;
        }
        return hour.format("%d") + ":" + clock.min.format("%02d");
    }

    function date() as String {
        var today = Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        return today.day_of_week + ", " + today.month + " " + today.day;
    }

    function count(value as Number?) as String {
        if (value == null) {
            return "--";
        }
        if (value < 1000) {
            return value.toString();
        }
        return (value / 1000).toString() + "," + (value % 1000).format("%03d");
    }

    function temperature(celsius as Numeric?) as String {
        if (celsius == null) {
            return "--";
        }
        var fahrenheit = System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE;
        var degrees = fahrenheit ? celsius * 9.0 / 5.0 + 32.0 : celsius.toFloat();
        return Math.round(degrees).format("%d") + "°";
    }
}
