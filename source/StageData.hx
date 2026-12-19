package;
import JsonUtil;

typedef StageFile = {
	var directory:String;
	var defaultZoom:Float;
	var isPixelStage:Bool;
	var boyfriend:Array<Float>;
	var girlfriend:Array<Float>;
	var opponent:Array<Float>;
	var hide_girlfriend:Bool;
	var camera_boyfriend:Array<Float>;
	var camera_opponent:Array<Float>;
	var camera_girlfriend:Array<Float>;
	var camera_speed:Float;
}

class StageData {
	// Stage and character JSON files use PC (1280x720) coordinates.
	public static inline var SCALE:Float = 0.3125;
	
	static function pair(data:Dynamic, key:String):Array<Float> {
		var arr:Array<Dynamic> = cast JsonUtil.getFieldTrimmed(data, key);
		if (arr == null || arr.length < 2) return [0.0, 0.0];
		return [Std.parseFloat(Std.string(arr[0])) * SCALE, Std.parseFloat(Std.string(arr[1])) * SCALE];
	}

	public static function getStageFile(stage:String):StageFile {
		var path = Paths.getPath('stages/' + stage + '.json');
		var data = JsonUtil.loadJson(path);
		
		if (data != null) {
			var rawBoyfriend = JsonUtil.getFieldTrimmed(data, "boyfriend");
			var rawGirlfriend = JsonUtil.getFieldTrimmed(data, "girlfriend");
			var rawOpponent = JsonUtil.getFieldTrimmed(data, "opponent");
			var rawZoom = JsonUtil.getFieldTrimmed(data, "defaultZoom");
			var rawCamSpeed = JsonUtil.getFieldTrimmed(data, "camera_speed");
			var bfX:Float = 770.0;
			var bfY:Float = 100.0;
			var gfX:Float = 400.0;
			var gfY:Float = 130.0;
			var opX:Float = 100.0;
			var opY:Float = 100.0;
			if (rawBoyfriend != null) {
				var arr:Array<Dynamic> = cast rawBoyfriend;
				if (arr != null && arr.length >= 2) {
					bfX = Std.parseFloat(Std.string(arr[0]));
					bfY = Std.parseFloat(Std.string(arr[1]));
				}
			}
			if (rawGirlfriend != null) {
				var arr:Array<Dynamic> = cast rawGirlfriend;
				if (arr != null && arr.length >= 2) {
					gfX = Std.parseFloat(Std.string(arr[0]));
					gfY = Std.parseFloat(Std.string(arr[1]));
				}
			}
			if (rawOpponent != null) {
				var arr:Array<Dynamic> = cast rawOpponent;
				if (arr != null && arr.length >= 2) {
					opX = Std.parseFloat(Std.string(arr[0]));
					opY = Std.parseFloat(Std.string(arr[1]));
				}
			}

			bfX *= SCALE; bfY *= SCALE;
			gfX *= SCALE; gfY *= SCALE;
			opX *= SCALE; opY *= SCALE;
			var zoom = rawZoom != null ? Std.parseFloat(Std.string(rawZoom)) : 0.9;
			var camSpeed = rawCamSpeed != null ? Std.parseFloat(Std.string(rawCamSpeed)) : 1.0;
			return {
				directory: JsonUtil.getFieldTrimmed(data, "directory") != null ? Std.string(JsonUtil.getFieldTrimmed(data, "directory")) : "",
				defaultZoom: zoom,
				isPixelStage: JsonUtil.getFieldTrimmed(data, "isPixelStage") == true,
				boyfriend: [bfX, bfY],
				girlfriend: [gfX, gfY],
				opponent: [opX, opY],
				hide_girlfriend: JsonUtil.getFieldTrimmed(data, "hide_girlfriend") == true,
				camera_boyfriend: pair(data, "camera_boyfriend"),
				camera_opponent: pair(data, "camera_opponent"),
				camera_girlfriend: pair(data, "camera_girlfriend"),
				camera_speed: camSpeed
			};
		}
		return {
			directory: "", defaultZoom: 0.9, isPixelStage: false,
			boyfriend: [770.0 * SCALE, 100.0 * SCALE], girlfriend: [400.0 * SCALE, 130.0 * SCALE], opponent: [100.0 * SCALE, 100.0 * SCALE],
			hide_girlfriend: false,
			camera_boyfriend: [0.0, 0.0], camera_opponent: [0.0, 0.0], camera_girlfriend: [0.0, 0.0],
			camera_speed: 1.0
		};
	}
}