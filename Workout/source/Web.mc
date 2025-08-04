
import Toybox.Lang;
import Toybox.Communications;
import Toybox.System;
import Toybox.Communications;
import Toybox.Application;

class Web {

    const READY = 0;
    const WAITING = 1;
    const DONE = 2;

    private var fStatus as Number = READY;
    private var fData as Null or Dictionary = null;
	private var fFailedRequestCount as Number = 0;
	private var fEmail as String = "";
	private var fPassword as String = "";

    // set up the response callback function
    function onReceive(responseCode as Number, data as Dictionary?) as Void {
        if (responseCode == 200) {
            //System.println("Request Successful");  // print success

			if (data){
            	fData = data;
				fData["status"] = "current";
				fFailedRequestCount = 0;
			} else {
				fData = {"date" => "email?", "type"=>"password?", "status"=>"go to settings"};
			}
			
			fStatus = DONE;

        } else {
            //System.println("Response: " + responseCode);  // print response code
			if (fFailedRequestCount > 2){
				loadData();
				fData["status"] = "old";
				fFailedRequestCount = 0;
				fStatus = DONE;
			} else {
				fFailedRequestCount++;	
            	fStatus = READY;
			}
        }
    }


	function getBonaFides() as Void{
		fEmail = Properties.getValue("email");
		fPassword = Properties.getValue("password");
	}

    function makeRequest() as Void {

		getBonaFides();

		if (fStatus == READY){

			fStatus = WAITING;

			var url =
				"https://run.drewshardlow.com/RunningSite/JSON/MarathonPlanServer.php";  // set the url

			var params = {"email" => fEmail, "password" => fPassword};

			var options = {                                             // set the options
				:method => Communications.HTTP_REQUEST_METHOD_POST,
						:responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON,
						:headers => {
							"Content-Type" => Communications.REQUEST_CONTENT_TYPE_URL_ENCODED
						}
			};

			// var responseCallback = method(:onReceive);                  // set
			// responseCallback to
			// onReceive() method
			// Make the Communications.makeWebRequest() call
			Communications.makeWebRequest(url, params, options, method( : onReceive));
		}
    }

	function saveData(){
		if (fData){
			Application.Storage.setValue("workout", fData);
		}
	}

	function loadData(){
		fData = Application.Storage.getValue("workout");
	}

    function getData() as Dictionary or Null { 
        makeRequest();
		saveData();
        return fData;
    }
}