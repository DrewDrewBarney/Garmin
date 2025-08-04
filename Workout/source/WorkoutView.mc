import Toybox.Activity;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Math;

class WorkoutView extends WatchUi.DataField {

	const markWidth = 0.03;
	const markLength = 0.25;
	const pointerWidth = 0.1;
	const pointerLength = 0.25;
	const mark = [[-markWidth, 1-markLength],[-markWidth, 1], [markWidth, 1], [markWidth, 1-markLength]];
    const intensityPointer = [[-pointerWidth, 1-pointerLength],[0, 1], [pointerWidth, 1-pointerLength]];
	const distanceAheadColor = Graphics.COLOR_BLUE;
    

    //const performanceLine = [[-1.0,-0.9],[1.0,-0.9],[1.0,-1.1],[-1.0,-1.1]];
   
	private var fTimerState as Activity.TimerState = Activity.TIMER_STATE_OFF;
    private var fData as Dictionary or Null = null;
	private var fWorkoutStatus = ParseWorkout.NONE;
	private var progressGauge as GT.Gauge or Null = null;
	private var intensityNeedleGauge as GT.NeedleGauge or Null = null;
	private var aheadNeedleGauge as GT.NeedleGauge or Null = null;
	private var fIcon = null;
	

    function initialize() {
        DataField.initialize();
		progressGauge = new GT.Gauge(0.5 - 0.125, 0.5 + 0.125, Graphics.ARC_COUNTER_CLOCKWISE, 30);
		intensityNeedleGauge = new GT.NeedleGauge(-0.25, 0.25, 0.75, 1.25);
		aheadNeedleGauge = new GT.NeedleGauge(-0.25, 0.25, -25, 25);
		fIcon = WatchUi.loadResource(Rez.Drawables.Flash_64_64);
		Math.srand(System.getTimer());
    }


    function compute(info as Activity.Info){

		WorkoutStep.updateActivityInfo(info);

		fTimerState = info ? (info.timerState ? info.timerState : fTimerState) : fTimerState;
        
		fData = Application.getApp().getData();

		fWorkoutStatus = fData ? ParseWorkout.findActiveStep(fData) : fWorkoutStatus;

    }

   
    function offScreen(dc as Dc){
		GT.setDc(dc);
        GT.clear(Graphics.COLOR_BLACK);

		dc.drawBitmap(GT.cx - fIcon.getWidth()*0.5, 0, fIcon);

        var font = Graphics.FONT_MEDIUM;
        GT.setColor(Graphics.COLOR_WHITE);

        var text ="";

        if (fData){
            text = ParseWorkout.getWrapperInfo(fData);
        } else {
            text = "Downloading...";
        }
        
        dc.drawText(GT.cx, GT.cy + fIcon.getWidth()*0.5, font, text, GT.JCC);
    }

    function pauseScreen(dc as Dc){
		var r;
		GT.setDc(dc);
        GT.clear(Graphics.COLOR_BLACK);
        GT.setColor(Graphics.COLOR_DK_RED);
		r = 0.7;
        GT.fillPolyOnDial([[-r,r],[r,r],[r,-r],[-r,-r]], null);  
		GT.setColor(Graphics.COLOR_BLACK);
		r = 0.6;
        GT.fillPolyOnDial([[-r,r],[r,r],[r,-r],[-r,-r]], null);
        var font = Graphics.FONT_SMALL;
        GT.setColor(Graphics.COLOR_WHITE);
        var text = "Paused...";        
        dc.drawText(GT.cx, GT.cy, font, text, GT.JCC);
    }

