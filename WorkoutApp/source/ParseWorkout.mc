

import Toybox.Lang;
import Toybox.Activity;
import Toybox.System;

module ParseWorkout {

	const NONE = 0;
	const RUNNING = 1;
	const FINISHED = 2;

	var stepStartingDistance as Float = 0.0;

    function parseWorkoutReps(workout as Array, reps as Number) as Boolean{
        for (var rep = 1 ; rep <= reps ; rep++){
            if (parseWorkout(workout, rep, reps)){
                return true;
            }
        }
        return false;
    }

 
    function parseStep(step as Dictionary, rep as Number, reps as Number) as Boolean { 

        var subReps = Tools.valueForKey(step, "reps", 0);

        if (subReps > 0) { // A NESTED WORKOUT REPETITION NOT A SIMPLE STEP
            var workout = Tools.valueForKey(step, "workout", []);
            return parseWorkoutReps(workout, subReps);
        } else {         
            
            var stepDistance = Tools.valueForKey(step, "distance", 0.0);
			var elapsedDistance = WorkoutStep.elapsedDistance(); // scaled for our units kilometers and minutes and also taking into account an offset if lap button pressed so as to skip a step

            if (elapsedDistance < stepStartingDistance + stepDistance){ // CORRECT/ACTIVE STEP FOUND
	
                WorkoutStep.update(rep, reps, step, stepStartingDistance);

				//System.println(" starting distance " + stepStartingDistance + " step distance " + stepDistance);

				return true;
            }
			
			stepStartingDistance += stepDistance; 
            
        }
        return false;
    }

    function parseWorkout(workout as Array, rep as Number, reps as Number) as Boolean{ // iterate through a workout which is just an array of workout phases
	
        for (var i = 0; i < workout.size(); i++) {
			if (parseStep(workout[i], rep, reps)){
				return true;
			}
        }
        return false;
    }

	////////////////////////////////////////////////////////////////////////////////////
	// ENTRY POINT for parsing, finds active step from the wrapped up workout dictionary
	////////////////////////////////////////////////////////////////////////////////////

    function findActiveStep(wrappedWorkout as Dictionary) as Number{      
		stepStartingDistance = 0.0; 

		var workout = Tools.valueForKey(wrappedWorkout, "workout", null);
		if (workout){
			if (parseWorkout(workout, 1, 1)){
				return RUNNING;
			} else {
				return FINISHED;
			}
		} else {
			return NONE;
		}
    }

	// get workout wrapper metadata

	function getPacePowerRel(wrappedWorkout as Dictionary) as String{
		var coefficients = Tools.valueForKey(wrappedWorkout, "paceVsPower", null);
		if (coefficients){
			var slope = Tools.valueForKey(coefficients, "slope", 0);
			var intercept = Tools.valueForKey(coefficients, "intercept", 0);
        	return "using flat pace\nequivalent to power\n" 
			+ "with slope " + slope + "\n" 
			+ "and intercept " + intercept;
		} else {
			return "using actual pace";
		}
    }

    function getWrapperInfo(wrappedWorkout as Dictionary) as String{
		//var statusNumber = Tools.valueForKey(wrappedWorkout, "statusNumber", Web.UNKNOWN_ERROR);
        return 
			Tools.valueForKey(wrappedWorkout, "date", "") + "\n" 
			+ Tools.valueForKey(wrappedWorkout, "type", "");
    }

	function getWorkoutString(wrappedWorkout as Dictionary) as String{
		//var statusNumber = Tools.valueForKey(wrappedWorkout, "statusNumber", Web.UNKNOWN_ERROR);
        return Tools.valueForKey(wrappedWorkout, "string", "");
    }

     
}
