import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Activity;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.Position;

class WorkoutAppView extends WatchUi.View {

 	private var fTimer as Timer.Timer or Null = null;


	const markWidth = 0.03;
	const markLength = 0.25;
	const pointerWidth = 0.2;
	const pointerLength = 0.5;
	//const mark = [[-markWidth, 1-markLength],[-markWidth, 1], [markWidth, 1], [markWidth, 1-markLength]];
    //const intensityPointer = [[-pointerWidth, 1-pointerLength],[0, 1], [pointerWidth, 1-pointerLength]];
	const distanceAheadColor = Graphics.COLOR_BLUE;
    

	private var fWorkoutStatus = ParseWorkout.NONE;
	private var progressGauge as GT.Gauge or Null = null;
	private var intensityNeedleGauge as GT.NeedleGauge or Null = null;
	private var aheadNeedleGauge as GT.NeedleGauge or Null = null;
	private var fFlash = null;
	private var fCounter = 0;

	function makePointer(width as Float, length as Float) as Array{
		return [[-width, 1-length],[0, 1], [width, 1-length]];
	}

	function makeMark(width as Float, length as Float) as Array{
		return [[-width, 1-length],[-width, 1], [width, 1], [width, 1-length]];
	}
	

    function initialize() {
        View.initialize();
	
		fTimer = new Timer.Timer();
		fTimer.start(method(:tick1000), 1000, true );
		progressGauge = new GT.Gauge(0.5 - 0.125, 0.5 + 0.125, Graphics.ARC_COUNTER_CLOCKWISE, 30);
		intensityNeedleGauge = new GT.NeedleGauge(-0.25, 0.25, 0.75, 1.25);
		aheadNeedleGauge = new GT.NeedleGauge(-0.25, 0.25, -25, 25);
		fFlash = WatchUi.loadResource(Rez.Drawables.Flash_64_64);
    }


    function tick1000() as Void{

        if (Web.getData()){
            fWorkoutStatus = ParseWorkout.findActiveStep(Web.getData());
        }

		WorkoutStep.tick1000();

		WatchUi.requestUpdate();

		fCounter++;
    }


	function showSelectButton(){
		GT.setColor(Graphics.COLOR_WHITE);
		GT.fillPolyOnDial(makePointer(0.1, 0.1), {"rot"=>0.1735});
	}

	function drawDial(dc as Dc){
		GT.setDc(dc);
        GT.clear(Graphics.COLOR_BLACK);
		dc.drawBitmap(GT.cx - 0.5 * fFlash.getWidth(), 0.125 * fFlash.getHeight(), fFlash);
	}
   
    function offScreenDownloadStatus(dc as Dc){
		drawDial(dc);
		showSelectButton();
        var font = Graphics.FONT_SMALL;
        GT.setColor(Graphics.COLOR_WHITE);

        var text ="";

		switch(Web.getOutcome()){
			case Web.NOT_DONE_YET:
				text = "DOWNLOADING...";
				break;
			case Web.DONE_DOWNLOADED_DATA:
				text = ParseWorkout.getWrapperInfo(Web.getData()) + "\n(FROM WEB)";
				showSelectButton();
				break;
			case Web.DONE_STORED_DATA:
				text = ParseWorkout.getWrapperInfo(Web.getData()) + "\n(FROM STORE)";
				showSelectButton();
				break;
			case Web.DONE_NO_DATA:
				text = "CHECK EMAIL\n& PASSWORD\nIN SETTINGS";
				break;
			default:
		}

        
        dc.drawText(GT.cx, GT.cy, font, text, GT.JCC);
    }

	function offScreenShowWorkout(dc as Dc){
		drawDial(dc);
		showSelectButton();
		var text = ParseWorkout.getWorkoutString(Web.getData());
        var font = Graphics.FONT_TINY;
        GT.setColor(Graphics.COLOR_WHITE);
		dc.drawText(GT.cx, GT.cy, font, text, GT.JCC);
	}

	function offScreenShowPower(dc as Dc){
		drawDial(dc);
		showSelectButton();
		var text = ParseWorkout.getPacePowerRel(Web.getData());
        var font = Graphics.FONT_SMALL;
        GT.setColor(Graphics.COLOR_WHITE);
		dc.drawText(GT.cx, GT.cy, font, text, GT.JCC);
	}



	// SHOW GPS STATUS BEFORE STARTING ACTIVITY
	
