import Toybox.Graphics;
import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

class MinimalistFaceView extends WatchUi.WatchFace {

    private const COLOR_BG = 0x000000;
    private var isSleeping = false; 

    function initialize() {
        WatchFace.initialize();
    }

    // 1. Inflate and bind the XML layout resource tree structure
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    function onShow() as Void {}

    function onEnterSleep() as Void {
        isSleeping = true;
        WatchUi.requestUpdate(); 
    }

    function onExitSleep() as Void {
        isSleeping = false;
        WatchUi.requestUpdate(); 
    }

    function onHide() as Void {}

    // 2. Main execution loop using the Layout tree
    function onUpdate(dc as Dc) as Void {
        // Background - Clear display to solid black
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        // ── SLEEP MODE CHECK ─────────────────────────────────
        // Returns empty, bypassing text population if sleeping
        if (isSleeping) {
            return; 
        }

        // ── AWAKE DATA CALCULATIONS ──────────────────────────
        var clockTime = System.getClockTime();
        var now       = Time.now();

        // Calculate Time
        var is24Hour = System.getDeviceSettings().is24Hour;
        var hours = clockTime.hour;
        if (!is24Hour) {
            hours = hours % 12;
            hours = (hours == 0) ? 12 : hours;
        }
        var timeStr = hours.format("%02d") + "." + clockTime.min.format("%02d");

        // Calculate Date - DOW.MM.DD.YY (e.g., TH.12.22.26)
        var greg = Gregorian.info(now, Time.FORMAT_SHORT);
        var dowCode = "";
        if (greg.day_of_week == 1) { dowCode = "SU"; }
        else if (greg.day_of_week == 2) { dowCode = "M"; }
        else if (greg.day_of_week == 3) { dowCode = "T"; }
        else if (greg.day_of_week == 4) { dowCode = "W"; }
        else if (greg.day_of_week == 5) { dowCode = "TH"; }
        else if (greg.day_of_week == 6) { dowCode = "F"; }
        else { dowCode = "SA"; }
        var dateStr = dowCode + "." + greg.month.format("%02d") + "." + greg.day.format("%02d") + "." + (greg.year % 100).format("%02d");

        // Calculate Battery - 10% per period "."
        var sysStats = System.getSystemStats();
        var batteryPct = sysStats.battery.toNumber();
        var filledBars = Math.ceil(batteryPct / 10.0).toNumber();
        if (filledBars < 0) { filledBars = 0; }
        if (filledBars > 10) { filledBars = 10; }
        var batStr = "";
        for (var i = 0; i < filledBars; i++) {
            batStr = batStr + ".";
        }

        // Calculate Heart Rate
        var info = Activity.getActivityInfo();
        var hrStr = "--";
        if (info != null && info.currentHeartRate != null) {
            hrStr = info.currentHeartRate.toString();
        }

        // ── BIND STRINGS TO LAYOUT LABELS ─────────────────────
        // Fetch labels by their unique XML element ID and inject computed values
        var timeLabel    = View.findDrawableById("HoursAndMinutes") as Text;
        var dateLabel    = View.findDrawableById("Date") as Text;
        var batteryLabel = View.findDrawableById("Battery") as Text;
        var heartRateLabel = View.findDrawableById("HeartRate") as Text;

        if (timeLabel != null) {    timeLabel.setText(timeStr); }
        if (dateLabel != null) {    dateLabel.setText(dateStr); }
        if (batteryLabel != null) { batteryLabel.setText(batStr); }
        if (heartRateLabel != null) { heartRateLabel.setText(hrStr); }

        // ── EXECUTE LAYOUT RENDER ────────────────────────────
        // Calls parent framework to draw XML labels with specified alignments automatically
        View.onUpdate(dc);
    }
}