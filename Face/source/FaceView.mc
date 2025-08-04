import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Math;
import Toybox.Weather;
import Toybox.Position;
import Toybox.ActivityMonitor;
import Toybox.Time;

class FaceView extends WatchUi.WatchFace {

	// debug
	
	const DEBUG = false;
	var mNow = null;

	// general
	const JUSTY = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
	const TEXT_COL = Graphics.COLOR_WHITE;
	const SHADOW_COL = Graphics.COLOR_BLACK;
	
	const VALUE_LOZENGE_WIDTH = 0.05;
	const INLAY_COL = Graphics.COLOR_DK_BLUE;
		

	// diall
	const DIAL_COL = Graphics.COLOR_BLACK;
	const HOT_DIAL_COL = Graphics.COLOR_DK_RED;
	
	// sunrise and sunset
	const SUN_RADIUS = 10;
	const SUNRISE_COL = Graphics.COLOR_YELLOW;
	const SUNSET_COL = Graphics.COLOR_RED;
	const SUN_TICK_WIDTH = 0.075;
	const SUN_TICK_START = 0.875;
	const SUN_TICK_END = 1.0;
	
	// moon
	const MOON_COL = Graphics.COLOR_YELLOW;
	
	// dots
	const DOT_COL = Graphics.COLOR_WHITE;
	const DOT_SIZE = 2;
	
	// hands
	
	
	// min hand
	const MIN_HAND_WIDTH = 0.075;
	const MIN_HAND_LIGHT_COL = Graphics.COLOR_WHITE;
	const MIN_HAND_DARK_COL = Graphics./*COLOR_DK_GRAY*/COLOR_WHITE;
	
	// hour hand
	const HOUR_HAND_WIDTH = 0.10;
	const HOUR_HAND_LIGHT_COL = Graphics.COLOR_WHITE;
	const HOUR_HAND_DARK_COL = Graphics./*COLOR_DK_GRAY*/COLOR_WHITE;
	const TRANS_COL = Graphics.COLOR_TRANSPARENT;
	
	// big ticks
	const BIG_TICK_WIDTH_START = 0.03;
	const BIG_TICK_WIDTH_END = 0.08;	
	const BIG_TICK_START = 0.75;
	const BIG_TICK_END = 1.0;
	const BIG_TICK_COL = Graphics.COLOR_WHITE;
	
	// little ticks
	const TICK_WIDTH = 0.02;	
	const TICK_START = 0.75;
	const TICK_END = 1.0;
	const TICK_COL = Graphics.COLOR_WHITE;
	
	const BOSS_COL = Graphics.COLOR_BLACK;
	const BOSS_RAD = 4;
	
	
	
	// day	
	const DAY_FONT = Graphics.FONT_MEDIUM;
	const DAY_FONT_COL = Graphics.COLOR_WHITE;
	const DAY_FONT_BCOL = Graphics.COLOR_TRANSPARENT;
	
	// date
	const DATE_FONT = Graphics.FONT_SMALL;
	const DATE_COL = Graphics.COLOR_BLACK;
	const DATE_BCOL = Graphics.COLOR_WHITE;
	
	// battery
	
	const BAT_FONT = Graphics.FONT_XTINY;
	const BAT_COL = Graphics.COLOR_GREEN;
	const BAT_BCOL = Graphics.COLOR_DK_GREEN;
	
	// time class variables
	var fGreg = null;
	var fShortGreg = null;
	var fSunriseGreg = null;
	var fSunsetGreg = null;
	var fUnixSeconds = 1707568962;
		
	private var fHotCount as Number = -1;
	

