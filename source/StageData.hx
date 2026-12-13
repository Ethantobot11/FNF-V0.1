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
	static var scaleX:Float = 400.0 / 1280.0;
	static var scaleY:Float = 240.0 / 720.0;
	
	public static function getStageFile(stage:String):StageFile {
		var path = 'romfs:/assets/stages/' + stage + '.json';
		var data = JsonUtil.loadJson(path);
		
		if (data != null) {
			var rawBoyfriend = JsonUtil.getFieldTrimmed(data, "boyfriend");
			var rawGirlfriend = JsonUtil.getFieldTrimmed(data, "girlfriend");
			var rawOpponent = JsonUtil.getFieldTrimmed(data, "opponent");
			var rawZoom = JsonUtil.getFieldTrimmed(data, "defaultZoom");
			var rawCamSpeed = JsonUtil.getFieldTrimmed(data, "camera_speed");
			var bfX:Float = 240.0;
			var bfY:Float = 100.0;
			var gfX:Float = 125.0;
			var gfY:Float = 40.0;
			var opX:Float = 30.0;
			var opY:Float = 40.0;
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

			if (bfX > 500) { bfX *= scaleX; bfY *= scaleY; }
			if (gfX > 500) { gfX *= scaleX; gfY *= scaleY; }
			if (opX > 500) { opX *= scaleX; opY *= scaleY; }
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
				camera_boyfriend: [0.0, 0.0],
				camera_opponent: [0.0, 0.0],
				camera_girlfriend: [0.0, 0.0],
				camera_speed: camSpeed
			};
		}
		return {
			directory: "", defaultZoom: 0.9, isPixelStage: false,
			boyfriend: [240.0, 100.0], girlfriend: [125.0, 40.0], opponent: [30.0, 40.0],
			hide_girlfriend: false,
			camera_boyfriend: [0.0, 0.0], camera_opponent: [0.0, 0.0], camera_girlfriend: [0.0, 0.0],
			camera_speed: 1.0
		};
	}
}