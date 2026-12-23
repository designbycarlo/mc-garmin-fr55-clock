import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Base class containing shared logic for all watch faces
// Eliminates code duplication between MinimalistFaceView and BrutalistFaceView
class BaseFaceView extends WatchUi.WatchFace {

    private const COLOR_BG = 0x000000;

    protected var isSleeping = false;

    // Last rendered values: skip redraws when nothing visible changed
    protected var lastTime = null;
    protected var lastDate = null;
    protected var lastBattery = null;
    protected var batteryStr = "";

    // Battery is polled at most once per minute
    protected var batteryPct = -1;
    protected var batteryMinute = -1;

    // Cached layout references (avoid findDrawableById every tick)
    protected var timeLabel = null;
    protected var dateLabel = null;
    protected var batteryLabel = null;

    function initialize() {
        WatchFace.initialize();
    }

    // 1. Inflate and bind the XML layout resource tree structure
    function onLayout(dc as Dc) as Void {
        // Subclasses should call super.onLayout(dc) or implement their own
        // Typical: setLayout(Rez.Layouts.WatchFace(dc));
        
        // Load custom minimal hard font - Safe check
        if (Rez has :Fonts && Rez.Fonts has :MinimalHardFont) {
            timeLabel = WatchUi.loadResource(Rez.Fonts.MinimalHardFont);
        }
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

    // Main execution loop using the layout tree
    function onUpdate(dc as Dc) as Void {
        if (isSleeping) {
            dc.setColor(COLOR_BG, COLOR_BG);
            dc.clear();
            return;
        }

        bindLabels();

        var clockTime = System.getClockTime();
        var now = Time.now();

        var is24Hour = System.getDeviceSettings().is24Hour;
        var hours = clockTime.hour;
        if (!is24Hour) {
            hours = hours % 12;
            hours = (hours == 0) ? 12 : hours;
        }
        // Add space between each number digit for proportional spacing
// e.g., "1 2 3 4" instead of "1234"
var timeStr = hours.format("%02d").replace(/(.)/g, "$1 ") + clockTime.min.format("%02d").replace(/(.)/g, "$1 ");
// Trim trailing space
timeStr = timeStr.trim();

        var greg = Gregorian.info(now, Time.FORMAT_SHORT);
        var dateStr = getDayCode(greg.day_of_week) + "." + greg.month.format("%02d") + "." + greg.day.format("%02d") + "." + (greg.year % 100).format("%02d");

        if (batteryPct < 0 || clockTime.min != batteryMinute) {
            batteryPct = System.getSystemStats().battery.toNumber();
            batteryMinute = clockTime.min;

            var filledBars = Math.ceil(batteryPct / 10.0).toNumber();
            if (filledBars < 0) {
                filledBars = 0;
            }
            if (filledBars > 10) {
                filledBars = 10;
            }

            batteryStr = "";
            for (var i = 0; i < filledBars; i++) {
                batteryStr = batteryStr + ".";
            }
        }

        if (timeStr.equals(lastTime) && dateStr.equals(lastDate) && batteryStr.equals(lastBattery)) {
            return;
        }

        var oldTime = lastTime;
        var oldDate = lastDate;
        var oldBattery = lastBattery;

        lastTime = timeStr;
        lastDate = dateStr;
        lastBattery = batteryStr;

        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        if (timeLabel != null && !timeStr.equals(oldTime)) {
            timeLabel.setText(timeStr);
        }
        if (dateLabel != null && !dateStr.equals(oldDate)) {
            dateLabel.setText(dateStr);
        }
        if (batteryLabel != null && !batteryStr.equals(oldBattery)) {
            batteryLabel.setText(batteryStr);
        }

        View.onUpdate(dc);
    }
}