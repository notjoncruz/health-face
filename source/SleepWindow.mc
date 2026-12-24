import Toybox.Lang;
import Toybox.Time;

class SleepWindow {
    private const MARGIN = 2 * 3600;

    var from as Number;
    var until as Number;

    function initialize(now as Number, midnight as Number, sleep as Number, wake as Number) {
        from = midnight + sleep - MARGIN;
        until = midnight + wake + MARGIN;
        if (sleep > wake) {
            from -= Time.Gregorian.SECONDS_PER_DAY;
        }
        if (from >= now) {
            from -= Time.Gregorian.SECONDS_PER_DAY;
            until -= Time.Gregorian.SECONDS_PER_DAY;
        }
    }
}
