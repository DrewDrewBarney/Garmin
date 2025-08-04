using Toybox.Activity;
using Toybox.ActivityRecording;
using Toybox.Graphics;
using Toybox.Timer;





const DEBUG = false;





enum{
	CPR_STATE_IDLE,
	CPR_STATE_READY,
	CPR_STATE_COMPRESS,
	CPR_STATE_BREATH,
	CPR_STATE_DONE
}

// message attribute clusters for messages produced by the CPR state machine


 
class CPRstateMachine{

	private var mSession;
	private var mState = CPR_STATE_IDLE;
	private var mRequestNewState;
	private var mStateStartTime = 0;
	private var mCycleIndex = 0;
	private var mTickCount = 0;
	private var mDebugCounter = 0;
	
	function initialize(){
		var timer = new Timer.Timer();
    	timer.start(method(:tick), CLOCK_PERIOD.toNumber(), true); 
	}
	
	function cycle(){
		return 1 + mCycleIndex;
	}
	
	private function requestState(state){
		mRequestNewState = state;
	}
	
	private function startNewState(state){
		mState = state;
		mTickCount = 0;
		mStateStartTime = System.getTimer();
				
		switch(mState){
		
			
			case CPR_STATE_IDLE:
				// do nothing
			break;
			
		
			case CPR_STATE_READY:
				start();
			break;
		
			case CPR_STATE_COMPRESS:
				AlertCentre.eventMessage(4 * CPR_PERIOD, compressAttributes);				
				AlertCentre.startMetronome();
			break;
			
			case CPR_STATE_BREATH:
				AlertCentre.stopMetronome();
				AlertCentre.eventMessage(2 * RESP_PERIOD, breathAttributes);					
			break;
			
			case CPR_STATE_DONE:
				stopSession();
			break;
			
			default:
				System.println("unknown CPR_STATE_///");
			break;
		
		
		}
	}
	
	function tick() as Void{
	
	    AlertCentre.tick();
    	WatchUi.requestUpdate();	
	
		// deal with any state requests
		if (mRequestNewState){
			if (mRequestNewState != mState){
				startNewState(mRequestNewState);
				mRequestNewState = null;
				return;	
			}
		}
		
		var info = Activity.getActivityInfo();
		
		switch(mState){
			
			case CPR_STATE_IDLE:
				// do nothing
			break;
		
			/*
			case CPR_STATE_READY:
				requestState(CPR_STATE_COMPRESS);
				/*
				if (info has :currentCadence && info.currentCadence != null && info.currentCadence > 0){
					requestState(CPR_STATE_COMPRESS);
				} else {
					AlertCentre.tonicMessage(CPR_PERIOD, startCPRattributes);
				}
				
			break;
			*/
		
			case CPR_STATE_COMPRESS:
				// just check that time has not finished
				
				var cadence;
				
				if (info has :currentCadence && info.currentCadence != null){
					if (DEBUG == true){
						cadence = info.currentCadence;					
					} else {  // weird cadence issue and fix
						cadence = 2 * info.currentCadence;
					}
				} else {
					cadence = 0;
				}
				
				// debug 
				if (DEBUG == true){
					if (mDebugCounter < 100){
						cadence = 30;
					} else if (mDebugCounter < 200){
						cadence = 60;
					} else if (mDebugCounter < 300){
						cadence = 110;
					} else {
						cadence = 130;
					}
					mDebugCounter++;
				}
				//end debug
				
				//System.println(cadence.toString());
				
				if (cadence > 30){
				
					// cadence too high
					if (cadence > 120 && stateDuration()){
						/*
						if (stateDuration() > SOAK_PERIOD){
							AlertCentre.cadenceTooHigh();
						}
						*/
						AlertCentre.tonicMessage(CLOCK_PERIOD, cadenceHighAttributes);
					// cadence too low
					} else if (cadence < 100){
						/*
						if (stateDuration() > SOAK_PERIOD){
							AlertCentre.cadenceTooLow();
						}
						*/
						AlertCentre.tonicMessage(CLOCK_PERIOD, cadenceLowAttributes);	
					// cadence just right
					} else {
						var messageTicks = (6000 / CLOCK_PERIOD).toNumber();
						if ((mTickCount / messageTicks) % 2){
							cadenceRightAttributes.put(:message, "KEEP\nGOING");
						} else {
							cadenceRightAttributes.put(:message, "GOOD\nJOB");						
						}
						AlertCentre.tonicMessage(CLOCK_PERIOD, cadenceRightAttributes);	
					}
					
					
				} else {
					//AlertCentre.cadenceJustRight();  // clears any high or low alerts
					AlertCentre.tonicMessage(CLOCK_PERIOD, compressAttributes);
				}
				
				if (stateDuration() > 30 * CPR_PERIOD){ // 30 compressions or thereabouts
					mSession.addLap();
					//AlertCentre.cadenceJustRight();
					requestState(CPR_STATE_BREATH);
				}
								
				
			break;
			
			case CPR_STATE_BREATH:
				//System.println("Breath...");
				if (stateDuration() > 2 * RESP_PERIOD){
					mSession.addLap();
					mCycleIndex++;
					requestState(CPR_STATE_COMPRESS);
				}
			break;
			
			case CPR_STATE_DONE:
				System.println("Done...");
			break;
			
			default:
				System.println("unknown CPR_STATE_///");
			break;		
			
		}
		mTickCount++;
	}
	

	
	private function stateDuration(){
		return System.getTimer() - mStateStartTime;
	}
	
	
	function start(){
		startSession();
		requestState(CPR_STATE_COMPRESS);
	}

	
	private function startSession() {
		if (Toybox has :ActivityRecording) {                          
	   		if (mSession == null || mSession.isRecording() == false) {
				mSession = ActivityRecording.createSession(
		           {          // set up recording session
		                 :name=>"C_P_R",        // set session name
		                 :sport=>ActivityRecording.SPORT_GENERIC,        // set sport type
		                 :subSport=>ActivityRecording.SUB_SPORT_GENERIC  // set sub sport type
		           }
	           );
	           mSession.start();                                     // call start session
	       }
		}
	}
	       
	private function stopSession(){
		if ((mSession != null) && mSession.isRecording()) {
			mSession.stop();                                      // stop the session
			mSession.save();                                      // save the session
			mSession = null;                                      // set session control variable to null
		}
	}
}
	
	
	