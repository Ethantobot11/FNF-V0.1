package citro.c2d;

import citro.backend.CitroColor;
import g2x.G2;

/**
 * Wii U replacement for the citro2d primitive drawing helpers (approximated
 * with G2X SDL drawing).
 */
class CitroObjectDraw {
	public static function drawTriangle(arrayX:Array<Float>, arrayY:Array<Float>, arrayC:Array<CitroColor>):Bool {
		if (arrayX.length > 2 && arrayY.length > 2 && arrayC.length > 0) {
			while (arrayC.length < 3) arrayC.push(arrayC[0]);
			final c = cast arrayC[0];
			G2.drawLine(arrayX[0], arrayY[0], arrayX[1], arrayY[1], cast c);
			G2.drawLine(arrayX[1], arrayY[1], arrayX[2], arrayY[2], cast c);
			G2.drawLine(arrayX[2], arrayY[2], arrayX[0], arrayY[0], cast c);
			return true;
		}
		return false;
	}

	public static function drawLine(arrayX:Array<Float>, arrayY:Array<Float>, arrayC:Array<CitroColor>, thickness:Float = 4):Bool {
		if (arrayX.length > 1 && arrayY.length > 1 && arrayC.length > 0) {
			G2.drawLine(arrayX[0], arrayY[0], arrayX[1], arrayY[1], cast arrayC[0]);
			return true;
		}
		return false;
	}

	public static function drawRect(x:Float, y:Float, w:Float, h:Float, color:Array<CitroColor>):Bool {
		if (color.length == 0) return false;
		G2.drawRect(x, y, w, h, cast color[0]);
		return true;
	}

	public static function drawCircle(x:Float, y:Float, radius:Float, color:Array<CitroColor>):Bool {
		if (color.length == 0) return false;
		G2.drawRect(x - radius, y - radius, radius * 2, radius * 2, cast color[0]);
		return true;
	}

	public static function drawEllipse(x:Float, y:Float, w:Float, h:Float, color:Array<CitroColor>):Bool {
		if (color.length == 0) return false;
		G2.drawRect(x, y, w, h, cast color[0]);
		return true;
	}
}
