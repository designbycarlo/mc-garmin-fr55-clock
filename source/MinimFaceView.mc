import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Extends BaseFaceView for shared logic MinimFace-specific overrides
// MinimFace does not display date, only time and battery
class MinimFaceView extends BaseFaceView {

    function initialize() {
        BaseFaceView.initialize();
    }

    // MinimFace overrides bindLabels since it does not have a Date label
    function bindLabels() as Void {
        if (timeLabel == null) {
            timeLabel = View.findDrawableById("HoursAndMinutes") as Text;
            batteryLabel = View.findDrawableById("Battery") as Text;
            // MinimFace does not have a Date label; keep dateLabel as null
        }
    }

    // 1. Inflate and bind the XML layout resource tree structure
    // Override to use MinimFace layout
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFaceMinimFace(dc));
    }

    // Override invalidateCache to not reset lastDate (MinimFace doesn't track it)
    function invalidateCache() as Void {
        lastTime = null;
        lastBattery = null;
        batteryPct = -1;
        batteryMinute = -1;
        // lastDate is not tracked/reset by MinimFace
    }
}