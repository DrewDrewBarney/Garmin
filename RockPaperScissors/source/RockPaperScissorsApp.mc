import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Timer;

class RockPaperScissorsApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
		var timer = new Timer.Timer();
		timer.start(method(:tick), 50, true);
    }

	function tick() as Void{
		WatchUi.requestUpdate();
	}

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new RockPaperScissorsView(), new RockPaperScissorsDelegate() ];
    }

}

function getApp() as RockPaperScissorsApp {
    return Application.getApp() as RockPaperScissorsApp;
}