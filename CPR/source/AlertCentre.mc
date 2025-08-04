using Toybox.Time;
using Toybox.Timer;
using Toybox.System;
using Toybox.Attention;
using Toybox.Graphics;
using Toybox.WatchUi;

 
 
module AlertCentre{

	const ALERT_IDS = { :metronome => "metronome", :eventMessage => "eventMessage", :tonicMessage => "tonicMessage", :tooHigh => "tooHigh", :tooLow => "tooLow"};

	// module level stuff

	// instance of class Alerts
	//var mmMessage;
	var mmAlerts = new Alerts();
	var mmMetronome = new Metronome();
	
	
	
	function eventMessage(duration, attributes){
		mmAlerts.addFirst(new Alert(:eventMessage, 1, duration, duration, :none, attributes));
	}
 	
	function tonicMessage(duration, attributes){  // add a visible only message with no shadow
		// check existence to prevent overwriting
		if (!mmAlerts.exists(:tonicMessage)){		
			mmAlerts.addFirst(new Alert(:tonicMessage, 1, duration, duration, :none, attributes));
		}
	}
	 
	 
	/*
	function cadenceTooHigh(){
	
		// check existence to avoid overwriting
		if (!mmAlerts.exists(:tooHigh)){
			mmAlerts.remove(:tooLow);
			var attributes = {
				:shadowType => :duty,
				:tone => 4,
				:vibrationStrength => 100,
				:message => "SLOWER",
				:font => Graphics.FONT_LARGE,
				:foreCol => Graphics.COLOR_RED,
				:backCol => Graphics.COLOR_WHITE
			};
			mmAlerts.addFirst(new Alert(:tooHigh, null, 40 * CLOCK_PERIOD, 8 * CLOCK_PERIOD, :duty, attributes));
		}
	}
	
	function cadenceJustRight(){
		mmAlerts.remove(:tooLow);
		mmAlerts.remove(:tooHigh);
	}
	
	function cadenceTooLow(){
	
		if (!mmAlerts.exists(:tooLow)){
			mmAlerts.remove(:tooHigh);
			var attributes = {
				:shadowType => :duty,
				:tone => 5,
				:vibrationStrength => 100,
				:message => "FASTER",
				:font => Graphics.FONT_LARGE,
				:foreCol => Graphics.COLOR_BLUE,
				:backCol => Graphics.COLOR_WHITE
			};
			mmAlerts.addFirst(new Alert(:tooLow, null, 40 * CLOCK_PERIOD, 8 * CLOCK_PERIOD, :duty, attributes));
		}
	}
	*/
	
	
	function startMetronome(){
		mmMetronome.start();
	}
		
	
	function stopMetronome(){
		mmMetronome.stop();
	}

	function tick(){
		mmAlerts.tick();
	}
	
	
	
	
	//
	
	class Metronome{
	
		private var mMetronomeTimer;
		
		function initialize(){
			mMetronomeTimer = new Timer.Timer();
			//startMetronome();
		}
	
		// some separate stuff for the metronome which really has to hang exclusively on its own timer at exactly the right CPR interval
		// otherwise we get aliasing and the timing varies
		
		function start(){
			//mMetronomeTimer.stop();
			mMetronomeTimer.start(method(:tick), CPR_PERIOD, true);
			System.println("metronome started.");
		}
		
		function tick(){
			if (Attention has :playTone && !mmAlerts.castingShadow()){
				Attention.playTone(Attention.TONE_LOUD_BEEP);
			}
			
			if (Attention has :vibrate){
				Attention.vibrate([new Attention.VibeProfile(100, 5)]); 
			}
			
			if (Attention has :backlight && !System.getDeviceSettings().requiresBurnInProtection){
				Attention.backlight(true);
			}
			
			mmAlerts.startTime();
		}
		
		
		function stop(){
			mMetronomeTimer.stop();
			System.println("metronome stopped");
		}
	
	}
	
	
	

	// class definitions within module


	class Alerts{
		var mCurrentAlert;
		var mStartOfAlertsTime;
		
