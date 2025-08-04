import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class RockPaperScissorsDelegate extends BlankBehaviourDelegate {

	function initialize() {
	    BehaviorDelegate.initialize();
	}
	
	function onSelect(){
		Game.addUserMove(Game.RPS_SCISSORS);
		return true;
	}
	
	function onBack(){
		return true;
	}
	
	function onNextMode(){
		Game.addUserMove(Game.RPS_PAPER);
		return true;
	}
	
	function onPreviousMode(){
		Game.addUserMove(Game.RPS_ROCK);
		return true;
	}
	
	function onNextPage(){
		Game.addUserMove(Game.RPS_PAPER);
		return true;
	}
	
	function onPreviousPage(){
		Game.addUserMove(Game.RPS_ROCK);
		return true;
	}
	
	function onMenu() {
	    return true;
	}

}

