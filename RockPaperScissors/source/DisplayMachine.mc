
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Attention;

module DisplayMachine{

	const STATE_START = 0;
	const STATE_USER_MOVE = 10;
	const STATE_MACHINE_MOVE = 20;
	const STATE_WIN = 30;
	const STATE_LOSE = 40;
	const STATE_DRAW = 50;
	const STATE_SCORE = 60;
	const STATE_SHOW_ROUND = 70;
	
	var fState as Number = STATE_START;
	var fNextDelay as Number = 0;
	var fMaxAnimationCounter as Number = 0;
	var fAnimationCounter as Number = 0;
	var fTone as Attention.Tone or Array or Null = null;
	var fStateStack as Array = [];

	function initialize(){
	}

	function animating(max as Number) as Boolean{
		fMaxAnimationCounter = max;
		if (fAnimationCounter >= max){
			fAnimationCounter = 0;
			return false;
		} else {
			fAnimationCounter++;
			return true;
		}
	}

	function animationProgress() as Float{
		return fMaxAnimationCounter > 0 ? fAnimationCounter.toFloat() / fMaxAnimationCounter : 0.0;
	}


	
	function changeState(newState as Number) as Void{
		fState = newState;
	}

	/*
	function pushState(state as Number) as Void{
		fStateStack.add(newState);
	}

	function popState() as Number{
		fStateStack = fStateStack.slice(null, fStateStack.size() - 1);
	}

	function emptyStack(){
		return fStateStack.size() == 0;
	}
	*/

	function startNewMoveSequence(){
		changeState(STATE_USER_MOVE);
	}

	function startRoundFinishedSequence(){
		changeState(STATE_SHOW_ROUND);
	}

	function onUpdate(dc as Dc) as Void{
		//System.println("tick");
		
		switch(fState){
			case STATE_START:
				showStartScreen(dc);
				break;
			case STATE_USER_MOVE:
				if (animating(5)){
					showUserMove(dc);
				} else {
					changeState(STATE_MACHINE_MOVE);
				}
				break;
			case STATE_MACHINE_MOVE:
				if (animating(5)){
					showMachineMove(dc);
				} else {
					switch(Game.getOutcome()){
						case Game.RPS_WIN:
							changeState(STATE_WIN);
							break;
						case Game.RPS_LOSE:
							changeState(STATE_LOSE);
							break;
						case Game.RPS_DRAW:
							changeState(STATE_DRAW);
							break;
					}
				}
				break;
			case STATE_WIN:
				if (animating(10)){
					showWin(dc);
				} else {
					changeState(STATE_SCORE);
				}
				break;
			case STATE_LOSE:
				if (animating(10)){
					showLose(dc);
				} else {
					changeState(STATE_SCORE);
				}
				break;
			case STATE_DRAW:
				if (animating(10)){
					showDraw(dc);
				} else {
					changeState(STATE_SCORE);
				}
				break;

			case STATE_SCORE:
				if (animating(50)){
					showScore(dc);
				} else {
					changeState(STATE_SHOW_ROUND);
				}
				break;

			case STATE_SHOW_ROUND:
				if (Game.roundFinished()){
					if (animating(100)){
						showRoundScore(dc);
					} else {
						Game.initializeRound();
						changeState(STATE_START);
					}
				} else {
					changeState(STATE_START);
				}
				
			 	break;
			default:
				changeState(STATE_START);
				break;
		}
	}


	function showRoundScore(dc){
		var text = "";
		dc.setColor(Style.Regular.backgroundColor, Style.Regular.backgroundColor);
		dc.clear();
		dc.setColor(Graphics.COLOR_PINK, Graphics.COLOR_TRANSPARENT);
		if (Game.getUserScore() > Game.getMachineScore()){
			text = "You win!\nScore " + Game.getUserScore() + " to " + Game.getMachineScore();
		} else if (Game.getUserScore() == Game.getMachineScore()){
			text = "It was a draw.";
		} else {
			text = "You lost\nScore " + Game.getUserScore() + " to " +Game.getMachineScore();
		}
		dc.drawText(Gr.x12, Gr.y12, Graphics.FONT_LARGE, text, Gr.CC);

	}

	function showScore(dc){
		dc.setColor(Style.Regular.backgroundColor, Style.Regular.backgroundColor);
		dc.clear();

		var p0 = [0,0.2];
		dc.setColor(Graphics.COLOR_GREEN, Style.Regular.backgroundColor);
		for (var i = 0 ; i < Game.getMovesLeft() ; i++){
			var rot = i.toFloat() / Game.MOVES_MAX;
			var p = Gr.pointToDial(p0, rot);
			dc.fillCircle(p[0],p[1],15);
		}


		var color = Graphics.COLOR_BLUE;
		dc.setColor(color, Style.Regular.backgroundColor);

		for (var i = 0 ; i < Game.getUserScore(); i++){
			var rot = (i+1.5).toFloat() / 20;
			var p = Gr.pointToDial([0,0.75],rot);
			dc.fillCircle(p[0], p[1], 15);
		}

		color = Graphics.COLOR_RED;
		dc.setColor(color, Style.Regular.backgroundColor);

		for (var i = 0 ; i < Game.getMachineScore(); i++){
			var rot = (i+1.5).toFloat() / 20;
			var p = Gr.pointToDial([0,0.75],-rot);
			dc.fillCircle(p[0], p[1], 15);
		}


	}

