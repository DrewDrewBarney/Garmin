
import Toybox.Lang;
import Toybox.Communications;
import Toybox.System;
import Toybox.Communications;
import Toybox.Application;

module Web{
	
	// OUTCOMES
	const NOT_DONE_YET = 0;
	const DONE_NO_DATA = 1;
	const DONE_STORED_DATA = 2;
	const DONE_DOWNLOADED_DATA = 3;


	var fWeb as Web or Null;

	function initialize() as Void{ // on demand instantiation of class Web in module Web
		fWeb = fWeb == null ? new Web() : fWeb; // on demand instantiation of class Web for module
	}

	function getData() as Dictionary or Null{
		initialize(); 
		return fWeb.getData();
	}

	function getOutcome() as Number{
		initialize();
		return fWeb.getOutcome();
	}

	class Web {

		// STATUS
		const READY = 0;
		const WAITING = 1;
		const DONE = 2;


		private var fStatus as Number = READY;
		private var fOutcome as Number = NOT_DONE_YET;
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
					//System.println(fData);
					fOutcome = DONE_DOWNLOADED_DATA;
					fFailedRequestCount = 0;
				} else {
					fData = {"status"=>"no email or\npassword set"};
					fOutcome = DONE_NO_DATA;
				}
				
				fStatus = DONE;

			} else {
				//System.println("Response: " + responseCode);  // print response code
				if (fFailedRequestCount > 2){
					loadData();
					fFailedRequestCount = 0;
					fStatus = DONE;
					fOutcome = DONE_STORED_DATA;
				} else {
					fFailedRequestCount++;	
					fStatus = READY;
				}
			}
		}

		function getOutcome() as Number{
			return fOutcome;
		}


		function getBonaFides() as Void{
			fEmail = Properties.getValue("email");
			fPassword = Properties.getValue("password");
		}

		function makeRequest() as Void {

			getBonaFides();

			if (fStatus == READY){

				fStatus = WAITING;

				var url = "https://run.drewshardlow.com/RunningSite/JSON/MarathonPlanServer.php";  // set the url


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

}