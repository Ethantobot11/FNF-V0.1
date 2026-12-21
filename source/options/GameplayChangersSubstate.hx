package options;

import citro.CitroG;
import citro.state.CitroSubState;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backend.ClientPrefs;

private typedef ChangerOption = {
	var name:String;
	var key:String;
	var type:String;
	var desc:String;
	var min:Float;
	var max:Float;
	var step:Float;
	var ?options:Array<String>;
}


class GameplayChangersSubstate extends CitroSubState {
	var opts:Array<ChangerOption> = [];
	var texts:Array<Alphabet> = [];
	var checkboxes:Array<CheckboxThingie> = [];
	var descText:Alphabet;
	var cur:Int = 0;

	public function new() {
		super(0xFF000000);
	}

	function label(x:Float, y:Float, text:String, scale:Float, bottomScreen:Bool):Alphabet {
		final t:Alphabet = new Alphabet(x, y, text, true, scale);
		t.setTint(0xFFFFFFFF);
		t.setBottom(bottomScreen);
		add(t);
		return t;
	}

	override public function create():Void {
		super.create();

		opts = [
			{name: 'Scroll Type', key: 'scrolltype', type: 'string', desc: 'Multiplicative = chart speed x value, Constant = fixed value', min: 0, max: 0, step: 0, options: ['multiplicative', 'constant']},
			{name: 'Scroll Speed', key: 'scrollspeed', type: 'float', desc: 'How fast the notes scroll', min: 0.35, max: 3, step: 0.05},
			{name: 'Health Gain', key: 'healthgain', type: 'float', desc: 'Multiplier for the health you gain', min: 0, max: 5, step: 0.1},
			{name: 'Health Loss', key: 'healthloss', type: 'float', desc: 'Multiplier for the health you lose', min: 0.5, max: 5, step: 0.1},
			{name: 'Instakill on Miss', key: 'instakill', type: 'bool', desc: 'Any miss ends the song', min: 0, max: 0, step: 0},
			{name: 'Practice Mode', key: 'practice', type: 'bool', desc: 'You cannot die', min: 0, max: 0, step: 0},
			{name: 'Botplay', key: 'botplay', type: 'bool', desc: 'The game plays your side for you', min: 0, max: 0, step: 0}
		];

		label(10, 6, 'GAMEPLAY CHANGERS', 0.5, false);
		for (i in 0...opts.length) {
			texts.push(label(20, 40 + i * 26, '', 0.45, false));
			var cb = new CheckboxThingie(3, 40 + i * 26, get(opts[i].key) == true);
			cb.scale.set(0.16, 0.16);
			cb.visible = opts[i].type == 'bool';
			add(cb);
			checkboxes.push(cb);
		}

		label(10, 12, 'UP/DOWN  select      LEFT/RIGHT  change', 0.35, true);
		label(10, 30, 'A  toggle      SELECT  reset all      B  back', 0.35, true);
		descText = label(10, 90, '', 0.38, true);

		for (i in 0...opts.length) refreshRow(i);
		refreshDesc();
	}

	function get(key:String):Dynamic {
		return ClientPrefs.gameplaySettings.get(key);
	}

	function set(key:String, value:Dynamic):Void {
		ClientPrefs.gameplaySettings.set(key, value);
	}

	function minFor(o:ChangerOption):Float {
		return (o.key == 'scrollspeed' && get('scrolltype') == 'constant') ? 1.0 : o.min;
	}

	function maxFor(o:ChangerOption):Float {
		return (o.key == 'scrollspeed' && get('scrolltype') == 'constant') ? 6.0 : o.max;
	}

	function valueText(o:ChangerOption):String {
		return switch (o.type) {
			case 'bool': '';
			case 'float': Std.string(Math.round(Std.parseFloat(Std.string(get(o.key))) * 100) / 100) + 'x';
			default: Std.string(get(o.key));
		}
	}

	function refreshRow(i:Int):Void {
		var label:String = opts[i].name + ':  ' + valueText(opts[i]);
		// Rebuilding an Alphabet is expensive on the 2DS; only do it when the
		// row text really changed.
		if (texts[i].text != label) texts[i].text = label;
		texts[i].setAlpha(i == cur ? 1.0 : 0.55);
		if (i < checkboxes.length) checkboxes[i].daValue = get(opts[i].key) == true;
	}

	function refreshDesc():Void {
		descText.text = opts[cur].desc;
	}

	function select(by:Int):Void {
		cur = (cur + by + opts.length) % opts.length;
		for (i in 0...opts.length) refreshRow(i);
		refreshDesc();
		CitroG.sound.play(Paths.sound('scrollMenu'));
	}

	function change(dir:Int):Void {
		final o:ChangerOption = opts[cur];
		switch (o.type) {
			case 'bool':
				set(o.key, get(o.key) != true);
			case 'string':
				var i:Int = o.options.indexOf(Std.string(get(o.key))) + dir;
				if (i < 0) i = o.options.length - 1;
				if (i >= o.options.length) i = 0;
				set(o.key, o.options[i]);
				if (o.key == 'scrolltype') {
					
					final speedOpt:ChangerOption = opts[1];
					final v:Float = Std.parseFloat(Std.string(get('scrollspeed')));
					set('scrollspeed', Math.max(minFor(speedOpt), Math.min(maxFor(speedOpt), v)));
				}
			case 'float':
				var v:Float = Std.parseFloat(Std.string(get(o.key))) + dir * o.step;
				v = Math.max(minFor(o), Math.min(maxFor(o), v));
				set(o.key, Math.round(v * 100) / 100);
		}
		for (i in 0...opts.length) refreshRow(i);
		CitroG.sound.play(Paths.sound('scrollMenu'));
	}

	override public function update(delta:Int):Void {
		super.update(delta);

		if (controls.UI_UP_P) select(-1);
		if (controls.UI_DOWN_P) select(1);
		if (controls.UI_LEFT_P) change(-1);
		if (controls.UI_RIGHT_P) change(1);
		if (controls.ACCEPT && opts[cur].type == 'bool') change(1);

		if (HID.keyPressed(HIDKey.SELECT)) {
			ClientPrefs.resetGameplaySettings();
			for (i in 0...opts.length) refreshRow(i);
		}

		if (controls.BACK) {
			ClientPrefs.saveSettings();
			CitroG.sound.play(Paths.sound('cancelMenu'));
			close();
		}
	}
}
