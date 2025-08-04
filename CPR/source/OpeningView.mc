using Toybox.WatchUi;
using Toybox.Graphics;

class OpeningView extends WatchUi.View {

	private var mPhone;
	

    function initialize() {
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc) {
        //setLayout(Rez.Layouts.MainLayout(dc));
        mPhone = WatchUi.loadResource( Rez.Drawables.Mobile );
    } 
 
    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() {

    }

    
    // Update the view
    function onUpdate(dc) {
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);
        
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        
        //dc.drawBitmap(0.5 * (dc.getWidth() - mPhone.getWidth()), dc.getHeight() - mPhone.getHeight(), mPhone);   
        dc.drawBitmap(0.5 * (dc.getWidth() - mPhone.getWidth()), 0.7 * (dc.getHeight() - mPhone.getHeight()), mPhone);

        var text = "ENSURE HELP\nIS ON THE WAY\nBEFORE STARTING\nCPR";
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0.5 * dc.getWidth() + 2, 0.666 * dc.getHeight() + 2, Graphics.FONT_TINY, text, CC); 
		dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0.5 * dc.getWidth(), 0.666 * dc.getHeight(), Graphics.FONT_TINY, text, CC);
                 
    }
 
    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() {
    }
    
}
 


class OpeningViewDelegate extends WatchUi.BehaviorDelegate{

	function initialize(){
		WatchUi.BehaviorDelegate.initialize();
	}
    
    function onBack(){
		return true;
    }
    
    function onSelect(){
    	var view = new CPRView();
    	var del = new CPRViewDelegate();
		WatchUi.switchToView(view, del, WatchUi.SLIDE_LEFT);
		return true;
    }
    
}

