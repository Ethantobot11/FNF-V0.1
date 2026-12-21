package objects;

import citro.object.CitroGroup;
import citro.object.CitroAnimate;
import citro.backend.CitroColor;

/**
 * Minimal Alphabet port: draws text from alphabet.cea, one animated glyph per
 * character, like Psych's Alphabet class.
 */
class Alphabet extends CitroGroup {
	public var text(default, set):String = '';
	public var bold:Bool = true;
	public static var scaleMultiplier:Float = 1.75;
	public var letterScale:Float = 1;
	public var spacing:Float = 2;
	public var autoCenter:Bool = false;
	public var screenWidth:Float = 400;
	public var bottomScreen:Bool = false;

	public var textWidth(default, null):Float = 0;

	var letters:Array<CitroAnimate> = [];
	var startX:Float = 0;
	var startY:Float = 0;

	public function new(x:Float = 0, y:Float = 0, text:String = '', bold:Bool = true, scale:Float = 1) {
		super();
		startX = x;
		startY = y;
		this.bold = bold;
		this.letterScale = scale;
		this.text = text;
	}

	var currentAlpha:Float = 1;

	public function getAlpha():Float return currentAlpha;

	public function setAlpha(value:Float):Void {
		currentAlpha = value;
		for (l in letters) l.alpha = value;
	}

	public function setTint(value:CitroColor):Void {
		for (l in letters) l.color = value;
	}

	public function setBottom(value:Bool):Void {
		bottomScreen = value;
		// The group itself decides which screen it is rendered on; the
		// children are drawn inside that pass.
		this.bottom = value;
		for (l in letters) l.bottom = value;
	}

	public function setVisible(value:Bool):Void {
		this.visible = value;
		for (l in letters) l.visible = value;
		if (fallback != null) fallback.visible = value;
	}

	public function setX(value:Float):Void {
		var dx:Float = value - startX;
		startX = value;
		for (l in letters) l.x += dx;
	}

	public function setY(value:Float):Void {
		var dy:Float = value - startY;
		startY = value;
		for (l in letters) l.y += dy;
	}

	var fallback:citro.object.CitroText = null;
	var pool:Array<CitroAnimate> = [];

	function clearLetters():Void {
		for (l in letters) {
			l.visible = false;
			l.exists = false;
			pool.push(l);
		}
		letters = [];
		if (fallback != null) {
			members.remove(fallback);
			fallback.destroy();
			fallback = null;
		}
	}

	function obtainLetter():CitroAnimate {
		var a:CitroAnimate = pool.pop();
		if (a == null) {
			a = new CitroAnimate(Paths.cea('alphabet'));
			add(a);
		} else {
			a.exists = true;
			a.visible = true;
		}
		a.alpha = currentAlpha;
		return a;
	}

	override public function destroy():Void {
		for (l in pool) l.destroy();
		pool = [];
		super.destroy();
	}

	function glyphFor(a:CitroAnimate, ch:String, style:String):Bool {
		var lower:String = ch.toLowerCase();
		var candidates:Array<String> = [
			ch + ' ' + style + ' instance ',
			lower + ' ' + style + ' instance ',
			lower + ' lowercase instance ',
			lower + ' uppercase instance ',
			ch + ' lowercase instance ',
			ch + ' uppercase instance ',
			'? ' + style + ' instance ',
			'? normal instance '
		];
		for (prefix in candidates) {
			var names:Array<String> = [];
			var n:Int = 0;
			while (a.frames.exists(prefix + '-' + n)) {
				names.push(prefix + '-' + n);
				n++;
			}
			if (names.length > 0) {
				a.addAnimByName('glyph', names);
				a.play('glyph', true);
				return true;
			}
		}
		return false;
	}

	function set_text(value:String):String {
		clearLetters();
		text = value;
		if (value == null) return value;

		// If the alphabet atlas could not be converted, show readable system
		// text instead of magenta placeholders.
		if (!Paths.exists('images/alphabet.cea')) {
			fallback = new citro.object.CitroText(startX, startY, value);
			fallback.scale.set(0.5, 0.5);
			add(fallback);
			textWidth = fallback.width * fallback.scale.x;
			if (autoCenter) {
				var shift:Float = (screenWidth - textWidth) * 0.5 - startX;
				fallback.x += shift;
			}
			return value;
		}

		var style:String = bold ? 'bold' : 'normal';
		var cursorX:Float = 0;
		var cursorY:Float = 0;
		var lineHeight:Float = 0;
		var maxWidth:Float = 0;

		for (ch in value.split('')) {
			if (ch == '\n') {
				cursorX = 0;
				cursorY += (lineHeight > 0 ? lineHeight : 48) * StageData.SCALE;
				continue;
			}
			if (ch == ' ') {
				cursorX += 20 * letterScale * scaleMultiplier * StageData.SCALE;
				continue;
			}

			var a:CitroAnimate = obtainLetter();
			if (!glyphFor(a, ch, style)) {
				a.exists = false;
				a.visible = false;
				pool.push(a);
				cursorX += 10 * letterScale * scaleMultiplier * StageData.SCALE;
				continue;
			}
			var s:Float = letterScale * scaleMultiplier * StageData.SCALE / (a.atlasScale > 0 ? a.atlasScale : 1);
			a.scale.set(s, s);
			a.x = startX + cursorX;
			a.y = startY + cursorY;
			a.bottom = bottomScreen;
			add(a);
			letters.push(a);

			cursorX += a.width * s + spacing * StageData.SCALE;
			if (cursorX > maxWidth) maxWidth = cursorX;
			if (a.height * s > lineHeight) lineHeight = a.height * s;
		}

		textWidth = maxWidth;
		if (autoCenter) {
			var shift:Float = (screenWidth - textWidth) * 0.5 - startX;
			for (l in letters) l.x += shift;
		}

		// If the glyph names did not match, show readable system text instead.
		if (letters.length == 0 && value.length > 0) {
			fallback = new citro.object.CitroText(startX, startY, value);
			fallback.scale.set(0.5, 0.5);
			add(fallback);
			textWidth = fallback.width * fallback.scale.x;
			return value;
		}

		// Keep the first glyph from being clipped at the left edge.
		var minX:Float = 999999;
		for (l in letters) {
			var left:Float = l.getDrawLeft();
			if (left < minX) minX = left;
		}
		if (minX < 8) {
			var push:Float = 8 - minX;
			for (l in letters) l.x += push;
		}
		return value;
	}
}
