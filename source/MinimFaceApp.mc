import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MinimFaceApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {}
    function onStop(state as Dictionary?) as Void {}

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new MinimFaceView()];
    }
}

function getMinimFaceApp() as MinimFaceApp {
    return Application.getApp() as MinimFaceApp;
}
