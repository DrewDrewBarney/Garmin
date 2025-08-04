using Toybox.System;
using Toybox.WatchUi;



class QuickMenu{
	private var mMenu;
	private var mDel;
	
	
	function initialize(title, callback){
		mMenu = new WatchUi.Menu();
		mMenu.setTitle(title);
		mDel = new QuickMenuDelegate(callback);
	}
	
	function add(label, value){
		mMenu.addItem(label, value);
	}

	function show(){
        WatchUi.pushView(mMenu, mDel, WatchUi.SLIDE_IMMEDIATE);
	}
	
}	


class QuickMenuDelegate extends WatchUi.MenuInputDelegate {
	private var mCallback;

    function initialize(callback){
        MenuInputDelegate.initialize();
        mCallback = callback;
    }
    
    function onMenuItem(item){
    	mCallback.invoke(item);
    }
}




