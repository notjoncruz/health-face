import Toybox.Activity;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.Time;
import Toybox.UserProfile;

module HealthHistory {
    const GRAPH_SECONDS = 4 * 3600;
    const GRAPH_POINTS = 48;

    function bodyBattery() as Number? {
        return latest(SensorHistory.getBodyBatteryHistory({:period => 5}));
    }

    function stress() as Number? {
        return latest(SensorHistory.getStressHistory({:period => 5}));
    }

    function pulseOx() as Number? {
        return latest(SensorHistory.getOxygenSaturationHistory({:period => 5}));
    }

    function heartRate() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        return latest(SensorHistory.getHeartRateHistory({:period => 1}));
    }

    function restingHeartRate() as Number? {
        return UserProfile.getProfile().averageRestingHeartRate;
    }

    function heartRateGraph() as Array<Number?> {
        var start = Time.now().value() - GRAPH_SECONDS;
        var totals = new Array<Number>[GRAPH_POINTS];
        var counts = new Array<Number>[GRAPH_POINTS];
        for (var i = 0; i < GRAPH_POINTS; i++) {
            totals[i] = 0;
            counts[i] = 0;
        }
        var samples = SensorHistory.getHeartRateHistory({
            :period => new Time.Duration(GRAPH_SECONDS),
            :order => SensorHistory.ORDER_OLDEST_FIRST
        });
        for (var sample = samples.next(); sample != null; sample = samples.next()) {
            var rate = sample.data;
            var slot = (sample.when.value() - start) * GRAPH_POINTS / GRAPH_SECONDS;
            if (rate != null && slot >= 0 && slot < GRAPH_POINTS) {
                totals[slot] += rate.toNumber();
                counts[slot]++;
            }
        }
        var points = new Array<Number?>[GRAPH_POINTS];
        for (var i = 0; i < GRAPH_POINTS; i++) {
            points[i] = counts[i] == 0 ? null : totals[i] / counts[i];
        }
        return points;
    }

    function overnightGain() as Number? {
        var profile = UserProfile.getProfile();
        var sleep = profile.sleepTime;
        var wake = profile.wakeTime;
        if (sleep == null || wake == null) {
            return null;
        }
        var now = Time.now().value();
        var window = new SleepWindow(now, Time.today().value(), sleep.value(), wake.value());
        var gain = new BodyBatteryGain();
        var samples = SensorHistory.getBodyBatteryHistory({
            :period => new Time.Duration(now - window.from),
            :order => SensorHistory.ORDER_OLDEST_FIRST
        });
        for (var sample = samples.next(); sample != null; sample = samples.next()) {
            var level = sample.data;
            var when = sample.when.value();
            if (when > window.until) {
                break;
            }
            if (level != null && when >= window.from) {
                gain.add(level.toNumber());
            }
        }
        return gain.value();
    }

    function latest(samples as SensorHistoryIterator) as Number? {
        for (var sample = samples.next(); sample != null; sample = samples.next()) {
            var data = sample.data;
            if (data != null) {
                return data.toNumber();
            }
        }
        return null;
    }
}