    function initialize() {
        WatchFace.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }
    

    
    function drawSunriseOrSunset(dc as Dc, sunGreg, col as Number){
     	
     	if (sunGreg){
     	
	      	var sunMinutes = sunGreg.hour * 60 + sunGreg.min;
	      	var dayMinutes = fShortGreg.hour * 60 + fShortGreg.min;
	      	
			var show = dayMinutes < sunMinutes && dayMinutes > sunMinutes - 6 * 60;
	      	
	      	//right12hours = true;
		    
		    if (show){

				var rot = (sunGreg.hour % 12).toFloat() / 12 + sunGreg.min.toFloat() / (12 * 60);  
				var p = mapPoint(dc,[0, 1.0], rot);
				
				// draw the main circle
				dc.setColor(col, TRANS_COL);
				dc.fillCircle(p[0], p[1], SUN_RADIUS);
				
		    	dc.setPenWidth(2);
		    	dc.drawLine(dc.getWidth() * 0.5, dc.getHeight() * 0.5, p[0], p[1]);
		    	
		    } 
			
	  	}
    }
    
    
    
    
    
    
    function drawWatchFace(dc as Dc) as Void{
    
        
      	// diall
      	
      	// clear the way
		if (DEBUG){
			dc.setColor(DIAL_COL, DIAL_COL);
			dc.clear();
		}
  		
  		
      	
      	     	 
      	// draw the dots    
		if (cold()){
			dc.setPenWidth(DOT_SIZE);
			dc.setColor(DOT_COL, TRANS_COL);
			for (var i = 0; i < 60 ; i++){
				if (i % 15 != 0 && (i+1) % 15 != 0 && (i-1) % 15 != 0){
					var theta = 2 * Math.PI * i.toFloat() / 60;
					var x1 = 0.5 * (1 + 0.99 * Math.cos(theta)) * dc.getWidth();
					var y1 = 0.5 * (1 + 0.99 * Math.sin(theta)) * dc.getHeight();
					var x2 = 0.5 * (1 + 0.925 * Math.cos(theta)) * dc.getWidth();
					var y2 = 0.5 * (1 + 0.925 * Math.sin(theta)) * dc.getHeight();
					dc.drawLine(x1,y1,x2,y2);
				}
			}
		}
 
      	
      	// draw the ticks
     	var tick = [[-TICK_WIDTH, TICK_START], [-TICK_WIDTH, TICK_END], [TICK_WIDTH, TICK_END], [TICK_WIDTH, TICK_START]];
      	for (var i = 0 ; i < 12 ; i++){
      		if (i % 3){
	      		var rot = i.toFloat() / 12;
	      		var _tick = mapPoly(dc, tick, rot);
	         	dc.setColor(TICK_COL, TRANS_COL);
	      		dc.fillPolygon(_tick);
	      	}
      	}
      	
   
   		// draw the big ticks
      	var bigTickLeftSource = [[-BIG_TICK_WIDTH_START, BIG_TICK_START], [-BIG_TICK_WIDTH_START, BIG_TICK_END], [-BIG_TICK_WIDTH_END, BIG_TICK_END], [-BIG_TICK_WIDTH_END, BIG_TICK_START]];
      	var bigTickRightSource = [[BIG_TICK_WIDTH_START, BIG_TICK_START], [BIG_TICK_WIDTH_START, BIG_TICK_END], [BIG_TICK_WIDTH_END, BIG_TICK_END], [BIG_TICK_WIDTH_END, BIG_TICK_START]];
      	
      	for (var i = 0 ; i < 4 ; i++){
      		var rot = i.toFloat() / 4;
      		var bigTickLeft = mapPoly(dc, bigTickLeftSource, rot);
      		var bigTickRight = mapPoly(dc, bigTickRightSource, rot);
      		
         	
         	dc.setColor(BIG_TICK_COL, TRANS_COL);
      		dc.fillPolygon(bigTickLeft);
//         	dc.setColor(rightCol, TRANS_COL);
      		dc.fillPolygon(bigTickRight);
      	}
      	
      	
      	// draw battery
		
	    var battery = System.getSystemStats().battery;
		drawValue(dc, battery, 0.5);


		// show activity
      	var info = ActivityMonitor.getInfo();
		// draw steps
		if (info has :stepGoal){
			var stepsPercent = info.stepGoal > 0 ? 100.0 * info.steps / info.stepGoal : 0;
			drawValue(dc, stepsPercent, 0.75);
		}
	
		
		// draw floors
		if (info has :floorsClimbedGoal){
			var floorsPercent = info.floorsClimbedGoal > 0 ? 100.0 * info.floorsClimbed / info.floorsClimbedGoal : 0;
			drawValue(dc, floorsPercent, 0.25);  	
		}
		
        
        
        // hour hand
        
        var hourRot = (fShortGreg.hour % 12).toFloat() / 12 + fShortGreg.min.toFloat() / (12 * 60);    
         //hourRot = 0.123;
       
         
        var hourHandLeft = [[0,-0.18], [-HOUR_HAND_WIDTH,0], [-0.5 * HOUR_HAND_WIDTH, 0.5], [0,0.6]];
        
        
        var hourHandRight = [[0,-0.18], [HOUR_HAND_WIDTH,0], [0.5 * HOUR_HAND_WIDTH, 0.5], [0, 0.6]];
        
        var hourInlay =     [[0, 0.175],[-0.333 * HOUR_HAND_WIDTH, 0.15], [0, 0.4],
        					[0.333 * HOUR_HAND_WIDTH, 0.15]
        ];
        
        
        
        hourHandLeft = mapPoly(dc, hourHandLeft, hourRot);
        hourHandRight = mapPoly(dc, hourHandRight, hourRot);
        hourInlay = mapPoly(dc, hourInlay, hourRot);
        
        var leftCol, rightCol;
        
        if (hourRot < 0.5){
        	leftCol = HOUR_HAND_LIGHT_COL;
        	rightCol = HOUR_HAND_DARK_COL;
        } else {
        	leftCol = HOUR_HAND_DARK_COL;
        	rightCol = HOUR_HAND_LIGHT_COL;        	
        }
        dc.setColor(leftCol, TRANS_COL);
        dc.fillPolygon(hourHandLeft);
        dc.setColor(rightCol, TRANS_COL);
        dc.fillPolygon(hourHandRight);
		if (cold()){
			dc.setColor(INLAY_COL, TRANS_COL);
			dc.fillPolygon(hourInlay);
		}
        
         
        
        
        // minute hand
        var minRot = fShortGreg.min.toFloat() / 60;   
          
        var minHandLeft = [[0,-0.18], [-MIN_HAND_WIDTH,0],[-0.7 * MIN_HAND_WIDTH, 0.7], [0, 0.95]];        
        var minHandRight = [[0,-0.18], [MIN_HAND_WIDTH,0],[0.7 * MIN_HAND_WIDTH, 0.7], [0, 0.95]];
        var minHandInlay =     [[0, 0.175],[-0.333 * MIN_HAND_WIDTH, 0.15], [0, 0.6],
        					[0.333 * MIN_HAND_WIDTH, 0.15]
        ];
        
        minHandLeft = mapPoly(dc, minHandLeft, minRot);
        minHandRight = mapPoly(dc, minHandRight, minRot);
        minHandInlay = mapPoly(dc, minHandInlay, minRot);
        
        if (minRot < 0.5){
        	leftCol = MIN_HAND_LIGHT_COL;
        	rightCol = MIN_HAND_DARK_COL;
        } else {
        	leftCol = MIN_HAND_DARK_COL;
        	rightCol = MIN_HAND_LIGHT_COL;        	
        }
        
        dc.setColor(leftCol, TRANS_COL);
        dc.fillPolygon(minHandLeft);
        dc.setColor(rightCol, TRANS_COL);
        dc.fillPolygon(minHandRight);

		if (cold()){
			dc.setColor(INLAY_COL, TRANS_COL);
			dc.fillPolygon(minHandInlay);
		}
        
        
        
        // Best spot to draw on dial wrt hour and minute hands
      
        var gapRot = 0.5 * (hourRot + minRot);
        gapRot = (hourRot - minRot).abs() > 0.5 ? gapRot : gapRot + 0.5;
        
        //System.println("hourRot " + hourRot.toString() + " minRot " + minRot.toString() + " midRot " + gapRot1.toString());
        
        //gapRot = gapRot < 0.5 ? 0.5 + gapRot : gapRot;
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_BLACK);
       	var p = mapPoint(dc,[0, 0.44], gapRot);
      
