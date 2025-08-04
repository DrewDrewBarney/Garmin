
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;
import Toybox.Graphics;
import Toybox.Attention;

module Game{


	const RPS_ROCK = 0;
	const RPS_PAPER = 1;
	const RPS_SCISSORS = 2;
	
	const RPS_WIN = 10;
	const RPS_LOSE = 11;
	const RPS_DRAW = 12;

	const MOVE_STRINGS = {RPS_ROCK => "ROCK", RPS_PAPER => "PAPER", RPS_SCISSORS => "SCISSORS"};
	const OUTCOME_STRINGS = {RPS_WIN => "WIN", RPS_LOSE => "LOSE", RPS_DRAW => "DRAW"};
	const COUNTER_MOVE = {RPS_ROCK => RPS_PAPER, RPS_PAPER => RPS_SCISSORS, RPS_SCISSORS => RPS_ROCK};
	
	// WIN LOSE DRAW MATRIX
	const ROCK = {RPS_ROCK => RPS_DRAW, RPS_PAPER => RPS_WIN, RPS_SCISSORS=>RPS_LOSE};
	const PAPER = {RPS_ROCK => RPS_LOSE, RPS_PAPER => RPS_DRAW, RPS_SCISSORS=>RPS_WIN};
	const SCISSORS = {RPS_ROCK => RPS_WIN, RPS_PAPER => RPS_LOSE, RPS_SCISSORS=>RPS_DRAW};
	const WIN_LOSE_MATRIX = {
		RPS_ROCK => ROCK,
		RPS_PAPER => PAPER,
		RPS_SCISSORS => SCISSORS
	};

	const MOVE_IMAGES = {
		RPS_ROCK =>  WatchUi.loadResource(Rez.Drawables.Rock), 
		RPS_PAPER =>  WatchUi.loadResource(Rez.Drawables.Paper), 
		RPS_SCISSORS =>  WatchUi.loadResource(Rez.Drawables.Scissors)};
	const MOVES_MAX = 15;
	
	var fRing = new Ring(8); // the ring buffer to store the last n user moves
	var fSeq = new Sequences();

	var fUserMove as Number = RPS_ROCK;
	var fPredictedUserMove as Number = RPS_ROCK;
	var fMachineCounterMove as Number = RPS_ROCK;

	var fMovesLeft = MOVES_MAX;
	var fUserScore = 0;
	var fMachineScore = 0;

	var fRoundsWon = 0;
	var fRoundsLost = 0;


	function initializeGame(){
		fRoundsWon = 0;
		fRoundsLost = 0;
	}

	function initializeRound(){
		fMovesLeft = MOVES_MAX;
		fUserScore = 0;
		fMachineScore = 0;
	}


	function addUserMove(move as Number){
		fUserMove = move;
		var lastFewUserMoves = fRing.getItems();
		fPredictedUserMove = fSeq.predict(lastFewUserMoves);
		fMachineCounterMove = COUNTER_MOVE[fPredictedUserMove];
	
		fSeq.add(fRing.getItems(), fUserMove);
		fRing.add(fUserMove);

		keepScore();
		sendRoundStartedMessage();

	/*
		if (roundFinished()){
			sendRoundFinishedMessage();
		} else {
			
		}
	*/

	}

	///////////////////////////////////
	// messaging to the DisplayMachine
	///////////////////////////////////

	function sendRoundStartedMessage(){
		DisplayMachine.startNewMoveSequence();
	}

	function sendRoundFinishedMessage(){
		DisplayMachine.startRoundFinishedSequence();
	}


	///////////////////////////////////
	// game methods
	///////////////////////////////////


	function getUserMove() as Number{
		return fUserMove;
	}


	function getMachineCounterMove() as Number{
		return fMachineCounterMove;
	}
	

	function getMoveString(move as Number) as String{
		return MOVE_STRINGS[move];
	}

	function getMoveImage(move as Number) as BitmapReference{
		return MOVE_IMAGES[move];
	}


	function getOutcomeTune() as Array or Attention.Tone{
		if (Attention has :ToneProfile){
			switch(getOutcome()){
				case RPS_WIN:
					return [
						
						new Attention.ToneProfile( 1000, 50), new Attention.ToneProfile( 1500, 50),
						
					];
					
				case RPS_LOSE:
					return [
						
						new Attention.ToneProfile( 500, 50),
					
					];
					
				case RPS_DRAW:
					return [
						
						new Attention.ToneProfile( 800, 50),
						
					];
					
				default:
					return Attention.TONE_KEY;
			}
		} else {
			return Attention.TONE_KEY;
		}
	}


	function getUserScore() as Number{
		return fUserScore;
	}

	function getMachineScore() as Number{
		return fMachineScore;
	}

	function getMovesLeft() as Number{
		return fMovesLeft;
	}

	function getOutcome() as String{
		return WIN_LOSE_MATRIX[fMachineCounterMove][fUserMove];
	}

	function getOutcomeString() as String{
		return OUTCOME_STRINGS[getOutcome()];
	}

	function keepScore(){
		var outcome = getOutcome();
		if (fMovesLeft > 0){
			switch(outcome){
				case RPS_WIN:
					fUserScore++;
					fMovesLeft--;
					break;
				case RPS_LOSE:
					fMachineScore++;
					fMovesLeft--;
					break;
				default:
					break;
			}
		}
	}

	

	function roundFinished() as Boolean{
		return fMovesLeft == 0;
	}


}