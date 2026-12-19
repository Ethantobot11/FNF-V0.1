package citro.util;

#if (!wiiu || !cafe)

import citro.math.CitroMath;


class CitroStringUtil {
	
	public static function formatBytes(Bytes:Float, Precision:Int = 2):String {
		var curUnit:Int = 0;
		final units:Array<String> = ["Bytes", "kB", "MB", "GB", "TB", "PB"];
		while (Bytes >= 1024 && curUnit < units.length - 1) {
			Bytes /= 1024;
			curUnit++;
		}

		var spl:Array<String> = Std.string(CitroMath.roundDecimal(Bytes, Precision)).split(".");
		return '${spl[0]}.${spl[1].substr(0, Precision)}${units[curUnit]}';
	}

	
	public static function round(fl:Float, prec:Int = 0):String {
		final ret:Array<String> = Std.string(fl).split(".");
		if (prec == 0) return ret[0];
		return '${ret[0]}.${ret[1].substr(0, prec)}';
	}

	
	public static function capitalize(text:String):String {
		return '${text.substr(0, 1).toUpperCase()}${text.substr(1)}';
	}
}

#end