import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.FitContributor;
import Toybox.System;


		
module TheSession{	

		
	///////////////////////////////////////////////////////////////////////////////////////////////////////
	//
	//
	// The Session
	//
	//
	///////////////////////////////////////////////////////////////////////////////////////////////////////
	
	//const ARGS = {:name=>"Running" , :sport=>Activity.SPORT_RUNNING , :subSport=>Activity.SUB_SPORT_GENERIC};
	const ARGS = {:name=>"running", :sport=>Activity.SPORT_RUNNING};

	var mFitFields = {};
	var mSession = null;
	
	//var mUsesStryd = usesStryd;
			
			
	function initialize() as Void {		
	 	if (Toybox has :ActivityRecording){
	 		// destroy the session if already running
	 		if (mSession){
	 			mSession.discard();
	 		}
			// create a session
			
			mSession = ActivityRecording.createSession(ARGS); 
		}
	}

		
	function start() as Void {	
		initialize();
		if (mSession){
			//mSession.discard();
			mSession.start();
		}
	}

	
	function lap() as Void{
		if (mSession){
			if (mSession.isRecording()){
				mSession.addLap();
				System.println("new lap");
			}
		}
	}
	
	function pause() as Void{
		if (mSession){
			if (mSession.isRecording()){
				mSession.stop();
			}
		}
	}
	
	function resume() as Void{
		if (mSession){
			if (!mSession.isRecording()){
				mSession.start();
			}
		}
	}
	
	function save() as Void{
		if (mSession){
			//mSession.stop();
			//while (mSession.isRecording()){}
			mSession.save();
			//mSession.stop();
			mSession = null;
		}
	}
	
	function discard() as Void{
		if (mSession){
			//mSession.stop();
			//while (mSession.isRecording()){}
			mSession.discard();
			//mSession.stop();
			mSession = null;
		}
	}



	
}
	
	
	/*
	
	function addStrydFitFields(){
	
		var field;
		
		// power
		////////
		field = mSession.createField(
			"Power", 0, FitContributor.DATA_TYPE_UINT16,
			{
				:units => "Watts",
				:nativeNum => 7
			}
		);
		mFitFields.put(:power, field);
		
		
		
		// Form Power
		/////////////
		
		field = mSession.createField(
			"Form Power", 8, FitContributor.DATA_TYPE_UINT16,
			{
				:units => "Watts"
			}
		);
		mFitFields.put(:form_power,  field);
		
		
		// Air Power
		/////////////
		
		field = mSession.createField(
			"Air Power", 11, FitContributor.DATA_TYPE_UINT16,
			{
				:units => "Watts"
				}
			);
			mFitFields.put(:air_power,  field);
			
	 		
			
			
			// cadence
		//////////
		
		field = mSession.createField(
			"Cadence", 2, FitContributor.DATA_TYPE_UINT8,
			{
				:units => "RPM",
				//:nativeNum => 4
			}
		);
		mFitFields.put(:cadence,  field);
		
		
		
		// Ground Time
		//////////////
		
		field = mSession.createField(
			"Ground Time", 3, FitContributor.DATA_TYPE_UINT16,
			{
				:units => "Milliseconds",
				//:nativeNum => 41
				}
			);
	   		mFitFields.put(:ground_contact_time,  field);
	
	
	
			// Vertical Oscillation
		///////////////////////
		
		field = mSession.createField(
			"Vertical Oscillation", 4, FitContributor.DATA_TYPE_FLOAT,
			{
				:units => "Centimeters",
				//:nativeNum => 39
			}
		);
		mFitFields.put(:vertical_oscillation,  field);
		
		
		
		
		// Leg Spring Stiffness
		///////////////////////
		
		field = mSession.createField(
			"Leg Spring Stiffness", 9, FitContributor.DATA_TYPE_FLOAT,
			{
				:units => "kN/m"
			}
		);
		mFitFields.put(:leg_spring_stiffness,  field);
		
		
		// elevation
		///////////////
		
		/* no longer supported on newer Stryd device so remove
		field = mSession.createField(
			"Elevation", 7, FitContributor.DATA_TYPE_UINT16,
			{
				:units => "Metres"
			}
		);
		mFitFields.put(:elevation,  field);
		*/

		/*
		
		
	}
	
	function clearStrydFitFields(){
		mFitFields = {};
	}
	
	 
	function writeToStrydFitFields(){
		//System.println("writing stryd fit fields");
		var keys = mFitFields.keys();
		//System.println(keys.size());
		for (var i = 0 ; i < keys.size(); i++){
			var key = keys[i];
			var field = mFitFields[key];
			var value = AggregateActivity.getMetric(key);
			field.setData(value);
		}
	}
	
	function tick(){
		writeToStrydFitFields();
		
		//debug
		//if (mSession){ System.println(mSession.poolLengths); }
	}
		
	
}	
	
	
*/