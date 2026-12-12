import Toybox.Graphics;
import Toybox.Lang;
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
        var timeStr = hours.format("%02d") + ":" + clockTime.min.format("%02d");

        // Calculate Date: <daycode>.<month>.<day>.<yy>
                // e.g. Saturday 12 Dec 2026 -> Sa.12.12.26
        var greg = Gregorian.info(now, Time.FORMAT_SHORT);
        var dow = greg.day_of_week;          // 1 = Sunday ... 7 = Saturday
        var dom = greg.day;
        var mon = greg.month;
        var yr  = greg.year;
        var dayCode;
        if (dow == 1)      { dayCode = "Su"; }
        else if (dow == 2) { dayCode = "M";  }
        else if (dow == 3) { dayCode = "T";  }
        else if (dow == 4) { dayCode = "W";  }
        else if (dow == 5) { dayCode = "Th"; }
        else if (dow == 6) { dayCode = "F";  }
        else               { dayCode = "Sa"; }
        var dateStr = dayCode + "." + mon.format("%02d") + "." + dom.format("%02d") + "." + (yr % 100).format("%02d");

        // Calculate Battery: 10 characters, one per 10%
                var sysStats = System.getSystemStats();
                var batteryPct = sysStats.battery.toNumber();
                var filledBars = Math.ceil(batteryPct / 10);
                if (filledBars < 0) { filledBars = 0; }
                if (filledBars > 10) { filledBars = 10; }

                // Battery as 10 characters: | for filled, . for empty
                var batteryStr = "";
                for (var i = 0; i < 10; i++) {
                    if (i < filledBars) {
                        batteryStr = batteryStr + "|";
                    } else {
                        batteryStr = batteryStr + ".";
                    }
                }

        // ── BIND STRINGS TO LAYOUT LABELS ─────────────────────
        // Fetch labels by their unique XML element ID and inject computed values
        var timeLabel    = View.findDrawableById("HoursAndMinutes") as Text;
        var dateLabel    = View.findDrawableById("Date") as Text;
        var batteryLabel = View.findDrawableById("Battery") as Text;

        if (timeLabel != null) {    timeLabel.setText(timeStr); }
        if (dateLabel != null) {    dateLabel.setText(dateStr); }
        if (batteryLabel != null) { batteryLabel.setText(batteryStr); }

        // ── EXECUTE LAYOUT RENDER ────────────────────────────
        // Calls parent framework to draw XML labels with specified alignments automatically
        View.onUpdate(dc);
            }
        }
