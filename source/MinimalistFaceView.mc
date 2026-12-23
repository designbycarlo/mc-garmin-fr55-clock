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
    // Sized font variants for FR55
    private var fontTime52 = null;
    private var fontDate22 = null;  // Used for both Date and Battery (22pt)
    private var fontHR12 = null;

    function initialize() {
        WatchFace.initialize();
    }

    // 1. Inflate and bind the XML layout resource tree structure
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        
        // Load all sized MinimalHardFont variants
        if (Rez has :Fonts) {
            if (Rez.Fonts has :MinimalHardTime52) {
                fontTime52 = WatchUi.loadResource(Rez.Fonts.MinimalHardTime52);
            }
            if (Rez.Fonts has :MinimalHardDate22) {
                fontDate22 = WatchUi.loadResource(Rez.Fonts.MinimalHardDate22);
            }
            if (Rez.Fonts has :MinimalHardHR12) {
                fontHR12 = WatchUi.loadResource(Rez.Fonts.MinimalHardHR12);
            }
        }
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
        // Add space between each number digit for proportional spacing
// e.g., "1 2 3 4" instead of "1234"
var timeStr = hours.format("%02d").replace(/(.)/g, "$1 ") + clockTime.min.format("%02d").replace(/(.)/g, "$1 ");
// Trim trailing space
timeStr = timeStr.trim();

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

        // Calculate Battery - percentage format (e.g., "50%")
        var sysStats = System.getSystemStats();
        var batteryPct = sysStats.battery.toNumber();
        var batStr = batteryPct.format("%d") + "%";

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

        // Apply sized fonts to layout labels
        if (timeLabel != null) {
            if (fontTime52 != null) {
                timeLabel.setFont(fontTime52);
            }
            timeLabel.setText(timeStr); 
        }
        
        if (dateLabel != null) {
            if (fontDate22 != null) {
                dateLabel.setFont(fontDate22);
            }
            dateLabel.setText(dateStr); 
        }
        
        if (batteryLabel != null) {
            if (fontDate22 != null) {
                batteryLabel.setFont(fontDate22);  // Use 22pt font for battery too
            }
            batteryLabel.setText(batStr); 
        }
        
        if (heartRateLabel != null) {
            if (fontHR12 != null) {
                heartRateLabel.setFont(fontHR12);
            }
            heartRateLabel.setText(hrStr); 
        }
        
        // ALSO manually draw with sized fonts as fallback
        // (Layout system may reset font from XML each frame)
        if (fontTime52 != null) {
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(dc.getWidth()/2, dc.getHeight() * 40 / 100, fontTime52, timeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        if (fontDate22 != null) {
            dc.drawText(dc.getWidth()/2, dc.getHeight() * 62 / 100, fontDate22, dateStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        if (fontDate22 != null) {
            dc.drawText(dc.getWidth()/2, dc.getHeight() * 75 / 100, fontDate22, batStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
        if (fontHR12 != null) {
            dc.drawText(dc.getWidth()/2, 195, fontHR12, hrStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        // ── EXECUTE LAYOUT RENDER ────────────────────────────
        // Calls parent framework to draw XML labels with specified alignments automatically
        View.onUpdate(dc);
    }
}