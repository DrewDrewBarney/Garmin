import Toybox.Math;
import Toybox.Lang;


module Math{

	function rand(low as Number or Float, high as Number or Float) as Number{
		low = low != null ? low.toNumber() : 0;
		high = high != null ? high.toNumber() : 1;
		var range = high - low + 1;
		return low + Math.rand() % range;
	}
}