		private var mAlerts;
		private var mInShadow;
		
		function initialize(){
			mAlerts = [];
			startTime();
		}
		
		function startTime(){
			mStartOfAlertsTime = System.getTimer();
		}
		
		function add(alert){ // remember that the first to be added will be the highest priority
			alert.mParent = self.weak();
			mAlerts.add(alert);
		}
		
		function addFirst(alert){
			alert.mParent = self.weak();
			mAlerts = [alert].addAll(mAlerts);
		}
	
		function exists(id){
			for (var i = 0 ; i < mAlerts.size(); i++){
				var alert = mAlerts[i];
				if (alert.mID == id){
					return true;
				}
			}
			return false;
		}
		
		function remove(id){
			for (var i = 0 ; i < mAlerts.size(); i++){
				var alert = mAlerts[i];
				if (alert.mID == id){
					mAlerts.remove(alert);
					return;
				}
			}
		}
		
	
		function tick(){
			mInShadow = false;
			for (var i = 0 ; i < mAlerts.size() ; i++){
				var alert = mAlerts[i];
				if (alert.finished()){
					mAlerts.remove(alert);
				} else {
					mInShadow = alert.tick(mInShadow);
					//System.println(mInShadow);
				}
			}
			//System.println(toString());
		}
		
		function castingShadow(){
			return mInShadow;
		}
		
		function toString(){
			var result = "";
			for (var i = 0 ; i < mAlerts.size() ; i++){
				var alert = mAlerts[i];
				result += ALERT_IDS[alert.mID] + " ";
			}	
			return result;		
		}
		

		
	}
	
	
	
	// Simple Alert Classes
	///////////////////////
	
	// there is the idea of a hierachy of alerts, the highest priority cast a shadow, either of the duty cycle or the whole period
	// depending on the ShadowType
	
	class Alert{
		var mID; 	
		var mParent;	
		
		// internal
		private var mInShadow = false;
		private var mStartTime = 0;
		
		//
		private var mCount = 0;
		private var mPeriod = 0;
		private var mDuty = 0;
		private var mShadowType = :none;  // no shadow cast as default, set to either during duty cycle or the whole period of the alert	
		
		private var mBacklight = null;
		private var mTone = null;	   // for tone alert
		private var mVibrationStrength = null; // for vibration alert
		
		private var mImageHandle = null;
		
		private var mMessage = null;  // for message alert
		private var mFont = Graphics.FONT_LARGE;
		private var mPadding = 0;
		private var mForeCol = Graphics.COLOR_BLACK;
		private var mBackCol = Graphics.COLOR_WHITE;
		private var mPulsePeriod = 10e10;
		private var mPulseAmplitude = 0;
		private var mPulsePhase;



		function initialize(id, count, period, duty, shadowType, attributes){
		
			// init from parameters
			mID = id;
			mCount = count;
			mPeriod = period;
			mDuty = duty;
			mShadowType = shadowType;
			
			// init from attributes
			if (attributes[:backlight] != null){ mBacklight = attributes[:backlight]; }
			if (attributes[:tone] != null){ mTone = attributes[:tone]; }
			if (attributes[:vibrationStrength]){ mVibrationStrength = attributes[:vibrationStrength]; }
			if (attributes[:message]){ mMessage = attributes[:message]; }
			if (attributes[:font]){ mFont = attributes[:font]; }
			if (attributes[:foreCol] != 0){ mForeCol = attributes[:foreCol]; }
			if (attributes[:backCol] != 0){ mBackCol = attributes[:backCol]; }
			if (attributes[:padding]){ mPadding = attributes[:padding]; }
			if (attributes[:pulsePeriod]){ mPulsePeriod = attributes[:pulsePeriod]; }
			if (attributes[:pulseAmplitude]){ mPulseAmplitude = attributes[:pulseAmplitude]; }
			if (attributes[:pulsePhase]){ mPulsePhase = attributes[:pulsePhase]; }
			if (attributes[:image]){ mImageHandle = attributes[:image]; }
			
		}
		
		
		// other interface methods
		
