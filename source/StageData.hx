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
	public static function getStageFile(stage:String):StageFile {
		var path = 'romfs:/assets/data/stages/' + stage + '.json';
		var data = JsonUtil.loadJson(path);
		
		if (data != null) {
			return {
				directory: JsonUtil.getFieldTrimmed(data, "directory") != null ? Std.string(JsonUtil.getFieldTrimmed(data, "directory")) : "",
				defaultZoom: JsonUtil.getFieldTrimmed(data, "defaultZoom") != null ? Std.parseFloat(Std.string(JsonUtil.getFieldTrimmed(data, "defaultZoom"))) : 1.0,
				isPixelStage: JsonUtil.getFieldTrimmed(data, "isPixelStage") == true,
				boyfriend: JsonUtil.getFieldTrimmed(data, "boyfriend") != null ? cast JsonUtil.getFieldTrimmed(data, "boyfriend") : [260.0, 40.0],
				girlfriend: JsonUtil.getFieldTrimmed(data, "girlfriend") != null ? cast JsonUtil.getFieldTrimmed(data, "girlfriend") : [130.0, 40.0],
				opponent: JsonUtil.getFieldTrimmed(data, "opponent") != null ? cast JsonUtil.getFieldTrimmed(data, "opponent") : [30.0, 40.0],
				hide_girlfriend: JsonUtil.getFieldTrimmed(data, "hide_girlfriend") == true,
				camera_boyfriend: JsonUtil.getFieldTrimmed(data, "camera_boyfriend") != null ? cast JsonUtil.getFieldTrimmed(data, "camera_boyfriend") : [0.0, 0.0],
				camera_opponent: JsonUtil.getFieldTrimmed(data, "camera_opponent") != null ? cast JsonUtil.getFieldTrimmed(data, "camera_opponent") : [0.0, 0.0],
				camera_girlfriend: JsonUtil.getFieldTrimmed(data, "camera_girlfriend") != null ? cast JsonUtil.getFieldTrimmed(data, "camera_girlfriend") : [0.0, 0.0],
				camera_speed: JsonUtil.getFieldTrimmed(data, "camera_speed") != null ? Std.parseFloat(Std.string(JsonUtil.getFieldTrimmed(data, "camera_speed"))) : 1.0
			};
		}
		
		return {
			directory: "", defaultZoom: 1.0, isPixelStage: false,
			boyfriend: [260.0, 40.0], girlfriend: [130.0, 40.0], opponent: [30.0, 40.0],
			hide_girlfriend: false,
			camera_boyfriend: [0.0, 0.0], camera_opponent: [0.0, 0.0], camera_girlfriend: [0.0, 0.0],
			camera_speed: 1.0
		};
	}
}