using Toybox.WatchUi as WatchUi;

/*

The dead delegate replaces the inherited behaviour delegate methods with empty onEvent handlers

This is to stop all the default behaviour of key presses.  Delegates which inherit from

this only need to implement onEvent handlers where needed and not worry about unwanted 

default behaviours

*/

    
    
class BlankBehaviourDelegate extends WatchUi.BehaviorDelegate {

	function initialize() {
	    BehaviorDelegate.initialize();
	}
	
	function onSelect(){
		return true;
	}
	
	function onBack(){
		return true;
	}
	
	function onNextMode(){
		return true;
	}
	
	function onPreviousMode(){
		return true;
	}
	
	function onNextPage(){
		return true;
	}
	
	function onPreviousPage(){
		return true;
	}
	
	function onMenu() {
	    return true;
	}

}

