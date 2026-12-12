import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Notifications;

class BrutalistFaceView extends WatchUi.WatchFace {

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
    private var notifDotLabel = null;

    function initialize() {
        WatchFace.initialize();
    }

    // 1. Inflate and bind the XML layout resource tree structure
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFaceBrutalist(dc));
    }

    function onShow() as Void {
            Notifications.registerForNotificationMessages(self.method(:onNotificationMessage));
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

    function onNotificationMessage(message as Notifications.NotificationMessage) as Void {
        if (message.type == Notifications.NOTIFICATION_MESSAGE_TYPE_DISMISSED) {
            if (notifDotLabel != null) { notifDotLabel.setVisible(false); }
        } else {
            if (notifDotLabel != null) { notifDotLabel.setVisible(true); }
        }
        invalidateCache();
    }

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
            notifDotLabel = View.findDrawableById("NotifDot") as Text;
        }
    }

    // 2. Main execution loop using the Layout tree
    function onUpdate(dc as Dc) as Void {
        // ── SLEEP MODE CHECK ─────────────────────────────────
        // Returns empty, bypassing text population if sleeping
        if (isSleeping) {
            dc.setColor(COLOR_BG, COLOR_BG);
            dc.clear();
            return;
        }

        // Fetch the XML labels once and reuse them
        bindLabels();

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
        var timeStr = hours.format("%02d") + clockTime.min.format("%02d");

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
        // Read the system stats at most once per minute
        if (batteryPct < 0 || clockTime.min != batteryMinute) {
            batteryPct = System.getSystemStats().battery.toNumber();
            batteryMinute = clockTime.min;

            var filledBars = Math.ceil(batteryPct / 10);
            if (filledBars < 0) { filledBars = 0; }
            if (filledBars > 10) { filledBars = 10; }

            // Battery as 10 characters: | for filled, . for empty
            batteryStr = "";
            for (var i = 0; i < 10; i++) {
                if (i < filledBars) {
                    batteryStr = batteryStr + "|";
                } else {
                    batteryStr = batteryStr + ".";
                }
            }
        }

        // ── SKIP REDRAW WHEN NOTHING CHANGED ─────────────────
        // Time changes once a minute, date once a day, battery rarely.
        // Leave the last frame on screen otherwise.
        if (timeStr == lastTime && dateStr == lastDate && batteryStr == lastBattery) {
            return;
        }

        var oldTime    = lastTime;
        var oldDate    = lastDate;
        var oldBattery = lastBattery;

        lastTime = timeStr;
        lastDate = dateStr;
        lastBattery = batteryStr;

        // ── RENDER ONLY WHAT CHANGED ─────────────────────────
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();

        if (timeLabel != null && timeStr != oldTime) {
            timeLabel.setText(timeStr);
        }
        if (dateLabel != null && dateStr != oldDate) {
            dateLabel.setText(dateStr);
        }
        if (batteryLabel != null && batteryStr != oldBattery) {
            batteryLabel.setText(batteryStr);
        }

        // ── EXECUTE LAYOUT RENDER ────────────────────────────
        // Calls parent framework to draw XML labels with specified alignments automatically
        View.onUpdate(dc);
    }
}
