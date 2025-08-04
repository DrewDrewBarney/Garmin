import Toybox.Lang;
import Toybox.Graphics;
import Toybox.Activity;
import Toybox.Math;


module Tools{


	function valueForKey(dic as Dictionary, key as String, def){
			return dic ? (dic.hasKey(key) ? (dic[key] ? dic[key] : def) : def) : def;
	}


	function timeString(decimalMinutes as Float, terminators as Dictionary or Null) as String{

		var hourTerm = "h ";
		var minTerm = ":";
		var secTerm = "";
		if (terminators){
			hourTerm = terminators["hourTerm"] ? terminators["hourTerm"] : hourTerm;
			minTerm = terminators["minTerm"] ? terminators["minTerm"] : minTerm;
			secTerm = terminators["secTerm"] ? terminators["secTerm"] : secTerm;
		}

		var result = "";
		var secs = (60 * decimalMinutes).toNumber();

		var hours = Math.floor(secs / 3600);
		secs -= 3600 * hours;

		var mins = Math.floor(secs / 60);
		secs -= 60 * mins;

		var fmtMins = hours > 0 ? "%02d" : "%d";
		var fmtSecs = mins > 0 ? "%02d" : "%d";

		result += hours > 0 ? hours.format("%d") + hourTerm : "";
		result += mins > 0 ? mins.format(fmtMins) + minTerm : "";
		result += secs.format(fmtSecs) + secTerm;

		return result;
	}

	function zoomDistance(distance as Float) as String{
		return distance >= 1.0 ? distance.format("%0.2f") : (1000 * distance).toNumber();
	}

}
