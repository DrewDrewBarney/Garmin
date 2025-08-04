import Toybox.System;

class MainBehaviourDelegate extends BlankBehaviourDelegate {

	function onSelect(){
		return TheController.onSelect();
	}

	function onBack(){
		return TheController.onBack();
	}


}