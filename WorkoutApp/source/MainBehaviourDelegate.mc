import Toybox.System;

class MainBehaviourDelegate extends BlankBehaviourDelegate {

	function onSelect(){
		return TheController.onSelect();
	}

	function onBack(){
		return TheController.onBack();
	}

	function onPreviousPage(){
		System.println("up");
		return TheController.onUp();
	}

	function onNextPage(){
		System.println("down");
		return TheController.onDown();
	}


}