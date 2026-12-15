import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Base class containing shared logic for all watch faces
// Eliminates code duplication between MinimalistFaceView and BrutalistFaceView
class BaseFaceView extends WatchUi.WatchFace {

    private const COLOR_BG = 0x000000;

    private var isSleeping = false;

    // Last rendered values: skip redraws when nothing visible changed
    private var lastTime = null;
    private var lastDate = null;
    private var lastBattery = null;
    private var batteryStr = "";

    // Battery is polled at most once per minute
    private var batteryPct = -1;
    private var batteryMinute = -1;

    // Cached layout references (avoid findDrawableById every tick)
    private var timeLabel = null;
    private var dateLabel = null;
    private var batteryLabel = null;

    function initialize() {
        WatchFace.initialize();
    }

    // 1. Inflate and bind the XML layout resource tree structure
    function onLayout(dc as Dc) as Void {
        // Subclasses should call super.onLayout(dc) or implement their own
        // Typical: setLayout(Rez.Layouts.WatchFace(dc));
    }

    function onShow() as Void {
        // Force a full repaint whenever the face is shown
        invalidateCache();
    }

    function onEnterSleep() as Void {
        isSleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        isSleeping = false;
        invalidateCache();
        WatchUi.requestUpdate();
    }

    function onHide() as Void {}

    // Forget the rendered state so the next tick repaints (e.g. after wake)
    function invalidateCache() as Void {
        lastTime = null;
        lastDate = null;
        lastBattery = null;
        batteryPct = -1;
        batteryMinute = -1;
    }

    // Fetch the XML labels once and reuse them (findDrawableById walks the tree)
    function bindLabels() as Void {
        if (timeLabel == null) {
            timeLabel = View.findDrawableById("HoursAndMinutes") as Text;
            dateLabel = View.findDrawableById("Date") as Text;
            batteryLabel = View.findDrawableById("Battery") as Text;
        }
    }

    // Calculate day-of-week code from Gregorian info
    // Returns 2-letter code: Su, M, T, W, Th, F, Sa
    private function getDayCode(dow as Number) as String {
        if (dow == 1) { return "Su"; }
        else if (dow == 2) { return "M"; }
        else if (dow == 3) { return "T"; }
        else if (dow == 4) { return "W"; }
        else if (dow == 5) { return "Th"; }
        else if (dow == 6) { return "F"; }
        else { return "Sa"; }
    }
}