	function showStartScreen(dc as Dc){
		dc.setColor(Style.Regular.backgroundColor, Style.Regular.backgroundColor);
		dc.clear();
		var rock =  Game.getMoveImage(Game.RPS_ROCK);
		var paper = Game.getMoveImage(Game.RPS_PAPER);
		var scissors = Game.getMoveImage(Game.RPS_SCISSORS);
		
		dc.drawBitmap(0, Gr.cy - rock.getHeight()*0.5 , rock);
		dc.setColor(Style.Regular.color, Style.noColor);	
		
		dc.drawBitmap(0, Gr.y23 - paper.getHeight()*0.5 , paper);
		dc.setColor(Style.Regular.color, Style.noColor);	
		
		dc.drawBitmap(dc.getWidth() - scissors.getWidth(), Gr.y13 - scissors.getHeight()*0.5 , scissors);
		dc.setColor(Style.Regular.color, Style.noColor);
		
		
		dc.drawText(Gr.cx, Gr.cy, Style.Regular.font, "ROCK\nPAPER\nSCISSORS", Gr.CC);
	}

	function playTone(){
		if (fTone != null){
			if (Attention has :ToneProfile){
				Attention.playTone({:toneProfile => fTone});
			} else if (Attention has :playTone){
				Attention.playTone(fTone);
			}
			fTone = null;
		}
	}

	function prepareTone(tone as Attention.Tone or Attention.ToneProfile){
		fTone = fTone == null ? tone : fTone;
	}

	function showUserMove(dc as Dc){
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
		dc.clear();
		var userMoveBitmap = Game.getMoveImage(Game.getUserMove());
		dc.drawBitmap(Gr.cx - userMoveBitmap.getWidth()*0.5, Gr.y13 - userMoveBitmap.getHeight()*0.5, userMoveBitmap);
	}

	function showMachineMove(dc as Dc){
		showUserMove(dc);
		var machineMoveBitmap = Game.getMoveImage(Game.getMachineCounterMove());
		dc.drawBitmap(Gr.cx - machineMoveBitmap.getWidth()*0.5, Gr.y23 - machineMoveBitmap.getHeight()*0.5, machineMoveBitmap);
	}
	
	function showWin(dc as Dc){
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
		dc.clear();
		var yDelta = animationProgress() * (Gr.y23 - Gr.y13);
		var machineMoveBitmap = Game.getMoveImage(Game.getMachineCounterMove());
		dc.drawBitmap(Gr.cx - machineMoveBitmap.getWidth()*0.5, Gr.y23 - machineMoveBitmap.getHeight()*0.5, machineMoveBitmap);
		var userMoveBitmap = Game.getMoveImage(Game.getUserMove());
		dc.drawBitmap(Gr.cx - userMoveBitmap.getWidth()*0.5, Gr.y13 - userMoveBitmap.getHeight()*0.5 + yDelta, userMoveBitmap);
		if (animationProgress() > 0.5){
			playTone();
			dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
			dc.drawText(Gr.cx, Gr.y23, Graphics.FONT_LARGE, "WIN", Gr.CC);
		} else {
			prepareTone(Game.getOutcomeTune());
		}
	}
	
	function showLose(dc as Dc){
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
		dc.clear();
		var yDelta = animationProgress() * (Gr.y23 - Gr.y13);
		var userMoveBitmap = Game.getMoveImage(Game.getUserMove());
		dc.drawBitmap(Gr.cx - userMoveBitmap.getWidth()*0.5, Gr.y13 - userMoveBitmap.getHeight()*0.5, userMoveBitmap);
		var machineMoveBitmap = Game.getMoveImage(Game.getMachineCounterMove());
		dc.drawBitmap(Gr.cx - machineMoveBitmap.getWidth()*0.5, Gr.y23 - machineMoveBitmap.getHeight()*0.5 - yDelta, machineMoveBitmap);
		if (animationProgress() > 0.5){
			playTone();
			dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
			dc.drawText(Gr.cx, Gr.y13, Graphics.FONT_LARGE, "LOSE", Gr.CC);
		} else {
			prepareTone(Game.getOutcomeTune());
		}
	}
	
	function showDraw(dc as Dc){
		dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
		dc.clear();
		var yDelta = animationProgress() * 0.5 * (Gr.y23 - Gr.y13);
		var userMoveBitmap = Game.getMoveImage(Game.getUserMove());
		dc.drawBitmap(Gr.cx - userMoveBitmap.getWidth()*0.5, Gr.y13 - userMoveBitmap.getHeight()*0.5 + yDelta, userMoveBitmap);
		var machineMoveBitmap = Game.getMoveImage(Game.getMachineCounterMove());
		dc.drawBitmap(Gr.cx - machineMoveBitmap.getWidth()*0.5, Gr.y23 - machineMoveBitmap.getHeight()*0.5 - yDelta, machineMoveBitmap);
		if (animationProgress() > 0.5){
			playTone();
			dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
			dc.drawText(Gr.cx, Gr.cy, Graphics.FONT_LARGE, "DRAW", Gr.CC);
		} else {
			prepareTone(Game.getOutcomeTune());
		}	
	}
		


}