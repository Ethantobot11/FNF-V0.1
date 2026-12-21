package states;

import citro.CitroG;
import citro.object.CitroAnimate;
import citro.object.CitroSprite;
import citro.backend.CitroTimer;
import haxe.Json;

typedef TitleData = {
	titlex:Float,
	titley:Float,
	startx:Float,
	starty:Float,
	gfx:Float,
	gfy:Float,
	backgroundSprite:String,
	bpm:Float
}

class TitleState extends MusicBeatState {
	static inline var VS:Float = StageData.SCALE;

	var logo: CitroAnimate;
	var gfDance: CitroAnimate;
	var titleText: CitroAnimate;
	var bg: CitroSprite;

	var danceLeft: Bool = false;
	var danceTimer: Float = 0;
	var bpm: Float = 102;
	var transitioning: Bool = false;

	override public function create(): Void {
		setMusic(Paths.music('freakyMenu'), 1.0, true);
		super.create();

		var titleData: TitleData = loadTitleData();
		bpm = titleData.bpm > 0 ? titleData.bpm : 102;

		bg = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF000000);
		members.push(bg);

		gfDance = makeAnim('gfDanceTitle');
		gfDance.x = titleData.gfx * VS;
		gfDance.y = titleData.gfy * VS;
		addIndices(gfDance, 'danceLeft', 'gfDance', [30, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]);
		addIndices(gfDance, 'danceRight', 'gfDance', [15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29]);
		gfDance.play('danceLeft', true);

		logo = makeAnim('logoBumpin');
		logo.x = titleData.titlex * VS;
		logo.y = titleData.titley * VS;
		addPrefix(logo, 'bump', 'logo bumpin');
		logo.play('bump', true);

		titleText = makeAnim('titleEnter');
		titleText.x = titleData.startx * VS;
		titleText.y = titleData.starty * VS;
		addPrefix(titleText, 'idle', 'ENTER IDLE');
		addPrefix(titleText, 'press', 'ENTER PRESSED');
		titleText.play('idle', true);

		var credits:Alphabet = new Alphabet(100 * VS, 520 * VS, 'FRIDAY NIGHT FUNKIN', false);
		credits.letterScale = 1.2;
		members.push(credits);
	}

	function makeAnim(name: String): CitroAnimate {
		var a: CitroAnimate = new CitroAnimate(Paths.cea(name));
		var s: Float = VS / (a.atlasScale > 0 ? a.atlasScale : 1);
		a.scale.set(s, s);
		members.push(a);
		return a;
	}

	function addPrefix(a: CitroAnimate, animName: String, prefix: String): Bool {
		var names: Array<String> = [];
		var n: Int = 0;
		while (a.frames.exists(prefix + '-' + n)) {
			names.push(prefix + '-' + n);
			n++;
		}
		if (names.length == 0) return false;
		a.addAnimByName(animName, names);
		return true;
	}

	function addIndices(a: CitroAnimate, animName: String, prefix: String, indices: Array<Int>): Bool {
		var names: Array<String> = [];
		for (i in indices) {
			var key: String = prefix + '-' + i;
			if (a.frames.exists(key)) names.push(key);
		}
		if (names.length == 0) return false;
		a.addAnimByName(animName, names);
		return true;
	}

	function loadTitleData(): TitleData {
		var raw: Dynamic = null;
		try {
			var text: String = Paths.getText('images/gfDanceTitle.json');
			if (text != null) raw = Json.parse(text);
		} catch (e: Dynamic) {}

		return {
			titlex: raw != null && raw.titlex != null ? Std.parseFloat(Std.string(raw.titlex)) : -150,
			titley: raw != null && raw.titley != null ? Std.parseFloat(Std.string(raw.titley)) : -100,
			startx: raw != null && raw.startx != null ? Std.parseFloat(Std.string(raw.startx)) : 100,
			starty: raw != null && raw.starty != null ? Std.parseFloat(Std.string(raw.starty)) : 576,
			gfx: raw != null && raw.gfx != null ? Std.parseFloat(Std.string(raw.gfx)) : 512,
			gfy: raw != null && raw.gfy != null ? Std.parseFloat(Std.string(raw.gfy)) : 40,
			backgroundSprite: raw != null && raw.backgroundSprite != null ? Std.string(raw.backgroundSprite) : '',
			bpm: raw != null && raw.bpm != null ? Std.parseFloat(Std.string(raw.bpm)) : 102
		};
	}

	override public function update(delta: Int): Void {
		var elapsed: Float = delta / 1000.0;
		danceTimer += elapsed;
		var beatTime: Float = 60.0 / bpm;
		if (danceTimer >= beatTime) {
			danceTimer -= beatTime;
			danceLeft = !danceLeft;
			if (gfDance != null) gfDance.play(danceLeft ? 'danceRight' : 'danceLeft', true);
			if (logo != null) logo.play('bump', true);
		}

		if (!transitioning && controls.ACCEPT) {
			transitioning = true;
			if (titleText != null) titleText.play('press', true);
			CitroG.sound.play(Paths.sound('confirmMenu'), 0.7);
			CitroTimer.start(0.6, function() {
				CitroG.switchState(new MainMenuState());
			}, 1);
		}

		super.update(delta);
	}
}
