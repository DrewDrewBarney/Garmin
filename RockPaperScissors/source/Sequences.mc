import Toybox.Lang;
import Toybox.Math;

class Sequences{

	hidden var fSequences as Dictionary = {};


	
	function getKey(sequence as Array, shorten as Number) as Number{
		var key = 0;
		var power = 1;
		for (var i = shorten ; i < sequence.size() ; i++){
			key = key + sequence[i] * power;
			power *= 10;
		}
		return key;
	}
	

	/*
	function getKey(sequence as Array, shorten as Number) as Number{
		var key = 0;
		var power = 1;
		for (var i = shorten ; i < sequence.size() ; i++){
			key = key + (sequence[i] << power);
			power += 2;
		}
		return key;
	}
	*/

	function getHistogram(key as Number) as Array{
		var histogram = fSequences[key];
		return histogram ? histogram : [0,0,0];
	}

	function add(sequence as Array, move as Number) as Void{
		var key = getKey(sequence, 0);
		var histogram = getHistogram(key);
		histogram[move] += 1;
		fSequences[key] = histogram;
		//System.print(fSequences);
	}

	function mostProbable(histogram as Array) as Number{
		var max = 0;
		var iMax = 0;
		for (var i = 0 ; i < histogram.size() ; i++){
			if (max < histogram[i]){
				max = histogram[i];
				iMax = i;
			}
		}
		return max > 0 ? iMax : -1;
	}

	function predict(sequence as Array) as Number{
		var size = sequence.size();
		for (var i = 0; i < size ; i++){
			var key = getKey(sequence, i);
			var histogram = getHistogram(key);
			var found = mostProbable(histogram);
			if (found > -1){
				return found;
			}
		}
		//return 2;
		return Math.rand() % 3;
	}


	function toString() as String{
		return fSequences.toString();
	}

}