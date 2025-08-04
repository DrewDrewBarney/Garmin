import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class WorkoutApp extends Application.AppBase {

    private var fWeb;

    function initialize() {
        AppBase.initialize();
        fWeb = new Web();
        fWeb.getData();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new WorkoutView() ];
    }

    function getData() as Dictionary or Null{
        return fWeb.getData();
    }

}

function getApp() as WorkoutApp {
    return Application.getApp() as WorkoutApp;
}


