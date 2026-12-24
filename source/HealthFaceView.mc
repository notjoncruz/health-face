import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;
import Toybox.Weather;

class HealthFaceView extends WatchUi.WatchFace {
    private const GRAPH_REFRESH = 120;
    private const SLEEP_REFRESH = 600;
    private const ROW_GAP = 12;

    private var _awake as Boolean = true;
    private var _nextEvent as NextEvent;
    private var _graph as Array<Number?> = [];
    private var _graphAt as Number = 0;
    private var _gain as Number? = null;
    private var _gainAt as Number = 0;

    private var _time as FontResource;
    private var _timeResting as FontResource;
    private var _rate as FontResource;
    private var _value as FontResource;
    private var _label as FontResource;
    private var _small as FontResource;
    private var _icons as FontResource;

    function initialize() {
        WatchFace.initialize();
        _nextEvent = new NextEvent();
        _time = WatchUi.loadResource(Rez.Fonts.Time) as FontResource;
        _timeResting = WatchUi.loadResource(Rez.Fonts.TimeResting) as FontResource;
        _rate = WatchUi.loadResource(Rez.Fonts.Rate) as FontResource;
        _value = WatchUi.loadResource(Rez.Fonts.Value) as FontResource;
        _label = WatchUi.loadResource(Rez.Fonts.Label) as FontResource;
        _small = WatchUi.loadResource(Rez.Fonts.Small) as FontResource;
        _icons = WatchUi.loadResource(Rez.Fonts.Icons) as FontResource;
    }

