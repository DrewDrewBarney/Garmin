import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Activity;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.Position;

class WorkoutAppView extends WatchUi.View {


	const markWidth = 0.03;
	const markLength = 0.333;
	const pointerWidth = 0.15;
	const pointerLength = 0.333;
	//const mark = [[-markWidth, 1-markLength],[-markWidth, 1], [markWidth, 1], [markWidth, 1-markLength]];
    //const intensityPointer = [[-pointerWidth, 1-pointerLength],[0, 1], [pointerWidth, 1-pointerLength]];
	const distanceAheadColor = Graphics.COLOR_WHITE;
    

	private var fWorkoutStatus = ParseWorkout.NONE;
	private var progressGauge as GT.Gauge or Null = null;
	private var intensityNeedleGauge as GT.NeedleGauge or Null = null;
	private var aheadNeedleGauge as GT.NeedleGauge or Null = null;
	private var fFlash = null;
	private var fAlternate as Boolean = false;

	function makePointer(width as Float, length as Float) as Array{
		return [[-width, 1.1-length],[0, 1.1], [width, 1.1-length]];
	}

	function makeMark(width as Float, length as Float) as Array{
		return [[-width, 1-length],[-width, 1], [width, 1], [width, 1-length]];
	}
	

    function initialize() {
        View.initialize();
	
		var timer = new Timer.Timer();
		timer.start(method(:tick), 1000, true );
		progressGauge = new GT.Gauge(0.5 - 0.125, 0.5 + 0.125, Graphics.ARC_COUNTER_CLOCKWISE, 25);
		intensityNeedleGauge = new GT.NeedleGauge(-0.25-0.125, -0.25+0.125, 0.75, 1.25);
		aheadNeedleGauge = new GT.NeedleGauge(-0.25, 0.25, -25, 25);
		fFlash = WatchUi.loadResource(Rez.Drawables.Flash_64_64);
    }


    function tick() as Void{

        if (Web.getData()){
            fWorkoutStatus = ParseWorkout.findActiveStep(Web.getData());
        }

		WatchUi.requestUpdate();

		fAlternate = !fAlternate;
    }


	function showSelectButton(){
		GT.clearSubscreen(Graphics.COLOR_WHITE);
		if (fAlternate){
			GT.setColor(Graphics.COLOR_BLACK);
			GT.fillPolyOnDial(makePointer(0.2, 0.2), {"rot"=>0.13});		
		}
	}

	function drawDial(dc as Dc){
		GT.setDc(dc);
		var box = WatchUi.getSubscreen();
		var x = 0.5 * (box.x + box.width);
		var y = 0.5 * (box.y + box.height);

        GT.clear(Graphics.COLOR_BLACK);
		dc.drawBitmap(GT.x15 , 5 , fFlash);
	}
   
    function offScreenDownloadStatus(dc as Dc){
		drawDial(dc);
      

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

  		var font = Graphics.FONT_SMALL;
        GT.setColor(Graphics.COLOR_WHITE);
        dc.drawText(GT.cx, GT.y23, font, text, GT.JCC);
		//showSelectButton();
    }

	function offScreenShowWorkout(dc as Dc){
		drawDial(dc);
		var text = ParseWorkout.getWorkoutString(Web.getData());
        var font = Graphics.FONT_XTINY;
        GT.setColor(Graphics.COLOR_WHITE);
		dc.drawText(GT.scrollx(), GT.y23, font, text, GT.JCC);
		showSelectButton();
	}


	// SHOW GPS STATUS BEFORE STARTING ACTIVITY
	
