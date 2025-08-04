using Toybox.WatchUi;
using Toybox.Graphics;

class CPRView extends WatchUi.View {

	

	private var mMachine;
	private var mAlternate = 0;
	private var mTick;
	private var mCross;
	
	

    function initialize() {
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc) {
        //setLayout(Rez.Layouts.MainLayout(dc));
        mTick = WatchUi.loadResource( Rez.Drawables.Tick );
        mCross = WatchUi.loadResource( Rez.Drawables.Cross );
    } 
 
    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() {
		if (mMachine == null){
    		mMachine = new CPRstateMachine();
    		mMachine.start();
    	}
    }

    
    // Update the view
    function onUpdate(dc) {
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);
        
        
        // draw the cycle progress around the bezel
                 
        var cycle = mMachine.cycle();
        
        for (var i = 0 ; i < cycle; i++){
          	var theta = 2 * Math.PI * i / 30;
      		var x = dc.getWidth() * 0.5 * (1 + 0.85 * Math.sin(theta));
        	var y = dc.getHeight() * 0.5 * (1 - 0.85 * Math.cos(theta));
        	var col;
        	
        	if (i < cycle - 2){
        		col = Graphics.COLOR_DK_GRAY;
	        	dc.setColor(col, Graphics.COLOR_TRANSPARENT);
	        	dc.fillCircle(x, y, 7);
	        	dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
	        	dc.fillCircle(x + 1, y - 2, 3);
	        } else if ( i < cycle - 1){
        		col = Graphics.COLOR_YELLOW;
	        	dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
	        	dc.fillCircle(x, y, 8);
	        	dc.setColor(col, Graphics.COLOR_TRANSPARENT);
	        	dc.drawText(x, y, Graphics.FONT_SMALL, (i+1).toString(), CC);
	        
        	} else {
	        	dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
	        	dc.fillCircle(x, y, 8);
	        	
        		if (mAlternate > 10){
        			mAlternate = -1;
        		} else {
        			mAlternate++;
        		}
        		if (mAlternate >= 0){
	        		col = Graphics.COLOR_BLUE;
		        	dc.setColor(col, Graphics.COLOR_TRANSPARENT);
		        	dc.drawText(x, y, Graphics.FONT_SMALL, (i+1).toString(), CC);
		        }
	        }
       	}
        	
      
    	// display any pop ups
    	////////////////////////////////////////////
    	var alert = AlertCentre.mmAlerts.mCurrentAlert;
    	if (alert){
    		alert.show(dc);
    	}
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() {
    }
 
}



class CPRViewDelegate extends WatchUi.BehaviorDelegate{

	function initialize(){
		WatchUi.BehaviorDelegate.initialize();
	}
	
	function onSelect(){
		showMenu();
		return true;
	}
    
    function onBack(){
		showMenu();
    	return true;
    }
    
    
    function showMenu(){
        var menu = new QuickMenu("What Next?", method(:select));
    	menu.add("Resume CPR",:resume);
    	menu.add("Abandon CPR",:abandon);
    	menu.show();
     	AlertCentre.stopMetronome();    
     }
    
    function select(option){
    	switch(option){
    		
    		case :resume:
    			System.println("default option - to resume CPR");
    			AlertCentre.startMetronome();
    			System.println("starting metronome after select option");
    		break;
    		
    		default:
    			WatchUi.popView(WatchUi.SLIDE_DOWN);
    		break;
    	}
    	return true;
    }
    
}

