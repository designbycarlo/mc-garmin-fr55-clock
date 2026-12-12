import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class BrutalistFaceApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {}
    function onStop(state as Dictionary?) as Void {}

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new BrutalistFaceView()];
    }
}

function getBrutalistApp() as BrutalistFaceApp {
    return Application.getApp() as BrutalistFaceApp;
}
