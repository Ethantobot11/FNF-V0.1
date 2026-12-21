package;

import citro.CitroG;
import citro.backend.CitroTimer;
import citro.backend.CitroTween;


class GameOverSubstate extends MusicBeatSubstate {
	public static var instance:GameOverSubstate = null;

	public static var characterName:String = 'bf-dead';
	public static var deathSoundName:String = 'fnf_loss_sfx';
	public static var loopSoundName:String = 'gameOver';
	public static var endSoundName:String = 'gameOverEnd';

	public var boyfriend:Character;
	var isEnding:Bool = false;
	var endingDone:Bool = false;
	var deathLoopStarted:Bool = false;
	var deathSound:CitroSound = null;
	var ready:Bool = false;

	public static function resetVariables():Void {
		characterName = 'bf-dead';
		deathSoundName = 'fnf_loss_sfx';
		loopSoundName = 'gameOver';
		endSoundName = 'gameOverEnd';
	}

	public function new() {
		super(0xFF000000);
		instance = this;

		var ps = PlayState.instance;
		if (ps != null) {
			ps.isDead = true;
			ps.setOnLuas('inGameOver', true);
			ps.callOnLuas('onGameOverStart', []);
		}

		// Keep BF visible in the middle of the screen instead of using world
		// coordinates that may be off-screen once the camera moved.
		var bx:Float = CitroG.WIDTH / 2 - 75;
		var by:Float = 60;
		if (ps != null && ps.boyfriend != null) {
			var screenX:Float = ps.boyfriend.x - (ps.cam != null ? ps.cam.x : 0);
			if (screenX > -50 && screenX < CitroG.WIDTH) bx = screenX;
		}
		boyfriend = new Character(bx, by, characterName, true);
		if (boyfriend.atlasSprite == null) {
			trace('[GameOver] atlas failed for ' + characterName + ', retrying');
			boyfriend.reloadAtlas();
		}
		if (boyfriend.atlasSprite == null) {
			trace('[GameOver] still failed, using bf');
			boyfriend = new Character(bx, by, 'bf', true);
		}
		boyfriend.bottom = false;
		boyfriend.visible = true;
		add(boyfriend);
		boyfriend.playAnim('firstDeath', true);

		// Move the view onto the dead BF (the substate covers the game, so the
		// character itself is what moves to the center).
		var targetX:Float = CitroG.WIDTH / 2 - boyfriend.width * boyfriend.scale.x / 2;
		var targetY:Float = CitroG.HEIGHT / 2 - boyfriend.height * boyfriend.scale.y / 2 + 15;
		CitroTween.tweenObject(boyfriend, {x: targetX, y: targetY}, 0.6);

		deathSound = CitroG.sound.play(Paths.sound(deathSoundName));
	}

	override function update(delta:Int):Void {
		super.update(delta);
		var elapsed:Float = delta / 1000.0;
		var ps = PlayState.instance;
		if (ps != null) ps.callOnLuas('onUpdate', [elapsed]);

		if (ps != null && ps.pendingLuaAction != null) {
			var action:String = ps.pendingLuaAction;
			ps.pendingLuaAction = null;
			switch (action) {
				case 'restart':
					close();
					CitroG.switchState(new PlayState());
					return;
				case 'exit':
					exitToMenu();
					return;
				case 'loadsong':
					var songName:String = ps.pendingLuaSong;
					ps.pendingLuaSong = null;
					try {
						PlayState.SONG = Song.loadFromJson(songName, songName);
					} catch (e:Dynamic) {
						return;
					}
					close();
					CitroG.switchState(new PlayState());
					return;
			}
		}

		if (!ready) {
			ready = true;
		} else if (!isEnding) {
			if (controls.ACCEPT) {
				endBullshit();
			} else if (controls.BACK) {
				exitToMenu();
			}
		}

		if (!deathLoopStarted && boyfriend != null && boyfriend.finished
			&& (deathSound == null || !deathSound.isActuallyPlaying())) {
			deathLoopStarted = true;
			// Only start the loop once the one-shot death sound is over.
			if (Paths.exists('music/' + loopSoundName + '.cwav')) {
				CitroG.sound.playMusic(Paths.music(loopSoundName), 1, true);
			}
			if (boyfriend.animMap.exists('deathLoop')) boyfriend.playAnim('deathLoop', true);
		}

		if (ps != null) ps.callOnLuas('onUpdatePost', [elapsed]);
	}

	override function beatHit():Void {
		super.beatHit();
		if (PlayState.instance != null) PlayState.instance.callOnLuas('onBeatHit', []);
	}

	function exitToMenu():Void {
		if (isEnding) return;
		isEnding = true;
		if (PlayState.instance != null) PlayState.instance.callOnLuas('onGameOverConfirm', [false]);
		CitroG.sound.stopMusic();
		close();
		CitroG.switchState(new FreeplayState());
	}

	function endBullshit():Void {
		if (isEnding) return;
		isEnding = true;
		if (boyfriend != null && boyfriend.animMap.exists('deathConfirm')) boyfriend.playAnim('deathConfirm', true);
		CitroG.sound.stopMusic();
		CitroG.sound.play(Paths.music(endSoundName));
		if (PlayState.instance != null) PlayState.instance.callOnLuas('onGameOverConfirm', [true]);

		CitroTimer.start(0.7, function() {
			if (endingDone) return;
			endingDone = true;
			close();
			CitroG.switchState(new PlayState());
		}, 1);
	}
}
