package;

#if sys
import sys.io.File;
import sys.FileSystem;
#end
import haxe.Json;
import JsonUtil;

using StringTools;

typedef WeekFile = {
	var songs:Array<Dynamic>;
	var weekCharacters:Array<String>;
	var weekBackground:String;
	var weekBefore:String;
	var storyName:String;
	var weekName:String;
	var freeplayColor:Array<Int>;
	var startUnlocked:Bool;
	var hiddenUntilUnlocked:Bool;
	var hideStoryMode:Bool;
	var hideFreeplay:Bool;
	var difficulties:String;
}

class WeekData {
	public static var weeksLoaded:Map<String, WeekData> = new Map<String, WeekData>();
	public static var weeksList:Array<String> = [];
	
	public var songs:Array<Dynamic>;
	public var weekCharacters:Array<String>;
	public var weekBackground:String;
	public var weekBefore:String;
	public var storyName:String;
	public var weekName:String;
	public var freeplayColor:Array<Int>;
	public var startUnlocked:Bool;
	public var hiddenUntilUnlocked:Bool;
	public var hideStoryMode:Bool;
	public var hideFreeplay:Bool;
	public var difficulties:String;

	public var fileName:String;
	
	public function new(data:Dynamic, fileName:String) {
		songs = JsonUtil.getFieldTrimmed(data, "songs");
		weekCharacters = JsonUtil.getFieldTrimmed(data, "weekCharacters");
		weekBackground = JsonUtil.getFieldTrimmed(data, "weekBackground");
		weekBefore = JsonUtil.getFieldTrimmed(data, "weekBefore");
		storyName = JsonUtil.getFieldTrimmed(data, "storyName");
		weekName = JsonUtil.getFieldTrimmed(data, "weekName");
		freeplayColor = JsonUtil.getFieldTrimmed(data, "freeplayColor");
		difficulties = JsonUtil.getFieldTrimmed(data, "difficulties");

		var startUnlockedVal = JsonUtil.getFieldTrimmed(data, "startUnlocked");
		startUnlocked = startUnlockedVal != null ? startUnlockedVal : true;
		
		var hiddenVal = JsonUtil.getFieldTrimmed(data, "hiddenUntilUnlocked");
		hiddenUntilUnlocked = hiddenVal != null ? hiddenVal : false;
		
		var hideStoryVal = JsonUtil.getFieldTrimmed(data, "hideStoryMode");
		hideStoryMode = hideStoryVal != null ? hideStoryVal : false;
		
		var hideFreeplayVal = JsonUtil.getFieldTrimmed(data, "hideFreeplay");
		hideFreeplay = hideFreeplayVal != null ? hideFreeplayVal : false;

		this.fileName = fileName;
	}

	/** Week names found in one weeks/ folder (weekList.txt if present, otherwise every .json). */
	#if sys
	static function readWeekNames(weeksDir:String):Array<String> {
		var weekNames:Array<String> = [];
		var weekListPath = weeksDir + "weekList.txt";
		
		if (FileSystem.exists(weekListPath)) {
			var content = File.getContent(weekListPath);
			var lines = content.split("\n");
			for (line in lines) {
				var cleanLine = ~/[^a-zA-Z0-9_\-]/g.replace(line.trim(), "");
				if (cleanLine.length > 0) {
					if (FileSystem.exists(weeksDir + cleanLine + ".json")) {
						weekNames.push(cleanLine);
					} else {
						trace("WARNING: weekList.txt mentions '" + cleanLine + "' but " + cleanLine + ".json does not exist! Skipping to prevent crashes.");
					}
				}
			}
		} else {
			var files = FileSystem.readDirectory(weeksDir);
			for (file in files) {
				if (file.endsWith(".json")) {
					var weekName = file.substr(0, file.length - 5);
					if (!~/^[a-zA-Z0-9_\-]+$/.match(weekName)) {
						trace("WARNING: Skipping invalid week file: " + file);
						continue;
					}
					weekNames.push(weekName);
				}
			}
		}
		return weekNames;
	}
	#end

	/** Loads the weeks of every enabled mod (top of the list first) and then the base game. A mod week hides a base week with the same file name. */
	public static function reloadWeekFiles(isStoryMode:Null<Bool> = false) {
		weeksList = [];
		weeksLoaded.clear();
		
		#if sys
		var roots:Array<String> = ModManager.activePaths().copy();
		roots.push(Paths.BASE);

		for (root in roots) {
			var weeksDir = root + "weeks/";
			if (!FileSystem.exists(weeksDir)) {
				if (root == Paths.BASE) trace("Weeks directory not found: " + weeksDir);
				continue;
			}

			for (weekName in readWeekNames(weeksDir)) {
				if (weeksLoaded.exists(weekName)) continue;
				
				var path = weeksDir + weekName + ".json";
				var data = JsonUtil.loadJson(path);
				
				if (data != null) {
					var weekData = new WeekData(data, weekName);
					var shouldLoad = true;
					if (isStoryMode != null) {
						if (isStoryMode && weekData.hideStoryMode) shouldLoad = false;
						if (!isStoryMode && weekData.hideFreeplay) shouldLoad = false;
					} else {
						if (weekData.hideFreeplay) shouldLoad = false;
					}
					
					if (shouldLoad) {
						weeksLoaded.set(weekName, weekData);
						weeksList.push(weekName);
					}
				}
			}
		}
		#end
	}

	public static function getWeekFileName():String {
		var idx = 0;
		if (idx >= 0 && idx < weeksList.length) {
			return weeksList[idx];
		}
		return weeksList.length > 0 ? weeksList[0] : "tutorial";
	}

	public static function getCurrentWeek():WeekData {
		var name = getWeekFileName();
		return weeksLoaded.exists(name) ? weeksLoaded.get(name) : null;
	}

	public static function loadTheFirstEnabledMod() {}
}