	function offScreenWaitGPS(dc as Dc){
		drawDial(dc);
		showSelectButton();
 	
		GT.setColor(Graphics.COLOR_DK_GREEN);
		dc.setPenWidth(3);

		var radStep = 6;

		var gpsAccuracy = Tools.getInfoVal(:currentLocationAccuracy, Position.QUALITY_NOT_AVAILABLE);
	
		for (var i = 0 ; i < gpsAccuracy ; i++){
			dc.drawCircle(GT.cx, 1.4 * GT.cy, (1+i) * radStep);		
		}
		
		var text = {
			Position.QUALITY_NOT_AVAILABLE=>"wait for GPS",
			Position.QUALITY_LAST_KNOWN=>"wait for GPS",
			Position.QUALITY_POOR=>"GPS weak",
			Position.QUALITY_USABLE=>"GPS usable",
			Position.QUALITY_GOOD=>"GPS good"
		}[gpsAccuracy];
			
       	var font = Graphics.FONT_LARGE;
        GT.setColor(Graphics.COLOR_WHITE);
		dc.drawText(GT.cx, GT.cy, font, text, GT.JCC);


	}

    function pauseScreen(dc as Dc){
		GT.setDc(dc);
        GT.clear(Graphics.COLOR_BLACK);
        GT.setColor(Graphics.COLOR_DK_RED);
        GT.fillPolyOnDial([[-0.5,0.5],[0.5,0.5],[0.5,-0.5],[-0.5,-0.5]], null);
        var font = Graphics.FONT_SMALL;
        GT.setColor(Graphics.COLOR_WHITE);
        var text = "Pause..";        
        dc.drawText(GT.cx, GT.cy, font, text, GT.JCC);
    }


	function onScreenRunning(dc as Dc){
		switch(TheController.fPage){
			case 0:
				onScreenRunningPage1(dc);
				break;
			case 1:
				onScreenRunningPage2(dc);
				break;
			default:
				break;
		}
	}

	function onScreenRunningPage2(dc as Dc){
		var type = WorkoutStep.typeString;
		var color = WorkoutStep.typeColor();
		var repOfReps = WorkoutStep.reps > 1 ? WorkoutStep.rep + " / " + WorkoutStep.reps : WorkoutStep.typeString;
		var repOfRepsFont = WorkoutStep.reps > 1 ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_LARGE;
		var dataFont = Graphics.FONT_LARGE;
		var bigDataFont = Graphics.FONT_NUMBER_MEDIUM;
		var hugeDataFont = Graphics.FONT_NUMBER_HOT;
		var dataCol = Graphics.COLOR_WHITE;
		var shadowCol = Graphics.COLOR_BLACK;
		var dataPoint = [0,0.5];

	// DISTANCE LEFT
		var p = GT.mapPointToDial(dataPoint, {"rot"=>0.5});
		GT.setColor(dataCol);
		dc.drawText(p[0], p[1], bigDataFont, Tools.zoomDistance(WorkoutStep.distanceLeft()), GT.JCC);
		GT.setColor(WorkoutStep.typeColor());
		progressGauge.draw(WorkoutStep.normalProgress(), 1.0);
	
		// REPS
		p = GT.mapPointToDial([0,0], {});
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_YELLOW);
		dc.drawText(p[0], p[1], repOfRepsFont, " " + repOfReps + " ", GT.JCC);

