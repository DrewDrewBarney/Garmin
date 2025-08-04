

import Toybox.Activity;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Application;

module TheController{


	// STATES
	const ON = Activity.TIMER_STATE_ON;
	const PAUSED = Activity.TIMER_STATE_PAUSED;
	const STOPPED = Activity.TIMER_STATE_STOPPED;
	
	// SUBSTATES
	const OFF_SHOW_DOWNLOAD_STATUS = Activity.TIMER_STATE_ON + 1000;
	const OFF_SHOW_WORKOUT = OFF_SHOW_DOWNLOAD_STATUS + 1;
	const OFF_SHOW_POWER = OFF_SHOW_WORKOUT + 1;
	const OFF_SHOW_GPS_STATUS = OFF_SHOW_POWER + 1;
	const OFF_SHOW_QUITTING = OFF_SHOW_GPS_STATUS + 1;


	var fSubState = OFF_SHOW_DOWNLOAD_STATUS;
	
	var fPage = 0;
	var fNumberOfPages = 2;

	// THE STATE

	function state() as Number{
		var timerState = Tools.getInfoVal(:timerState, Activity.TIMER_STATE_OFF);
		return timerState == Activity.TIMER_STATE_OFF ? fSubState : timerState ;
	}

	function setSubState(subState as Number) as Void{
		fSubState = subState;
	}

	// THE TRIGGERS

	function onSelect() as Boolean{
		switch(Web.getOutcome()){
		case Web.DONE_STORED_DATA:
		case Web.DONE_DOWNLOADED_DATA:
			switch(state()){
				case OFF_SHOW_DOWNLOAD_STATUS:
					setSubState(OFF_SHOW_WORKOUT);
					break;
				case OFF_SHOW_WORKOUT:
					WorkoutStep.tryToUsePower();
					if (WorkoutStep.usingPower()){
						paceOrFpepMenu();
					} else {
						setSubState(OFF_SHOW_GPS_STATUS);
						TheSession.start();
						//TheSession.pause();
					}
					break;
				
				case OFF_SHOW_GPS_STATUS:
					fPage = 0;
					TheSession.start();
					break;
				case ON:
					TheSession.pause();
					pauseMenu();
					break;
				case PAUSED:
				case STOPPED:
					TheSession.resume();
					break;
				case OFF_SHOW_QUITTING:
					//WatchUi.popView(WatchUi.SLIDE_RIGHT);
					break;

				default:
			}
			break;
		case Web.DONE_NO_DATA:
			//WatchUi.popView(WatchUi.SLIDE_RIGHT);
			break;
		}	
		return true;
	}

	function onBack() as Boolean{
		switch(state()){
		
			case OFF_SHOW_DOWNLOAD_STATUS:
				WatchUi.popView(WatchUi.SLIDE_RIGHT);
				break;			
			case OFF_SHOW_WORKOUT:
				setSubState(OFF_SHOW_DOWNLOAD_STATUS);
				break;			
			case OFF_SHOW_GPS_STATUS:
				setSubState(OFF_SHOW_WORKOUT);		
				TheController.onSelect();			
				break;
			case ON:
				lap();
				break;
			case PAUSED:
			case STOPPED:
				onSelect();
				break;
			case OFF_SHOW_QUITTING:				
				WatchUi.popView(WatchUi.SLIDE_RIGHT);
				break;
			default:				
				break;
		}
		return true;
	}

	function onUp() as Boolean{
		switch(state()){
			case ON:
				fPage = (fNumberOfPages +fPage - 1) % fNumberOfPages;
				break;
		}
		return true;
	}

	function onDown() as Boolean{
		switch(state()){
			case ON:
				fPage = (fNumberOfPages + fPage + 1) % fNumberOfPages;
				break;
		}
		return true;
	}


	function lap(){
		WorkoutStep.onLap();
		TheSession.lap();
		return true;
	}


	function pauseMenu(){
		var menu = new WatchUi.Menu2({:title=>"Paused"});
        var delegate = new WorkoutAppMenuDelegate();
		var resume = new WatchUi.MenuItem("Resume", null, :resume, {});
		var finish = new WatchUi.MenuItem("Finish & Save", null, :finish, {});
		var discard = new WatchUi.MenuItem("Finish & Discard", null, :discard, {});
		menu.addItem(resume);
		menu.addItem(finish);
		menu.addItem(discard);
        
        WatchUi.pushView(menu, delegate, WatchUi.SLIDE_RIGHT);
	}

	function yesOrNoMenu(){
		var menu = new WatchUi.Menu2({:title=>"Really?"});
        var delegate = new YesOrNoMenuDelegate();
		var cancel = new WatchUi.MenuItem("Cancel", null, :cancel, {});
		var discard = new WatchUi.MenuItem("Discard", null, :discard, {});
		menu.addItem(cancel);
		menu.addItem(discard);        
        WatchUi.pushView(menu, delegate, WatchUi.SLIDE_RIGHT);
	}

function paceOrFpepMenu(){
		var menu = new WatchUi.Menu2({:title=>"Pace or FP2?"});
        var delegate = new paceOrFpepMenuDelegate();
		var pace = new WatchUi.MenuItem("Pace", null, :pace, {});
		var fpep = new WatchUi.MenuItem("Flat pace from power (FP2)", null, :fpep, {});
		menu.addItem(pace);
		menu.addItem(fpep);        
        WatchUi.pushView(menu, delegate, WatchUi.SLIDE_RIGHT);
	}

	class WorkoutAppMenuDelegate extends WatchUi.Menu2InputDelegate {

		function initialize() {
			Menu2InputDelegate.initialize();
		}

		function onSelect(item as WatchUi.MenuItem){
			switch(item.getId()){
				case :resume:
					TheSession.resume();
					WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					break;
				case :finish:
					TheSession.save();
					WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					//WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					setSubState(OFF_SHOW_QUITTING);
					break;
				case :discard:
					TheSession.discard();
					WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					yesOrNoMenu();
					break;
			}
		}
	}

	
	class YesOrNoMenuDelegate extends WatchUi.Menu2InputDelegate {

		function initialize() {
			Menu2InputDelegate.initialize();
		}

		function onSelect(item as WatchUi.MenuItem){
			switch(item.getId()){
				case :cancel:
					TheSession.resume();
					WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					break;
				case :discard:
					TheSession.discard();
					WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					setSubState(OFF_SHOW_QUITTING);
					//WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					break;
			
			}
		}

		function onBack(){
			TheSession.resume();
			WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
		}

	}
	
	class paceOrFpepMenuDelegate extends WatchUi.Menu2InputDelegate {

		function initialize() {
			Menu2InputDelegate.initialize();
		}

		function onSelect(item as WatchUi.MenuItem){
			switch(item.getId()){
				case :pace:
					WorkoutStep.stopUsingPower();
					WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
					setSubState(OFF_SHOW_GPS_STATUS);
					break;
				case :fpep:
					WorkoutStep.tryToUsePower();
					WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);					
					setSubState(OFF_SHOW_GPS_STATUS);
					break;			
			}
		}

		function onBack(){
			setSubState(OFF_SHOW_WORKOUT);
			WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);		
		}


	}

}