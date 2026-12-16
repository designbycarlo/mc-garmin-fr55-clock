import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Extends BaseFaceView for shared logic BrutalistFace-specific overrides
class BrutalistFaceView extends BaseFaceView {

    function initialize() {
        BaseFaceView.initialize();
    }

    // BrutalistFace has no additional overrides needed beyond BaseFaceView
    // All logic is inherited from BaseFaceView

    // Inflate and bind the XML layout resource tree structure
    // Override to use BrutalistFace layout
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFaceBrutalist(dc));
    }
}