		// HR
		GT.setColor(dataCol);
		p = GT.mapPointToDial(dataPoint, null);
		shadowCol = fCounter %2 ? shadowCol : Graphics.COLOR_RED;
		GT.drawShadowedText(p, bigDataFont, WorkoutStep.currentHeartRate().format("%d"), GT.JCC, dataCol, shadowCol);
		
	}

	function onScreenRunningPage1(dc as Dc){
  		
		var type = WorkoutStep.typeString;
		var color = WorkoutStep.typeColor();
		var repOfReps = WorkoutStep.reps > 1 ? WorkoutStep.rep + " / " + WorkoutStep.reps : WorkoutStep.typeString;
		var repOfRepsFont = WorkoutStep.reps > 1 ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_LARGE;

		var dataFont = Graphics.FONT_LARGE;
		var bigDataFont = Graphics.FONT_NUMBER_MEDIUM;
		var hugeDataFont = Graphics.FONT_NUMBER_HOT;
		var dataCol = Graphics.COLOR_WHITE;
		var shadowCol = Graphics.COLOR_BLACK;
		var dataPoint = [0,0.5];
		
		GT.setColor(dataCol);

		// MARKS ON DIAL
		GT.setColor(Graphics.COLOR_PINK);
		GT.fillPolyOnDial(makeMark(markWidth, markLength), { "rot"=> 0.0 }); 
		//GT.fillPolyOnDial(mark, { "rot"=> -0.25 }); 

		// THE TWO POINTERS ON DIAL BUT UNDER EVERYTHING ELSE
		GT.setColor(distanceAheadColor);
		aheadNeedleGauge.draw(makePointer(pointerWidth, pointerLength), WorkoutStep.distanceAhead());
		GT.setColor(dataCol);
		intensityNeedleGauge.draw(makePointer(pointerWidth, pointerLength), WorkoutStep.intensity());


		// DISTANCE AHEAD
		var p = GT.mapPointToDial(dataPoint, {"rot"=>0.75});
		GT.drawShadowedText(p, hugeDataFont, WorkoutStep.distanceAhead().format("%d"), GT.JCC, WorkoutStep.distanceAheadColor(), Graphics.COLOR_BLACK);

		// PACE
		GT.setColor(dataCol);
		p = GT.mapPointToDial(dataPoint, null);
		GT.drawShadowedText(p, bigDataFont, Tools.timeString(WorkoutStep.currentPace()) /*+ "\n" + Tools.timeString(WorkoutStep.targetPace())*/, GT.JCC, dataCol, shadowCol);

		//intensityNeedleGauge.draw(makePointer(pointerWidth, pointerLength), WorkoutStep.intensity());
		//System.println(WorkoutStep.intensity());

		/*/ POWER
		GT.setColor(dataCol);
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
		p = GT.mapPointToDial([0,0], null);
		GT.drawShadowedText(p, bigDataFont, WorkoutStep.currentPower().format("%.0f"), GT.JCC, dataCol, shadowCol);
		*/


	
		// REPS
		p = GT.mapPointToDial(dataPoint, {"rot"=>0.25});
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_YELLOW);
		dc.drawText(p[0], p[1], repOfRepsFont, " " + repOfReps + " ", GT.JCC);
	
		// DISTANCE LEFT
		p = GT.mapPointToDial(dataPoint, {"rot"=>0.5});
		GT.setColor(dataCol);
		dc.drawText(p[0], p[1], bigDataFont, Tools.zoomDistance(WorkoutStep.distanceLeft()), GT.JCC);
		GT.setColor(WorkoutStep.typeColor());
		progressGauge.draw(WorkoutStep.normalProgress(), 1.0);


		
		
	}


	function grooveyMessages(dc as Dc, messages as Array){
		GT.setDc(dc);
		GT.clear(Graphics.COLOR_BLACK);
		
		for (var i = 0; i < 10 ; i++){
			var radius = Math.rand(3, 25);
			var dx = Math.rand(-GT.cx, GT.cx);
			var dy = Math.rand(-GT.cy, GT.cy);
			var colors = [Graphics.COLOR_BLUE, Graphics.COLOR_ORANGE, Graphics.COLOR_PINK, Graphics.COLOR_YELLOW];
			GT.setColor(colors[Math.rand(0,colors.size()-1)]);
			dc.fillCircle(GT.cx + dx, GT.cy + dy, radius);
		}
		GT.setColor(Graphics.COLOR_WHITE);
		var dx = Math.rand(-15,15);
		var dy = Math.rand(-15,15);
		dc.drawText(GT.cx + dx, GT.cy + dy, Graphics.FONT_LARGE, messages[Math.rand(0, messages.size()-1)], GT.JCC);
	}


	function onScreenFinished(dc as Dc){
		grooveyMessages(dc, ["Finished!", "Done!", "It's Over!", "Relax now!", "Enjoy the ride!", "That was fun!", "Take it easy now!"]);
	}

    function onScreen(dc as Dc){

		var backgroundColor = WorkoutStep.usingPower() ? Graphics.COLOR_DK_GRAY : Graphics.COLOR_BLACK;
        GT.clear(backgroundColor);
        GT.setColor(Graphics.COLOR_WHITE);

        if (Web.getData()){

            if (fWorkoutStatus == ParseWorkout.RUNNING){
				onScreenRunning(dc);
            } else {
				onScreenFinished(dc);
            }
        } else {
            dc.drawText(GT.cx, GT.cy, Graphics.FONT_SYSTEM_LARGE, "Downloading...", GT.JCC);            
        }

    }

	function offShowQuitting(dc as Dc){
		grooveyMessages(dc, ["Thanks for\nusing this App!"]);
	}


    function onUpdate(dc as Graphics.Dc){

		GT.setDc(dc);
	
        switch(TheController.state()){
            case TheController.OFF_SHOW_DOWNLOAD_STATUS:
                offScreenDownloadStatus(dc);
            break;
			case TheController.OFF_SHOW_WORKOUT:
				offScreenShowWorkout(dc);
			break;

			case TheController.OFF_SHOW_POWER:
				offScreenShowPower(dc);
			break;

			case TheController.OFF_SHOW_GPS_STATUS:
				offScreenWaitGPS(dc);
			break;

			case TheController.OFF_SHOW_QUITTING:
				offShowQuitting(dc);
			break;
			
            case TheController.ON:
                onScreen(dc);
            break;
            case TheController.PAUSED:
            case TheController.STOPPED:
                pauseScreen(dc);
            break;  
            default:
                offScreenDownloadStatus(dc);
        }

		GT.freeDc();
    }

	function onTimerLap(){
		WorkoutStep.onLap();
	}



    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }


    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }


}
