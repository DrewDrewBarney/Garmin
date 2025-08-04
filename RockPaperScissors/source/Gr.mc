
import Toybox.Lang;
import Toybox.Graphics;
import Toybox.Math;

module Gr{

	const oneHalf = 1.0/2;
	const oneThird = 1.0/3;
	const oneSixth = 1.0/6;
	const fiveSixths = 5.0/6;
	const twoThirds = 2.0/3;
	const oneQuarter = 1.0/4;
	const threeQuarters = 3.0/4;
	const CC = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

	var cx as Number or Float  = 0;
	var cy as Number or Float = 0;
	var x12 as Number or Float = 0;
	var y12 as Number or Float = 0;
	var y13 as Number or Float = 0;
	
	var y16 as Number or Float = 0;
	var y56 as Number or Float = 0;
	var y23 as Number or Float = 0;
	var y14 as Number or Float = 0;
	var y34 as Number or Float = 0;	
	var x13 as Number or Float = 0;
	var x23 as Number or Float = 0;
	var x14 as Number or Float = 0;
	var x34 as Number or Float = 0;

	var width as Number or Float = 100;
	var height as Number or Float = 100;

	function initialize(dc as Dc){
		width = dc.getWidth();
		height = dc.getHeight();
		cx = 0.5 * width;
		cy = 0.5 * height;
		x12 = cx;
		y12 = cy;
		y13 = oneThird * height;
		y12 = oneHalf * height;
		y23 = twoThirds * height;
		y14 = oneQuarter * height;
		y34 = threeQuarters * height;
		y16 = oneSixth * height;
		y56 = fiveSixths * height;
		x13 = oneThird * width;
		x23 = twoThirds * width;
		x14 = oneQuarter * width;
		x34 = threeQuarters * width;
	}

	function pointToDial(p as Array, rot as Float) as Array{
	
		var x0 = p[0];
		var y0 = p[1];
		var theta = 2 * Math.PI * rot;

		var x1 = 0.5 * (1 + (Math.cos(theta) * x0 + Math.sin(theta) * y0)) * width;
		var y1 = 0.5 * (1 + (Math.sin(theta) * x0 - Math.cos(theta) * y0)) * height;

		return [x1, y1];
	}



}