import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Timer;

class WorkoutAppApp extends Application.AppBase {

	private var fWeb as Web or Null = null;

    function initialize() {
        AppBase.initialize();
		TheSession.initialize();
	   	//fWeb = new Web();
        Web.getData();	
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {

    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new WorkoutAppView(), new MainBehaviourDelegate() ];
    }

	/*
	function getData() as Dictionary or Null{
        return fWeb.getData();
    }
	*/


}

function getApp() as WorkoutAppApp {
    return Application.getApp() as WorkoutAppApp;
}