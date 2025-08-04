import Toybox.Attention;

module Warnings{

	function alertEndOfStep(){
		if (Attention has :playTone){
			Attention.playTone(Attention.TONE_LOUD_BEEP);
		}
		if (Attention has :vibrate){
			Attention.vibrate([new Attention.VibeProfile(100,100)]);
		}
	}

	function alertStartOfStep(){
		if (Attention has :playTone){
			Attention.playTone(Attention.TONE_INTERVAL_ALERT);
		}
		if (Attention has :vibrate){
			Attention.vibrate([new Attention.VibeProfile(100,1000)]);
		}
	}

}