
import Toybox.Lang;
import Toybox.Graphics;
import Toybox.System;

module WorkoutStep{

	const COLORS = {
		"warmup"=>Graphics.COLOR_WHITE, 
		"active"=>Graphics.COLOR_WHITE,
		"recovery"=>Graphics.COLOR_BLACK,
		"cooldown"=>Graphics.COLOR_BLACK,
		"free"=>Graphics.COLOR_BLACK };
	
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
		var meters = Tools.getInfoVal(:elapsedDistance, 0.0);
		var distance = meters / 1000 + distanceOffset;
		return  distance;
	}

	function timerTime() as Float{ //minutes
		return Tools.getInfoVal(:timerTime, 0.0).toFloat() / 60000;
	}


	function currentSpeed() as Float{ // km/min
		return 60 * Tools.getInfoVal(:currentSpeed, 0.0) / 1000.0;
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