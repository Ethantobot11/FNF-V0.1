package;

import citro.object.CitroAnimate;

/** Minimal 3DS port of Psych's CheckboxThingie. */
class CheckboxThingie extends CitroAnimate {
	public var daValue(default, set):Bool = false;

	public function new(x:Float = 0, y:Float = 0, ?checked:Bool = false) {
		super(Paths.cea('checkboxanim'));
		this.x = x;
		this.y = y;
		this.scale.set(0.18, 0.18);
		this.bottom = false;

		addPrefix('unchecked', 'checkbox');
		addPrefix('checking', 'checkbox anim');
		addPrefix('checked', 'checkbox finish');
		addPrefix('unchecking', 'checkbox anim reverse');

		daValue = checked;
	}

	function addPrefix(animName:String, prefix:String):Bool {
		var names:Array<String> = [];
		var n:Int = 0;
		while (frames.exists(prefix + '-' + n)) {
			names.push(prefix + '-' + n);
			n++;
		}
		if (names.length == 0) return false;
		addAnimByName(animName, names);
		return true;
	}

	function set_daValue(value:Bool):Bool {
		var anim:String = value ? (daValue ? 'checked' : 'checking') : (daValue ? 'unchecking' : 'unchecked');
		play(anim, true);
		return daValue = value;
	}

	override public function update():Bool {
		var result:Bool = super.update();
		if (finished) {
			if (curAnim == 'checking') play('checked', true);
			else if (curAnim == 'unchecking') play('unchecked', true);
		}
		return result;
	}
}
