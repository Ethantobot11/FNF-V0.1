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
			var rawCamBoyfriend = JsonUtil.getFieldTrimmed(data, "camera_boyfriend");
			var rawCamOpponent = JsonUtil.getFieldTrimmed(data, "camera_opponent");
			var rawCamGirlfriend = JsonUtil.getFieldTrimmed(data, "camera_girlfriend");
			var rawZoom = JsonUtil.getFieldTrimmed(data, "defaultZoom");
			var rawCamSpeed = JsonUtil.getFieldTrimmed(data, "camera_speed");

			var bfX = rawBoyfriend != null ? Std.parseFloat(Std.string(cast rawBoyfriend)[0]) : 240.0;
			var bfY = rawBoyfriend != null ? Std.parseFloat(Std.string(cast rawBoyfriend)[1]) : 100.0;
			var gfX = rawGirlfriend != null ? Std.parseFloat(Std.string(cast rawGirlfriend)[0]) : 125.0;
			var gfY = rawGirlfriend != null ? Std.parseFloat(Std.string(cast rawGirlfriend)[1]) : 40.0;
			var opX = rawOpponent != null ? Std.parseFloat(Std.string(cast rawOpponent)[0]) : 30.0;
			var opY = rawOpponent != null ? Std.parseFloat(Std.string(cast rawOpponent)[1]) : 40.0;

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