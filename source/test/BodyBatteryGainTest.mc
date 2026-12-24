import Toybox.Lang;
import Toybox.Test;

(:debug)
function gainOf(levels as Array<Number>) as Number? {
    var gain = new BodyBatteryGain();
    for (var i = 0; i < levels.size(); i++) {
        gain.add(levels[i]);
    }
    return gain.value();
}

(:test)
function gainRunsFromEveningLowToMorningHigh(logger as Test.Logger) as Boolean {
    return gainOf([44, 38, 60, 95, 90]) == 57;
}

(:test)
function gainIgnoresHighBeforeTheLow(logger as Test.Logger) as Boolean {
    return gainOf([90, 40, 55]) == 15;
}

(:test)
function gainIsZeroWhenBodyBatteryOnlyFalls(logger as Test.Logger) as Boolean {
    return gainOf([60, 50, 40]) == 0;
}

(:test)
function gainIsUnknownWithoutEnoughHistory(logger as Test.Logger) as Boolean {
    return gainOf([60]) == null;
}
