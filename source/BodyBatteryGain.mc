import Toybox.Lang;

class BodyBatteryGain {
    private var _lowest as Number? = null;
    private var _gain as Number = 0;
    private var _count as Number = 0;

    function add(level as Number) as Void {
        var lowest = _lowest;
        if (lowest == null || level < lowest) {
            _lowest = level;
        } else if (level - lowest > _gain) {
            _gain = level - lowest;
        }
        _count++;
    }

    function value() as Number? {
        return _count < 2 ? null : _gain;
    }
}
