using Toybox.Math;
using Toybox.Graphics;

const CC = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

const CPR_RATE = 110; // per minute
const CPR_PERIOD = 60.0 * 1000.0 / CPR_RATE; // rate of 110 per minute (between 100 to 120)

const RESP_RATE = 24;
const RESP_PERIOD = 60.0 * 1000.0 / RESP_RATE;

const CLOCK_PERIOD = CPR_PERIOD / 4;

const SOAK_PERIOD = 18 * 4 * CLOCK_PERIOD;



// message dictionary of attributes
///////////////////////////////////

const awaitingSessionRecordingAttributes = {
	:shadow => :period,
	:message => "STARTING",
	:font => Graphics.FONT_LARGE,
	:foreCol => Graphics.COLOR_BLACK,
	:backCol => Graphics.COLOR_BLUE,
	:pulsePeriod => CPR_PERIOD,
};	

const compressAttributes = {
	:shadow => :none,
	:message => "START\nCHEST\nCOMPRESSIONS",
	:font => Graphics.FONT_SMALL,
	:foreCol => Graphics.COLOR_BLACK,
	:backCol => Graphics.COLOR_WHITE,
	:pulsePeriod => CPR_PERIOD,
	:pulseAmplitude => 0.2,
	//:pulsePhase => 0
};	
					
const breathAttributes = {
	:message => "GIVE TWO\nBREATHS",
	:tone => 7,
	:vibrationStrength => 100,
	:font => Graphics.FONT_LARGE,
	:foreCol => Graphics.COLOR_BLACK,
	:backCol => Graphics.COLOR_BLUE,
	:pulsePeriod => RESP_PERIOD,
	:pulseAmplitude => 0.55,
	:pulsePhase => Math.PI
};		



// this is for the tonic display of cadence NOT the cadence high alert
var cadenceHighAttributes = {
	:message => "SLOW\nDOWN",
	:font => Graphics.FONT_LARGE,
	:foreCol => Graphics.COLOR_WHITE,
	:backCol => Graphics.COLOR_RED,
	:pulsePeriod => CPR_PERIOD,
	:pulseAmplitude => 0.2,
};	


var cadenceLowAttributes = {
	:message => "SPEED\nUP",
	:font => Graphics.FONT_LARGE,
	:foreCol => Graphics.COLOR_BLACK,
	:backCol => Graphics.COLOR_BLUE,
	:pulsePeriod => CPR_PERIOD,
	:pulseAmplitude => 0.2
};
	
var cadenceRightAttributes = {
	:message => "GOOD\nJOB",
	:image => Rez.Drawables.Tick,
	:font => Graphics.FONT_LARGE,
	:foreCol => Graphics.COLOR_BLACK,
	:backCol => Graphics.COLOR_GREEN,
	:pulsePeriod => CPR_PERIOD,
	:pulseAmplitude => 0.2
};	



const readingCadenceAttributes = {
	:message => "READING\nCADENCE",
	:font => Graphics.FONT_LARGE,
	:foreCol => Graphics.COLOR_BLACK,
	:backCol => Graphics.COLOR_WHITE
};	
 
 