		function start(inShadow){
			mStartTime = System.getTimer();
			
			if (inShadow){
				// do nothing as is in shadow
			} else {
			
				if (mBacklight){ //backlight is not null and is true
					if (Attention has :backlight){
						Attention.backlight(mBacklight);
					}
				}
			
				// start a tone if present
				if (mTone != null){
					if (Attention has :playTone){
						Attention.playTone(mTone);
					}
				}
				
				// start a vibration if present
				if (mVibrationStrength){ //vibration strength is not null and not zero
					if (Attention has :vibrate){
						Attention.vibrate([new Attention.VibeProfile(mVibrationStrength, mDuty)]); 
						//System.println("should be vibrating...");
					}
				}
				
				// if the attributes contain a message to display then the attribute dict is assigned to mmMessage - a module level variable for CPRview to pick up on updating
				if (mMessage){
					//System.println("pulsePeriod of the message " + mAttributes[:pulsePeriod]);
					//mmMessage = self;
					
				}
			}
			
		}
	
		
		function tick(inShadow){
			
			if (inPeriod()){
				if (onDuty()){
					if (!inShadow){
						if (mMessage){
							mParent.get().mCurrentAlert = self;  // splash out the message to the module
						}
					}
				}
			} else {
				if (mCount != null){
					if (mCount > 0){
						mCount--;
						start(inShadow);
					}
				} else {
					start(inShadow); // restarts itself - never stops if mCount is null
				}
			}
			
			var shadowType = mShadowType;
			
			// casts a shadow if already in shadow or this alert is casting a shadow from its duty cycle or its period
			return inShadow || (shadowType == :period && inPeriod()) || (shadowType == :duty && onDuty());
		}
				
		
		function onDuty(){
			return System.getTimer() - mStartTime <= mDuty;
		}	
		
		function inPeriod(){
			return System.getTimer() - mStartTime <= mPeriod;
		}
		
		function finished(){
			if (mCount == null){
				return false;
			} else if (mCount == 0){
				if (onDuty()){
					return false;
				} else {
					//mmMessage = null;
					return true;
				}
			} else {
				return false;
			}
			
		}
		

				
		// private methods
		
		function pulsate(){
			var elapsed = 0, phase = 0, theta = 0;
			
			if (mPulseAmplitude){
				if (mPulsePeriod){
					if (mPulsePhase == null){
						elapsed = System.getTimer() - mParent.get().mStartOfAlertsTime;
						phase = Math.PI;
						//System.println("pulsing from start of time...");
					} else {
						elapsed = System.getTimer() - mStartTime;
						phase = mPulsePhase;
						//System.println("pulsing from start of alert...");
					}
					theta = phase + 2 * Math.PI * elapsed / mPulsePeriod;
					return 1 + mPulseAmplitude * 0.5 * (1 + Math.cos(theta));
				} else {
					return 1f;
				}
			} else {
				return 1f;
			}
		}
		
		
		
		function show(dc){
			
			var c = [0.5 * dc.getWidth(), 0.5 * dc.getHeight()];
			
			var dims = dc.getTextDimensions(mMessage, mFont);
			var radius = 0.5 * Math.sqrt( dims[0] * dims[0] + dims[1] * dims[1] ) + mPadding;
			
			radius *= pulsate();
				
			dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
			dc.fillCircle(c[0], c[1], radius + 6);
			
			dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
			dc.fillCircle(c[0], c[1], radius + 3);
			
			dc.setColor(mBackCol, Graphics.COLOR_TRANSPARENT);
			dc.fillCircle(c[0], c[1], radius);
			
			dc.setColor(mForeCol, Graphics.COLOR_TRANSPARENT);
			dc.drawText(c[0], c[1], mFont, mMessage, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);		
			
			if (mImageHandle){
				System.println("image");
				var bitmap = WatchUi.loadResource(mImageHandle);
				dc.drawBitmap(0.5 * (dc.getWidth() - bitmap.getWidth()), dc.getHeight() - bitmap.getHeight(), bitmap);
			}
		
		}
		
	}

}