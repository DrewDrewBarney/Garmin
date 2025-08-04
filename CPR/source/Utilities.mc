using Toybox.Graphics;
using Toybox.Math;

module Utilities{

	const VV = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
	

	/*
	const popupMessagePadding = 3;
	function popUpMessage(dc, fCol, bCol, font, text){
		
		var c = [0.5 * dc.getWidth(), 0.5 * dc.getHeight()];
		
		var dims = dc.getTextDimensions(text, font);
		var radius = 0.5 * Math.sqrt( dims[0] * dims[0] + dims[1] * dims[1] ) + popupMessagePadding;
		
		radius *= AlertCentre.mmPulsator.pulse();
			
		dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
		dc.fillCircle(c[0], c[1], radius + 6);
		
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
		dc.fillCircle(c[0], c[1], radius + 3);
		
		dc.setColor(bCol, Graphics.COLOR_TRANSPARENT);
		dc.fillCircle(c[0], c[1], radius);
		
		dc.setColor(fCol, Graphics.COLOR_TRANSPARENT);
		dc.drawText(c[0], c[1], font, text, VV);		
		
	}
	*/
	



}