	function offScreenWaitGPS(dc as Dc){
		drawDial(dc);
 	
		GT.setColor(Graphics.COLOR_WHITE);
		dc.setPenWidth(3);

		var radStep = 6;

		var gpsAccuracy = Tools.getInfoVal(:currentLocationAccuracy, Position.QUALITY_NOT_AVAILABLE);
	
		for (var i = 0 ; i < gpsAccuracy ; i++){
			dc.drawCircle(GT.cx, GT.y34, (1+i) * radStep);		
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

		showSelectButton();
	}

    function pauseScreen(dc as Dc){
		GT.setDc(dc);
        GT.clear(Graphics.COLOR_BLACK);
        GT.setColor(Graphics.COLOR_DK_RED);
        GT.fillPolyOnDial([[-0.5,0.5],[0.5,0.5],[0.5,-0.5],[-0.5,-0.5]], null);
        var font = Graphics.FONT_SMALL;
        GT.setColor(Graphics.COLOR_WHITE);
        var text = "Pause..";        
        dc.drawText(GT.cx, GT.y23, font, text, GT.JCC);
    }




	function onScreenRunning(dc as Dc){
  		
		var type = WorkoutStep.typeString;
		var repOfReps = WorkoutStep.reps > 1 ? WorkoutStep.rep + " /" + WorkoutStep.reps : WorkoutStep.typeString;
		var repOfRepsFont = WorkoutStep.reps > 1 ? Graphics.FONT_NUMBER_MILD : Graphics.FONT_MEDIUM;

		var dataFont = Graphics.FONT_LARGE;
		var bigDataFont = Graphics.FONT_NUMBER_MEDIUM;
		var dataPoint = [0,0.5];

		var fCol =  WorkoutStep.typeColor();
		var bCol = fCol == Graphics.COLOR_BLACK ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;
		
		//GT.setColor(bCol);
		GT.clear(bCol);

		// MARKS ON DIAL
		GT.setColor(fCol);
		GT.fillPolyOnDial(makeMark(markWidth, markLength), { "rot"=> -0.25 }); 
		//GT.fillPolyOnDial(mark, { "rot"=> -0.25 }); 


		// DISTANCE AHEAD
		//var p = GT.mapPointToDial(dataPoint, {"rot"=>-0.0625});
		//GT.setColor(Graphics.COLOR_WHITE);
		var text = WorkoutStep.distanceAhead().format("%d");
		text = WorkoutStep.distanceAhead() < 0 ? text + "  " : text + " ";
		dc.drawText(GT.cx, GT.y14, bigDataFont, text, GT.JCC);

		// PACE
		//GT.setColor(Graphics.COLOR_WHITE);
		
		dc.drawText(GT.cx, GT.cy, bigDataFont, Tools.timeString(WorkoutStep.currentPace()) /*+ "\n" + Tools.timeString(WorkoutStep.targetPace())*/, GT.JCC);

		intensityNeedleGauge.draw(makePointer(pointerWidth, pointerLength), WorkoutStep.intensity());
		//System.println(WorkoutStep.intensity());

	
		
	
		// DISTANCE LEFT
		var p = GT.mapPointToDial(dataPoint, {"rot"=>0.5});
		//GT.setColor(dataCol);
		dc.drawText(GT.cx, GT.y34, bigDataFont, Tools.zoomDistance(WorkoutStep.distanceLeft()), GT.JCC);
		//GT.setColor(WorkoutStep.typeColor());
		progressGauge.draw(WorkoutStep.normalProgress(), 1.0);


		// THE TWO POINTERS ON TOP
		//GT.setColor(dataCol);
		intensityNeedleGauge.draw(makePointer(pointerWidth, pointerLength), WorkoutStep.intensity());
		//GT.setColor(distanceAheadColor);
		//aheadNeedleGauge.draw(makePointer(pointerWidth, pointerLength), WorkoutStep.distanceAhead());

		// REPS
		
		//p = GT.mapPointToSmallDial(, {"rot"=>0.25});
		
		//GT.setColor(Graphics.COLOR_YELLOW);
		GT.clearSubscreen(fCol);
		GT.setColor(bCol);
		dc.drawText(GT.scx, GT.scy, repOfRepsFont, repOfReps, GT.JCC);
	}


	function onScreenFinished(dc as Dc){
		GT.setDc(dc);
		GT.setColor(Graphics.COLOR_PURPLE);
		
		for (var i = 0; i < 10 ; i++){
			var radius = Math.rand(3, 25);
			var dx = Math.rand(-GT.cx, GT.cx);
			var dy = Math.rand(-GT.cy, GT.cy);
			var colors = [Graphics.COLOR_BLUE, Graphics.COLOR_ORANGE, Graphics.COLOR_PINK, Graphics.COLOR_YELLOW];
			GT.setColor(colors[Math.rand(0,colors.size()-1)]);
			dc.fillCircle(GT.cx + dx, GT.cy + dy, radius);
		}
		GT.setColor(Graphics.COLOR_WHITE);
		var texts = ["Finished!", "Done!", "It's Over!", "Relax now!", "Enjoy the ride!", "That was fun!", "Take it easy now!"];
		var dx = Math.rand(-15,15);
		var dy = Math.rand(-15,15);
		dc.drawText(GT.cx + dx, GT.cy + dy, Graphics.FONT_LARGE, texts[Math.rand(0, texts.size()-1)], GT.JCC);
	}

    function onScreen(dc as Dc){

        GT.clear(Graphics.COLOR_BLACK);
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


    function onUpdate(dc as Graphics.Dc){

		GT.setDc(dc);
	
        switch(TheController.state()){
            case TheController.OFF_SHOW_DOWNLOAD_STATUS:
                offScreenDownloadStatus(dc);
            break;
			case TheController.OFF_SHOW_WORKOUT:
				offScreenShowWorkout(dc);
			break;
			case TheController.OFF_SHOW_GPS_STATUS:
				offScreenWaitGPS(dc);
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