		var dayOfWeekString = fGreg.day_of_week.substring(0,2);
		var dayOfMonthString = fGreg.day.format("%02d");
		var displayDate = " " + dayOfWeekString + " " + dayOfMonthString + " ";
		
		// drew the text
		dc.setColor(DAY_FONT_COL, DAY_FONT_BCOL);
		dc.drawText(p[0], p[1], DAY_FONT, displayDate, JUSTY);
		//dc.drawText(1 + 0.5 * dc.getWidth(), 0.34 * dc.getHeight(), DAY_FONT, dayOfMonthString, JUSTY);
        
        
        
        // Sunrise/Sunset
      	
      	drawSunriseOrSunset(dc, fSunriseGreg, SUNRISE_COL);
      	drawSunriseOrSunset(dc, fSunsetGreg, SUNSET_COL);
      	
      	
      	// boss
        
        //dc.setColor(BOSS_COL, TRANS_COL);
        //dc.fillCircle(0.5 * dc.getWidth(), 0.5 * dc.getHeight(), BOSS_RAD); 
      	
      	
      	// draw the moon
		dc.setColor(HOUR_HAND_LIGHT_COL, TRANS_COL);
        dc.fillPolygon(mapPoly(dc, crescent([0,0], 0.1, 0.5), 0.0));
		dc.setColor(INLAY_COL, TRANS_COL);
        dc.fillPolygon(mapPoly(dc, crescent([0,0], 0.08, 0.5), 0.0));
		dc.setColor(INLAY_COL, TRANS_COL);
        dc.fillPolygon(mapPoly(dc, crescent([0,0], 0.06, 0.5), 0.0));
		dc.setColor(MOON_COL, TRANS_COL);
        dc.fillPolygon(mapPoly(dc, crescent([0,0], 0.06, calculateMoonPhase(mNow)), 0.0));
		
      	
  	
        
    }
    
    
   	function drawValue(dc as Dc, percent as Float, rot as Float) as Void{
   		var col;
		if (percent <= 10){
	    	col = Graphics.COLOR_RED;
	    } else if (percent <= 50){
	    	col = Graphics.COLOR_BLUE;
	    } else {
	    	col = Graphics.COLOR_GREEN;
	    }
		
		var start = BIG_TICK_START + (100 - percent) * (BIG_TICK_END - BIG_TICK_START) / 100;
		var poly = [[-VALUE_LOZENGE_WIDTH, start], [-VALUE_LOZENGE_WIDTH, BIG_TICK_END], [VALUE_LOZENGE_WIDTH, BIG_TICK_END], [VALUE_LOZENGE_WIDTH, start]];
		poly = mapPoly(dc, poly, rot);
  		dc.setColor(col, TRANS_COL);
  		dc.fillPolygon(poly);
  	}
  	
  	
  	function drawWhenHot(dc as Dc) as Void{
  	
		var battery = System.getSystemStats().battery;
		var text = fGreg.hour.format("%0.2d") + ":" + fGreg.min.format("%0.2d") + "\n";
		text += " " + battery.format("%0.2d") + "%";
		dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
		dc.drawText(dc.getWidth()*0.5, dc.getHeight()*0.5, Graphics.FONT_NUMBER_MEDIUM, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

		if (battery < 25){
			dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
			dc.fillRectangle(0, 0.01 * (100.0 - battery) * dc.getHeight(), dc.getWidth(), 0.01 * battery * dc.getHeight()+1);
		}
	    
	    // draw percent
	    /*
		var batString = " " + battery.format("%2d") + "%";
		dc.setColor(TEXT_COL, TRANS_COL);		    
		dc.drawText(0.5 * dc.getWidth(), 0.83 * dc.getHeight(), BAT_FONT, " " + batString + " ", JUSTY);
		*/
		//// draw lozenges	
	
        
    }
    
    
    

    // Update the view
    function onUpdate(dc as Dc) as Void {
     
   		// update the hour and minute
   		
    	if (DEBUG){
    		mNow =  new Time.Moment(fUnixSeconds);
    		fUnixSeconds+=3711;
    	} else {
    		mNow = Time.now();
    	}
    	
		fGreg = Time.Gregorian.info(mNow, Time.FORMAT_MEDIUM);
	    fShortGreg = Time.Gregorian.info(mNow, Time.FORMAT_SHORT);    	
    	
		if (Toybox has :Weather && Toybox has :Position){
			var position = Position.getInfo().position;
			if (position != null){
				var sunriseMoment = Weather.getSunrise(position, mNow);
				var sunsetMoment = Weather.getSunset(position, mNow);
				if (sunriseMoment != null){
					fSunriseGreg = Time.Gregorian.info(sunriseMoment, Time.FORMAT_SHORT);
				}
				if (sunsetMoment != null){
					fSunsetGreg = Time.Gregorian.info(sunsetMoment, Time.FORMAT_SHORT);
				}
			}
		}
    		
    	// draw the watch face	

		drawWatchFace(dc);

		/*
	
		if (hot()){ 
			drawWhenHot(dc);
		} else if (cold()) {
			drawWatchFace(dc);
		}
		*/
		
        
        // important, ensures one off hot refresh
        updateHotState();
        //System.println(fHotCount);

		
    }
    
    
    
    
    
    // DRAW THE MOON STUFF
    
    function calculateMoonPhase(now){
		var aPastNew = Time.Gregorian.moment( REFERENCE_NEW_MOON );
		var phase = (now.value() - aPastNew.value()) / SECONDS_IN_LUNATION;
		return phase - phase.toNumber();
	}
	
	const SECONDS_IN_A_DAY = 24 * 60 * 60;
	const SECONDS_IN_LUNATION = SECONDS_IN_A_DAY * 29.530588;  //(seconds from new to new moon not for one lunar orbit)
	
	const REFERENCE_NEW_MOON={
		:year=>2020, 
		:month=>9, 
		:day=>17, 
		:hour=>6, 
		:minute=>14, 
		:second=>5
	};
    
    
    function partEllipse(fromPoint, toPoint, allPoints, rx, ry){
    	var p =[];
     	for (var i = fromPoint ; i <= toPoint ; i++){
    		var theta = i * 2 * Math.PI / allPoints;
    		var x = rx * Math.sin(theta);
    		var y = ry * Math.cos(theta);
    		p.add([x,y]);
    	}
    	return p;
    }
    
    function crescent(p as Array, r as Float, phase as Float){
    	var numPoints = 12;
    	var result = [];
    	//var p = [0,0];
    	//var r = 0.2;	
    	var r1 = 0.1;
    	var r2 = 0.05;
    	
    	var theta;
    	
    	if (phase <= 0.5){
    		theta = 2 * Math.PI * phase;
    		r1 = r;
    		r2 = r * Math.cos(theta);
    	} else {
    		theta = 2 * Math.PI * phase;
    		r1 = -r * Math.cos(theta);
    		r2 = -r;
    	}
    	
    	
    	var omega;
    
    	for (var i = 0 ; i < numPoints ; i++){
    		omega = Math.PI * i / (numPoints - 1);
    		var x = p[0] + r1 * Math.sin(omega);
    		var y = p[1] + r * Math.cos(omega);
    		result.add([x,y]);
    	}
    	
     	for (var i = numPoints-1 ; i > 0 ; i--){
    		omega = Math.PI * i / (numPoints - 1);
    		var x = p[0] + r2 * Math.sin(omega);
    		var y = p[1] + r * Math.cos(omega);
    		result.add([x,y]);
    	}
    	
    	return result;
    	
    }
    
    
    /*
    
	const moonPoints = 32;
	
  	function drawMoon(dc, now, R, rot, r, fCol, bCol){
  	
  		System.println("drawing moon");
  	 	
  	   	var latitude = position().toDegrees()[0];
  	   	  		
  		var phase = calculateMoonPhase(now);
  		
  		var omega = latitude >= 0 ? 0 : 0.5;  // rotation of moon light dark axis in clock rots
		 		  		
  		// the moon background
  		 	
	   	var pMoonBackground = partEllipse(0, moonPoints, moonPoints, r, r);
	   	pMoonBackground = mapPoly(dc, pMoonBackground, rot);
	   	dc.setColor(bCol, bCol);
	   	dc.fillPolygon(pMoonBackground);	
	   	
	   	// the light part of the visible moon 
	   		   	
	   	var rLeft = 1;
	   	var rRight = 1;
	   	if (phase <= 0.5){
	   		rLeft = 1 - 4 * phase;
	   		rRight = 1;
	   	} else if (phase > 0.5){
	   		rLeft = -1;
	   		rRight = 1 - 4 * (phase - 0.5);
	   	}
	   	var pMoonLeft = mapPoly(0, moonPoints / 2, moonPoints, rLeft * r, r);
	    var pMoonRight = Transforms(0, moonPoints / 2, moonPoints, rRight * r, r);
	   	var pMoon = pMoonLeft.addAll(pMoonRight.reverse());   	
	   	//var pMoon = pMoonLeft;
	   	pMoon = Transforms.transform(dc, pMoon, omega, R, rot);
	   	dc.setColor(fCol, bCol);
	   	dc.fillPolygon(pMoon);	 
	   	
	}
	
	
	function calculateMoonPhase(now){
		var aPastNew = Gregorian.moment( REFERENCE_NEW_MOON );
		var phase = (now.value() - aPastNew.value()) / SECONDS_IN_LUNATION;
		return phase - phase.toNumber();
	}
	
	
	// END DRAW THE MOON STUFF
	
	*/
    
    
    function mapPoint(dc as Graphics.Dc, point as Array, rotation as Float) as Array{
    	var theta = rotation * 2 * Math.PI;
    	var x = point[0];
    	var y = point[1];
    	var width = dc.getWidth();
    	var height = dc.getHeight();
    	var xOffset = 0;
    	var yOffset = 0;
    	
   
    	var x1 = xOffset + 0.5 * ( width * ( 1 + x * Math.cos(theta) + y * Math.sin(theta)));
    	var y1 = yOffset + 0.5 * ( height * ( 1 + x * Math.sin(theta) - y * Math.cos(theta)));
    	return [ x1, y1 ];
    }
    
    function mapPoly(dc as Graphics.Dc/*, window as Graphics.BoundingBox*/, poly as Array, rotation as Float){
    	var result = [];
    	for (var i = 0 ; i < poly.size() ; i++){
    		result.add(mapPoint(dc, poly[i], rotation));
    	}
    	return result;
    }
    
    /*
    function drawPoly(dc as Graphics.Dc, poly as Array){
    	for (var i = 0 ; i < poly.size() ; i++){
    		var p = poly[i];
    		dc.fillCircle(p[0], p[1], 5);
    	}    
    }
    */

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }




	// fHotCount is tristate, -1, 0, 1  -1 is not hot, 0 is hot for first time, 1 is old hot

	function updateHotState(){
		if (fHotCount == 0){
			fHotCount++;
		}
	}
	
	function cold(){
		return fHotCount < 0;
	}
	
	function freshHot(){
		return fHotCount == 0;
	}
	
	function oldHot(){
		return fHotCount > 0;
	}
	
	function hot(){
		return fHotCount >= 0;
	}
	


    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    	fHotCount = 0;
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    	fHotCount = -1;
    }

}