    function onExitSleep() as Void {
        _awake = true;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        _awake = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Palette.WHITE, Palette.BLACK);
        dc.clear();
        dc.setAntiAlias(true);
        var pen = new Pen(dc, _icons);
        if (_awake) {
            refreshHistory();
            drawCorners(pen);
            drawClock(pen);
            drawHeartRate(pen);
            drawMiddleRow(pen);
            drawNextEvent(pen);
        } else {
            drawResting(pen);
        }
    }

    private function refreshHistory() as Void {
        var now = Time.now().value();
        if (now - _graphAt >= GRAPH_REFRESH) {
            _graph = HealthHistory.heartRateGraph();
            _graphAt = now;
        }
        if (now - _gainAt >= SLEEP_REFRESH) {
            _gain = HealthHistory.overnightGain();
            _gainAt = now;
        }
    }

    private function drawCorners(pen as Pen) as Void {
        var activity = ActivityMonitor.getInfo();
        var steps = activity.steps;
        var goal = activity.stepGoal;
        var stepped = steps != null && goal != null && goal > 0 ? steps.toFloat() / goal : 0.0;
        pen.bar(277, 1, stepped, Palette.TEAL, Palette.TEAL_DIM);
        pen.stat(80, 98, Glyph.STEPS, Palette.TEAL, Format.count(steps), _value, Palette.WHITE);

        var body = HealthHistory.bodyBattery();
        pen.bar(83, -1, percent(body), Palette.BLUE, Palette.BLUE_DIM);
        var bodyText = Format.count(body);
        var bodyX = startOf(268, 334, pen.statWidth(Glyph.BODY, bodyText, _value));
        pen.stat(bodyX, 98, Glyph.BODY, Palette.BLUE, bodyText, _value, Palette.WHITE);

        var stress = HealthHistory.stress();
        pen.bar(215, 1, percent(stress), Palette.AMBER, Palette.AMBER_DIM);
        pen.stat(100, 346, Glyph.STRESS, Palette.AMBER, Format.count(stress), _value, Palette.WHITE);

        var battery = System.getSystemStats().battery;
        var charge = battery.format("%d") + "%";
        var x = startOf(240, 330, pen.statWidth(Glyph.BATTERY, charge, _value));
        pen.bar(145, -1, battery / 100.0, Palette.GREEN, Palette.GREEN_DIM);
        pen.stat(x, 346, Glyph.BATTERY, Palette.GREEN, charge, _value, Palette.WHITE);
        pen.batteryLevel(x, 346, battery, Palette.GREEN);
    }

    private function drawClock(pen as Pen) as Void {
        var time = Format.hourAndMinute(System.getClockTime());
        pen.text(pen.CENTER, 54, _label, Format.date(), Palette.GREY, Graphics.TEXT_JUSTIFY_CENTER);
        pen.text(pen.CENTER, 202, _time, time, Palette.WHITE, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawHeartRate(pen as Pen) as Void {
        pen.graph(_graph, 52, 276, 220, 260, Palette.CORAL, Palette.CORAL_DIM);
        pen.icon(294, 221, Glyph.HEART, Palette.CORAL);
        pen.text(326, 246, _rate, Format.count(HealthHistory.heartRate()), Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
        var resting = "rest " + Format.count(HealthHistory.restingHeartRate());
        pen.text(298, 268, _small, resting, Palette.GREY, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawMiddleRow(pen as Pen) as Void {
        var weather = Weather.getCurrentConditions();
        var temperature = Format.temperature(weather == null ? null : weather.temperature);
        var gain = _gain == null ? "--" : "+" + _gain;
        var ox = HealthHistory.pulseOx();
        var oxygen = ox == null ? "--" : ox + "%";

        var weatherWidth = pen.statWidth(Glyph.SUN, temperature, _value);
        var gainWidth = pen.statWidth(Glyph.MOON, gain, _value);
        var oWidth = pen.width("O", _value);
        var labelWidth = oWidth + pen.width("2", _small) + 6;
        var x = pen.CENTER - (weatherWidth + gainWidth + labelWidth + pen.width(oxygen, _value) + 2 * ROW_GAP) / 2;

        var condition = weather == null ? null : weather.condition;
        var layers = WeatherGlyphs.layersFor(condition == null ? Weather.CONDITION_UNKNOWN : condition);
        for (var i = 0; i < layers.size(); i++) {
            pen.icon(x, 271, layers[i][0], layers[i][1]);
        }
        pen.text(x + weatherWidth, 298, _value, temperature, Palette.WHITE, Graphics.TEXT_JUSTIFY_RIGHT);
        x += weatherWidth + ROW_GAP;
        pen.stat(x, 298, Glyph.MOON, Palette.VIOLET, gain, _value, Palette.WHITE);
        x += gainWidth + ROW_GAP;
        pen.text(x, 298, _value, "O", Palette.PINK, Graphics.TEXT_JUSTIFY_LEFT);
        pen.text(x + oWidth, 303, _small, "2", Palette.PINK, Graphics.TEXT_JUSTIFY_LEFT);
        pen.text(x + labelWidth, 298, _value, oxygen, Palette.WHITE, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawNextEvent(pen as Pen) as Void {
        var event = _nextEvent.label();
        if (event != null) {
            var x = pen.CENTER - pen.statWidth(Glyph.CALENDAR, event, _label) / 2;
            pen.stat(x, 386, Glyph.CALENDAR, Palette.VIOLET, event, _label, Palette.WHITE);
        }
    }

    private function drawResting(pen as Pen) as Void {
        var clock = System.getClockTime();
        var x = pen.CENTER + (clock.min % 5 - 2) * 8;
        var y = (clock.min / 5 % 5 - 2) * 8;
        pen.text(x, y + 128, _label, Format.date(), Palette.RESTING_TEXT, Graphics.TEXT_JUSTIFY_CENTER);
        pen.text(x, y + 236, _timeResting, Format.hourAndMinute(clock), Palette.RESTING_TIME, Graphics.TEXT_JUSTIFY_CENTER);

        var body = Format.count(HealthHistory.bodyBattery());
        var battery = System.getSystemStats().battery.format("%d") + "%";
        var bodyWidth = pen.statWidth(Glyph.BODY, body, _label);
        var left = x - (bodyWidth + 20 + pen.statWidth(Glyph.BATTERY, battery, _label)) / 2;
        pen.stat(left, y + 286, Glyph.BODY, Palette.RESTING_TEXT, body, _label, Palette.RESTING_TEXT);
        pen.stat(left + bodyWidth + 20, y + 286, Glyph.BATTERY, Palette.RESTING_TEXT, battery, _label, Palette.RESTING_TEXT);
    }

    private function startOf(preferred as Number, rightEdge as Number, width as Number) as Number {
        return preferred + width > rightEdge ? rightEdge - width : preferred;
    }

    private function percent(value as Number?) as Float {
        return value == null ? 0.0 : value / 100.0;
    }
}
