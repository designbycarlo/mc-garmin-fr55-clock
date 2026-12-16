import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Extends BaseFaceView for shared logic MinimalistFace-specific overrides
class MinimalistFaceView extends BaseFaceView {

    function initialize() {
        BaseFaceView.initialize();
    }

    // MinimalistFace has no additional overrides needed beyond BaseFaceView
    // All logic is inherited from BaseFaceView

    // 1. Inflate and bind the XML layout resource tree structure
    // Override to use MinimalistFace layout
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }
}