	function onScreenRunning(dc as Dc){
  		
		var type = WorkoutStep.typeString;
		var color = WorkoutStep.typeColor();
		var repOfReps = WorkoutStep.reps > 1 ? WorkoutStep.rep + " / " + WorkoutStep.reps : WorkoutStep.typeString;
		var repOfRepsFont = WorkoutStep.reps > 1 ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_LARGE;

		var dataFont = Graphics.FONT_LARGE;
		var bigDataFont = Graphics.FONT_NUMBER_MEDIUM;
		var dataCol = Graphics.COLOR_WHITE;
		var dataPoint = [0,0.5];
		
		GT.setColor(dataCol);

		// MARKS ON DIAL
		GT.setColor(Graphics.COLOR_RED);
		GT.fillPolyOnDial(mark, { "rot"=> 0.0 }); 
		//GT.fillPolyOnDial(mark, { "rot"=> -0.25 }); 


		// DISTANCE AHEAD
		var p = GT.mapPointToDial(dataPoint, {"rot"=>0.75});
		GT.setColor(WorkoutStep.distanceAheadColor());
		dc.drawText(p[0], p[1], bigDataFont, WorkoutStep.distanceAhead().format("%+d"), GT.JCC);

		// PACE
		GT.setColor(dataCol);
		p = GT.mapPointToDial(dataPoint, null);
		dc.drawText(p[0], p[1], bigDataFont, Tools.timeString(WorkoutStep.currentPace(), {"minTerm"=>":"}), GT.JCC);

		intensityNeedleGauge.draw(intensityPointer, WorkoutStep.intensity());
		//System.println(WorkoutStep.intensity());

	
		// REPS
		p = GT.mapPointToDial(dataPoint, {"rot"=>0.25});
		GT.setColor(Graphics.COLOR_YELLOW);
		//GT.setColor(WorkoutStep.typeColor());
		dc.drawText(p[0], p[1], repOfRepsFont, repOfReps, GT.JCC);
	
		// DISTANCE LEFT
		p = GT.mapPointToDial(dataPoint, {"rot"=>0.5});
		GT.setColor(dataCol);
		dc.drawText(p[0], p[1], bigDataFont, Tools.zoomDistance(WorkoutStep.distanceLeft()), GT.JCC);
		GT.setColor(WorkoutStep.typeColor());
		progressGauge.draw(WorkoutStep.normalProgress(), 1.0);


		// THE TWO POINTERS ON TOP
		GT.setColor(dataCol);
		intensityNeedleGauge.draw(intensityPointer, WorkoutStep.intensity());
		//GT.setColor(distanceAheadColor);
		//aheadNeedleGauge.draw(intensityPointer, WorkoutStep.distanceAhead());
	}

	function rand(from as Number or Float, to as Number or Float){
		from = from.toNumber();
		to = to.toNumber();
		var range = to - from + 1;
		return from + Math.rand() % range;
	}

	function onScreenFinished(dc as Dc){
		GT.setDc(dc);
		GT.clear(Graphics.COLOR_PURPLE);

		for (var i = 0; i < 10 ; i++){
			var radius = rand(3, 25);
			var dx = rand(-GT.cx, GT.cx);
			var dy = rand(-GT.cy, GT.cy);
			var colors = [Graphics.COLOR_BLUE, Graphics.COLOR_ORANGE, Graphics.COLOR_PINK, Graphics.COLOR_YELLOW];
			GT.setColor(colors[rand(0,colors.size()-1)]);
			dc.fillCircle(GT.cx + dx, GT.cy + dy, radius);
		}
		GT.setColor(Graphics.COLOR_WHITE);
		var texts = ["Finished!", "Done!", "It's Over!", "Relax now!", "Enjoy the ride!", "That was fun!", "Take it easy now!"];
		var dx = rand(-15,15);
		var dy = rand(-15,15);
		dc.drawText(GT.cx + dx, GT.cy + dy, Graphics.FONT_LARGE, texts[rand(0, texts.size()-1)], GT.JCC);
	}

    function onScreen(dc as Dc){

		GT.setDc(dc);
        GT.clear(Graphics.COLOR_BLACK);
        GT.setColor(Graphics.COLOR_WHITE);

        if (fData){

            if (fWorkoutStatus == ParseWorkout.RUNNING){
				onScreenRunning(dc);
            } else {
                onScreenFinished(dc as Dc);
            }
        } else {
            dc.drawText(GT.cx, GT.cy, Graphics.FONT_SYSTEM_LARGE, "Downloading...", GT.JCC);            
        }

    }

	/*
	function errorScreen(dc as Dc){
		GT.clear(Graphics.COLOR_BLACK);
		GT.setColor(Graphics.COLOR_RED);
		dc.drawText(GT.cx, GT.cy, Graphics.FONT_SYSTEM_LARGE, "timerState is " + Tools.getInfoVal(:timerState, null), GT.JCC);            
	}
	*/


    function onUpdate(dc as Graphics.Dc){

		GT.setDc(dc);

        switch(fTimerState){
            case Activity.TIMER_STATE_OFF:
                offScreen(dc);
            	break;
            case Activity.TIMER_STATE_ON:
                onScreen(dc);
            	break;
            case Activity.TIMER_STATE_PAUSED:
            case Activity.TIMER_STATE_STOPPED:
                pauseScreen(dc);
            	break;  
            default:
				onScreen(dc);
				break;
        }

		GT.freeDc();
    }

	function onTimerLap(){
		WorkoutStep.onLap();
	}

}