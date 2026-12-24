import Toybox.Lang;
import Toybox.Test;

(:debug)
const MIDNIGHT = 1000000;

(:debug)
function hours(count as Number) as Number {
    return count * 3600;
}

(:debug)
function windowSpans(window as SleepWindow, from as Number, until as Number) as Boolean {
    return window.from == MIDNIGHT + from && window.until == MIDNIGHT + until;
}

(:test)
function windowCoversLastNightDuringTheDay(logger as Test.Logger) as Boolean {
    var window = new SleepWindow(MIDNIGHT + hours(15), MIDNIGHT, hours(23), hours(7));
    return windowSpans(window, hours(-3), hours(9));
}

(:test)
function windowStaysOnTodayWhenSleepStartsAfterMidnight(logger as Test.Logger) as Boolean {
    var window = new SleepWindow(MIDNIGHT + hours(15), MIDNIGHT, hours(3), hours(11));
    return windowSpans(window, hours(1), hours(13));
}

(:test)
function windowKeepsYesterdayUntilTonightBegins(logger as Test.Logger) as Boolean {
    var window = new SleepWindow(MIDNIGHT + 1800, MIDNIGHT, hours(3), hours(11));
    return windowSpans(window, hours(-23), hours(-11));
}
