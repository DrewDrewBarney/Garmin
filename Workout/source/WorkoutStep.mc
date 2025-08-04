
import Toybox.Lang;
import Toybox.Graphics;
import Toybox.System;
import Toybox.Activity;

module WorkoutStep{

	const COLORS = {
		"warmup"=>Graphics.COLOR_GREEN, 
		"active"=>Graphics.COLOR_RED,
		"recovery"=>Graphics.COLOR_BLUE,
		"cooldown"=>Graphics.COLOR_GREEN,
		"free"=>Graphics.COLOR_LT_GRAY };

	// fInfo, originally passed to compute set with updateActivityInfo because Activity.getActivityInfo() does not seem to work no with datafield
	//var fInfo as Activity.Info or Null = null;
	var fTimerTime as Float = 0.0;
	var fElapsedDistance as Float = 0.0;
	var fTimerState as Activity.TimerState = Activity.TIMER_STATE_OFF;
	var fCurrentSpeed as Float = 0.0;
	
	// additional data arising from the context of the step not from within the step
	var stepStartingDistance = -1.0;
	var stepStartingTime = 0.0;
	var rep as Number = 1;
	var reps as Number = 1;
	
	// data from the step
	var typeString as String = "";
	var stepDistance as Float = 0.0;
	var targetSpeed as Float = 0.0;

	// distance offset after lap press
	var distanceOffset as Float = 0.0;

	function onNewStep(){
		stepStartingTime = timerTime();
		Warnings.alertStartOfStep();
	}


	function updateActivityInfo(info as Activity.Info){

		if (info has :timerState){
			fTimerState = info.timerState == null ? Activity.TIMER_STATE_OFF : info.timerState;

		}
		if (info has :timerTime){
			fTimerTime = info.timerTime == null ? 0.0 : info.timerTime;

		}
		if (info has :elapsedDistance){
			fElapsedDistance = info.elapsedDistance == null ? 0.0 : info.elapsedDistance;

		}
		if (info has :currentSpeed){
			fCurrentSpeed = info.currentSpeed == null ? 0.0 : info.currentSpeed;
		}
	}


	function update(repUpdate as Number, repsUpdate as Number, parms as Dictionary, updatedStepStartingDistance as Float){

		if (stepStartingDistance != updatedStepStartingDistance){
			stepStartingDistance = updatedStepStartingDistance;
			
			onNewStep();			
			
			rep = repUpdate;
			reps = repsUpdate;
			typeString = Tools.valueForKey(parms, "type", "Free");
			stepDistance = Tools.valueForKey(parms, "distance", 0.0);
			targetSpeed = Tools.valueForKey(parms, "speed", 0.0);	
		
		}

		endOfStepWarning();
	}

	function onLap(){
		distanceOffset += distanceLeft();
	}



	function elapsedDistance() as Float{ // km
		var meters = fElapsedDistance;
		var distance = meters / 1000 + distanceOffset;
		return  distance;
	}

	function timerTime() as Float{ //minutes
		return fTimerTime / 60000;
	}

	function currentSpeed() as Float{ // km/min
		return 60 * fCurrentSpeed / 1000.0;
	}

	function currentPace() as Float{
		return currentSpeed() > 0 ? 1.0 / currentSpeed() : 0.0;
	}

	function targetPace() as Float{
		return targetSpeed > 0 ? 1.0 / targetSpeed : 0.0;
	}


	function typeColor() as Graphics.ColorType{
		return COLORS[typeString];
	}

	function normalProgress() as Float{
		return stepDistance ? (elapsedDistance() - stepStartingDistance) / stepDistance : 0.0;
	}

	function stepElapsedDistance() as Float{
		return elapsedDistance() - stepStartingDistance;
	}

	function stepElapsedTime() as Float{
		return timerTime() - stepStartingTime;
	}

	function distanceAhead() as Float{
		var minutes = stepElapsedTime();
		var speed = currentSpeed();
		var targetKilometers = minutes * targetSpeed;
		var stepDistance = stepElapsedDistance();
		return 1000 * (stepDistance - targetKilometers);
	}

	function normalDistanceAhead() as Float{
		return stepDistance > 0 ? distanceAhead() / (1000 * stepDistance) : 0;
	}

	function distanceAheadColor() as Graphics.ColorType{
		var margin = 5;
		if (distanceAhead() > margin){
			return Graphics.COLOR_RED;
		} else if (distanceAhead() < -margin){
			return Graphics.COLOR_BLUE;
		}
		return Graphics.COLOR_WHITE;
	}

	function distanceLeft() as Float{
		return stepStartingDistance + stepDistance - elapsedDistance();
	}

	function intensity() as Float{
		return targetSpeed ? currentSpeed() / targetSpeed : 1.0;
	}


    function endOfStepWarning(){
		var warningDistance = 25.0/1000;
		if (WorkoutStep.distanceLeft() < warningDistance){
			Warnings.alertEndOfStep();
		}
    }


	
	
    
}