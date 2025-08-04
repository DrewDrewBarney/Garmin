import Toybox.Lang;
import Toybox.Math;
import Toybox.Graphics;
import Toybox.WatchUi;

module GT{

	const JCC = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

	var subscreen as BoundingBox or Null = null;
	var dc as Graphics.Dc or Null = null;
	var c as Array or Null = null;
	var cx as Float or Null = null;
	var cy as Float or Null = null;
	var x14 as Float or Null = null;
	var x15 as Float or Null = null;
	var x13 as Float or Null = null;
	var x23 as Float or Null = null;
	var y13 as Float or Null = null;
	var y14 as Float or Null = null;
	
	var y23 as Float or Null = null;
	var y34 as Float or Null = null;
	
	var scx as Float or Null = null;
	var scy as Float or Null = null;
	var sr as Float or Null = null;
	var fScrollx as Number or Null = null;
	var r as Float or Null = null;

	function clear(color as ColorValue){
        dc.setColor(color, color);
        dc.clear();
    }

	function clearSubscreen(color as ColorValue){
		dc.setColor(color, color);
		dc.fillCircle(scx, scy, sr);
	}

	function setDc(currentDc as Dc){
		subscreen = WatchUi.getSubscreen();
		dc = currentDc;
		cx = 0.5 * dc.getWidth();
		cy = 0.5 * dc.getHeight();
		x13 = 0.3333333 * dc.getWidth();
		x14 = 0.25 * dc.getWidth();
		x15 = 0.2 * dc.getWidth();
		x23 = 0.6666666 * dc.getWidth();
		y13 = 0.3333333 * dc.getHeight();
		y14 = 0.25 * dc.getHeight();
		y23 = 0.6666666 * dc.getHeight();
		y34 = 0.75 * dc.getHeight();
		scx = subscreen.x + 0.5 * subscreen.width;
		scy = subscreen.y + 0.5 * subscreen.height;
		sr = 0.5 * subscreen.width;
		c = [cx, cy];
		r = cx;
	}

	function freeDc(){
		dc = null;
	}

	function setColor(color as ColorValue){
		dc.setColor(color, Graphics.COLOR_TRANSPARENT);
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


	function scrollx() as Number{
		fScrollx = fScrollx ? fScrollx - 10 : dc.getWidth();
		fScrollx = fScrollx < 0 ? dc.getWidth() : fScrollx;
		return fScrollx;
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
			dc.drawArc(GT.cx, GT.cy, GT.r - 0.0 * width, sense, start, finish);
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