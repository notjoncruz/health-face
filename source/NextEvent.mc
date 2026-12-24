import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

class NextEvent {
    private var _id as Complications.Id;

    function initialize() {
        _id = new Complications.Id(Complications.COMPLICATION_TYPE_CALENDAR_EVENTS);
        try {
            Complications.registerComplicationChangeCallback(method(:onChanged));
            Complications.subscribeToUpdates(_id);
        } catch (error instanceof Complications.ComplicationNotFoundException) {
            Complications.registerComplicationChangeCallback(null);
        }
    }

    function onChanged(id as Complications.Id) as Void {
        WatchUi.requestUpdate();
    }

    function label() as String? {
        try {
            var value = Complications.getComplication(_id).value;
            return value instanceof String && value.length() > 0 ? value : null;
        } catch (error instanceof Complications.ComplicationNotFoundException) {
            return null;
        }
    }
}
