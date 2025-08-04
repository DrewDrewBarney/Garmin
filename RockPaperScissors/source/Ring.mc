import Toybox.Lang;

class Ring{

	hidden var fBufferSize as Number = 0;
	hidden var fSize as Number = 0;
	hidden var fHead as Number = 0;
	hidden var fItems as Array = [];

	function initialize(bufferSize as Number){
		fBufferSize = bufferSize;
		fSize = 0;
		fHead = -1;
		fItems = [];
		for (var i = 0; i < fBufferSize; i++){
			fItems.add(i);
		}
	}

	function add(item as Object){
		fHead = (fHead+1) % fBufferSize;
		fItems[fHead] = item;
		fSize = fSize < fBufferSize ? fSize+1 : fSize;
	}

	function getItems() as Array{
		var result = [];
		for (var i = 0 ; i < fSize ; i++){
			var p = (fBufferSize + fHead - fSize + 1 + i) % fBufferSize;
			result.add(fItems[p]);
		}
		return result;
	}

}