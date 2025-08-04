import Toybox.Lang;
import Toybox.Math;
import Toybox.Graphics;

module GT{

	const JCC = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

	var dc as Graphics.Dc or Null = null;
	var c as Array or Null = null;
	var cx as Float or Null = null;
	var cy as Float or Null = null;
	var r as Float or Null = null;

	function clear(color as ColorValue){
        dc.setColor(color, color);
        dc.clear();
    }

	function setDc(currentDc as Dc){
		dc = currentDc;
		cx = 0.5 * dc.getWidth();
		cy = 0.5 * dc.getHeight();
		c = [cx, cy];
		r = cx;
	}

	function freeDc(){
		dc = null;
	}

	function setColor(color as ColorValue){
		dc.setColor(color, Graphics.COLOR_TRANSPARENT);
	}

	function drawShadowedText(p as Array, font, text as String, justification, fCol, shCol){
		var x = p[0];
		var y = p[1];
		setColor(shCol);
		dc.drawText(x + 2, y + 2, font, text, justification);
		dc.drawText(x - 2, y - 2, font, text, justification);
		setColor(fCol);
		dc.drawText(x, y, font, text, justification);
	}


	function mapPointToDial(p as Array, tforms as Dictionary or Null) as Array{

		tforms = tforms ? tforms : {};
		var rot = Tools.valueForKey(tforms, "rot", 0.0);
		var tx = Tools.valueForKey(tforms, "tx", 0.0);
		var ty = Tools.valueForKey(tforms, "ty", 0.0);
		
		var cx = 0.5 * dc.getWidth();
		var cy = 0.5 * dc.getHeight();
		var ux = cx;
		var uy = cy;
		var x0 = p[0] + tx;
		var y0 = p[1] + ty;
		
		var theta = 2 * Math.PI * rot;

		var x1 = (Math.cos(theta) * x0 + Math.sin(theta) * y0) * ux + cx;
		var y1 = (Math.sin(theta) * x0 - Math.cos(theta) * y0) * uy + cy;

		return [x1, y1];
	}


	function mapPolyToDial(poly as Array, tforms as Dictionary or Null) as Array{
	
		var result = [];
		for (var i = 0 ; i < poly.size() ; i++){
			var p0 = poly[i];
			var p1 = mapPointToDial(p0, tforms);
			result.add(p1);
		}
		return result;
	}


	function fillPolyOnDial(poly as Array, tforms as Dictionary or Null){

		var p1 = mapPolyToDial(poly, tforms);
		dc.fillPolygon(p1);
	}


	//function extrude(pair as Array, )

	class Gauge{
		const ROT_OFFSET = 0.25;
		hidden var startRot as Float = 0.0;
		hidden var endRot as Float = 0.0;
		hidden var sense as Graphics.ArcDirection = Graphics.ARC_CLOCKWISE;
		hidden var width as Number = 1;

		function initialize(pStartRot as Float or Number, pEndRot as Float or Number, pSense as Graphics.ArcDirection, pWidth as Number){
			startRot = pStartRot + ROT_OFFSET;
			endRot = pEndRot + ROT_OFFSET;
			sense = pSense;
			width = pWidth;
		}

		function draw(pStart as Float or Number, pFinish as Float or Number){
			var deltaRot = endRot - startRot;
			var start = 360 * (startRot + pStart * deltaRot);
			var finish = 360 * (startRot + pFinish * deltaRot);
			dc.setPenWidth(width);
			dc.drawArc(GT.cx, GT.cy, GT.r - 0.5 * width, sense, start, finish);
		}
	}

	class NeedleGauge{
		hidden var startRot as Float = 0.0;
		hidden var endRot as Float = 0.0;
		hidden var startRange as Float = 0.0;
		hidden var endRange as Float = 0.0;

		function initialize(pStartRot as Float or Number, pEndRot as Float or Number, pStartRange as Float or Number, pEndRange as Float or Number){
			startRot = pStartRot;
			endRot = pEndRot;
			startRange = pStartRange;
			endRange = pEndRange;
		}

		function draw(pointer as Array, position as Float){
			position = position < startRange ? startRange : (position > endRange ? endRange : position);
			var proportion = (position - startRange) / (endRange - startRange);
			var rot = startRot + proportion * (endRot - startRot);
			fillPolyOnDial(pointer, { "rot"=>rot });
		}
	}
	

}