package citro.object;

import citro.CitroG;
import citro.backend.CitroColor;
import g2x.G2;

using StringTools;

enum abstract Align(Int) {
	var LEFT;
	var CENTER;
	var RIGHT;
}

enum abstract BorderStyle(Int) {
	var NONE;
	var OUTLINE;
	var SHADOW;
}

/**
 * Wii U text rendering: uses the G2X built-in 8x8 bitmap font, scaled to the
 * 3DS-like 30px line height (so Psych's text scales keep their proportions).
 */
class CitroText extends CitroObject {
	static inline var GLYPH_X:Float = 2.0;
	static inline var GLYPH_Y:Float = 3.0;

	public var text:String = "";
	public var alignment:Align = LEFT;
	public var borderColor:CitroColor = 0xFF000000;
	public var borderSize:Float = 1;
	public var borderStyle:BorderStyle = NONE;
	public var fieldWidth:Float = 0;
	public var nativeFontHeight:Float = 30;

	static var OFFSETS:Array<Array<Float>> = [
		[-1.0, -1.0], [1.0, -1.0], [-1.0, 1.0], [1.0, 1.0],
		[1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0]
	];

	public function new(x:Float = 0, y:Float = 0, Text:String = "") {
		super();
		this.x = x;
		this.y = y;
		this.text = Text;
		updateDimensions();
	}

	inline function effScaleX():Float return (scale == null ? 1 : scale.x) * GLYPH_X;
	inline function effScaleY():Float return (scale == null ? 1 : scale.y) * GLYPH_Y;

	function textWidth(value:String):Float {
		return G2.textWidth(value, effScaleX());
	}

	function textHeight(value:String):Float {
		var lines = 1;
		if (value != null) {
			for (i in 0...value.length) if (value.charCodeAt(i) == 10) lines++;
		}
		return lines * 8 * effScaleY();
	}

	public function updateDimensions():Void {
		width = textWidth(text);
		height = textHeight(text);
	}

	public function loadFont(path:String):Bool {
		return false;
	}

	public function getFontLineHeight():Float {
		return nativeFontHeight;
	}

	inline public function setBorderStyle(color:CitroColor = 0xFF000000, size:Float = 1, style:BorderStyle = OUTLINE):CitroText {
		borderColor = color;
		borderSize = size;
		borderStyle = style;
		return this;
	}

	function drawAt(dx:Float, dy:Float, col:Int, a:Float):Void {
		if (text == null || text.length == 0) return;
		G2.drawText(text, dx, dy, cast col, a, effScaleX(), effScaleY());
	}

	override function update():Bool {
		if (isDestroyed || !visible || alpha <= 0 || scale == null) return false;
		super.update();
		if (text == null || text.length == 0) return true;

		width = textWidth(text);
		height = textHeight(text);

		var newX = x;
		switch (alignment) {
			case CENTER:
				newX += fieldWidth > 0 ? (fieldWidth - width) / 2 : ((bottom ? 320 : 400) - width) / 2;
			case RIGHT:
				newX += fieldWidth > 0 ? fieldWidth - width : (bottom ? 320 : 400) - width;
			default:
		}

		final col:Int = cast color;
		final sx = (scale == null ? 1 : scale.x) * GLYPH_X;
		final sy = (scale == null ? 1 : scale.y) * GLYPH_Y;
		if (borderStyle != NONE && borderSize > 0) {
			final bcol:Int = cast borderColor;
			if (borderStyle == OUTLINE) {
				for (i in 0...8) {
					drawAt(newX + OFFSETS[i][0] * borderSize * sx, y + OFFSETS[i][1] * borderSize * sy, bcol, alpha);
				}
			} else {
				for (i in 1...Std.int(borderSize) + 1) {
					drawAt(newX - i * sx, y + i * sy, bcol, alpha);
				}
			}
		}
		drawAt(newX, y, col, alpha);
		return true;
	}

	override function destroy() {
		super.destroy();
	}
}
