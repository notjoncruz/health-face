import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

class Pen {
    const CENTER = 208;
    private const BAR_RADIUS = 193;
    private const BAR_WIDTH = 14;
    private const BLOCKS = 5;
    private const BLOCK_DEGREES = 8;
    private const BLOCK_STEP = 10;
    private const ICON_GAP = 5;
    private const LONGEST_GAP = 3;

    private var _dc as Graphics.Dc;
    private var _icons as WatchUi.FontResource;

    function initialize(dc as Graphics.Dc, icons as WatchUi.FontResource) {
        _dc = dc;
        _icons = icons;
    }

    function text(x as Number, baseline as Number, font as WatchUi.FontResource, value as String, color as Number, align as Graphics.TextJustification) as Void {
        _dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        _dc.drawText(x, baseline - Graphics.getFontAscent(font), font, value, align);
    }

    function icon(x as Number, y as Number, glyph as String, color as Number) as Void {
        _dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        _dc.drawText(x, y, _icons, glyph, Graphics.TEXT_JUSTIFY_LEFT);
    }

    function width(value as String, font as WatchUi.FontResource) as Number {
        return _dc.getTextWidthInPixels(value, font);
    }

    function statWidth(glyph as String, value as String, font as WatchUi.FontResource) as Number {
        return width(glyph, _icons) + ICON_GAP + width(value, font);
    }

    function stat(x as Number, baseline as Number, glyph as String, glyphColor as Number, value as String, font as WatchUi.FontResource, color as Number) as Void {
        var size = width(glyph, _icons);
        icon(x, baseline - 10 - size / 2, glyph, glyphColor);
        text(x + size + ICON_GAP, baseline, font, value, color, Graphics.TEXT_JUSTIFY_LEFT);
    }

    function batteryLevel(x as Number, baseline as Number, level as Float, color as Number) as Void {
        _dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        _dc.fillRectangle(x + 5, baseline - 13, Math.ceil(13 * level / 100).toNumber(), 7);
    }

    function bar(from as Number, direction as Number, fraction as Float, color as Number, dim as Number) as Void {
        _dc.setPenWidth(BAR_WIDTH);
        for (var i = 0; i < BLOCKS; i++) {
            var start = from + direction * i * BLOCK_STEP;
            var filled = Math.round(clamp(fraction * BLOCKS - i) * BLOCK_DEGREES).toNumber();
            arc(start, direction, BLOCK_DEGREES, dim);
            arc(start, direction, filled, color);
        }
        _dc.setPenWidth(1);
    }

    function graph(points as Array<Number?>, left as Number, right as Number, top as Number, bottom as Number, color as Number, fill as Number) as Void {
        var low = null as Number?;
        var high = null as Number?;
        for (var i = 0; i < points.size(); i++) {
            var point = points[i];
            if (point != null) {
                low = low == null || point < low ? point : low;
                high = high == null || point > high ? point : high;
            }
        }
        if (low == null || high == null) {
            return;
        }
        var range = high - low < 20 ? 20 : high - low;
        var floor = bottom - 8;
        var last = 0;
        var lastX = 0;
        var lastY = null as Number?;
        for (var i = 0; i < points.size(); i++) {
            var point = points[i];
            if (point == null) {
                continue;
            }
            var x = left + (right - left) * i / (points.size() - 1);
            var y = floor - (point - low) * (floor - top) / range;
            if (lastY != null && i - last <= LONGEST_GAP) {
                _dc.setColor(fill, Graphics.COLOR_TRANSPARENT);
                _dc.fillPolygon([[lastX, lastY], [x, y], [x, bottom], [lastX, bottom]] as Array<Graphics.Point2D>);
                _dc.setColor(color, Graphics.COLOR_TRANSPARENT);
                _dc.setPenWidth(4);
                _dc.drawLine(lastX, lastY, x, y);
                _dc.setPenWidth(1);
            }
            last = i;
            lastX = x;
            lastY = y;
        }
    }

    private function arc(start as Number, direction as Number, degrees as Number, color as Number) as Void {
        if (degrees == 0) {
            return;
        }
        var from = (450 - start) % 360;
        var to = (450 - start - direction * degrees) % 360;
        _dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        _dc.drawArc(CENTER, CENTER, BAR_RADIUS, direction > 0 ? Graphics.ARC_CLOCKWISE : Graphics.ARC_COUNTER_CLOCKWISE, from, to);
    }

    private function clamp(value as Float) as Float {
        return value < 0.0 ? 0.0 : (value > 1.0 ? 1.0 : value);
    }
}
