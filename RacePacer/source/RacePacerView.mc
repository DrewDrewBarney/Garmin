import Toybox.Activity;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;
import Toybox.Graphics;

class RacePacerView extends WatchUi.DataField {

    private var fAhead as Number = 0;

    // Set the label of the data field here.
    function initialize() {
        DataField.initialize();

        fAhead = 0;
    }


    function compute(info as Activity.Info) as Numeric or Duration or String or Null {
        // See Activity.Info in the documentation for available information.

        // the real data
        
        var distance = 0;
        var time = 0;

        if (info has :elapsedDistance){ // in meters
            distance = info.elapsedDistance != null ? info.elapsedDistance : 0;
        }

        if (info has :elapsedTime){ //in msecs
            time = info.elapsedTime != null ? info.elapsedTime : 0;
        }

        // the model
        var targetPace = 5; // minutes per km
        var targetSpeed = (1000 * 1).toFloat() /(targetPace * 60000);
        var targetDistance = targetSpeed * time;

        // the error
        var error = distance - targetDistance;

        fAhead = error.toNumber();
    
        return error;
    }


    
    function onUpdate(dc as Graphics.Dc) as Void{
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        var justification = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        var font = Graphics.FONT_NUMBER_THAI_HOT;
        var x = 0.5 * dc.getWidth();
        var y = 0.5 * dc.getHeight();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, fAhead.format("%d"), justification);
    }
    

}