import Toybox.Lang;
import Toybox.Graphics;
import Toybox.Activity;
import Toybox.Math;


module Tools{

	function rand(low as Number or Float, high as Number or Float) as Number{
		low = low != null ? low.toNumber() : 0;
		high = high != null ? high.toNumber() : 1;
		var range = high - low + 1;
		return low + Math.rand() % range;
	}


	function valueForKey(dic as Dictionary, key as String, def){
			return dic ? (dic.hasKey(key) ? (dic[key] ? dic[key] : def) : def) : def;
	}

	function getInfoVal(symbol as Symbol, def as Number or Float or Null) as Number or Float or Null{
		var result = def;
		var info = Activity.getActivityInfo();
		if (info != null){
			if (info has symbol){
				switch(symbol){
					case :timerState:
						result = info.timerState;
						break;
					case :elapsedDistance:
						result = info.elapsedDistance;
						break;
					case :timerTime:
						result = info.timerTime;
						break;
					case :currentSpeed:
						result = info.currentSpeed;
						break;
					case :currentPower:
						result = info.currentPower;
						break;
					case :currentLocationAccuracy:
						result = info.currentLocationAccuracy;
						break;
					case :currentHeartRate:
						result = info.currentHeartRate;
						break;
					default:
						throw new Lang.Exception();
						
				}
			}
		}
		return result != null ? result : def;
	}

	function timeString(decimalMinutes as Float) as String{
		var result = "";
		var secs = (60 * decimalMinutes).toNumber();

		var hours = Math.floor(secs / 3600);
		secs -= 3600 * hours;

		var mins = Math.floor(secs / 60);
		secs -= 60 * mins;

		var fmtMins = hours > 0 ? "%02d" : "%d";
		var fmtSecs = mins > 0 ? "%02d" : "%d";


		result += hours > 0 ? hours.format("%d") + "h" : "";
		result += mins > 0 ? mins.format(fmtMins) + "'" : "";
		result += secs.format(fmtSecs) + "''";

		return result;
	}

	function zoomDistance(distance as Float) as String{
		return distance >= 1.0 ? distance.format("%0.2f") : (1000 * distance).toNumber();
	}

}
