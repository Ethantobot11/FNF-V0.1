package citro;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;
import g2x.G2;

enum CitroSaveStatus {
	SUCCESSFUL;
	FS_ERROR;
	USES_3DSX;
}

class CitroSave {
	public var status(default, null):CitroSaveStatus;
	public var data:Dynamic = {};
	private var savePath:String = "fs:/vol/external01/FNF/save.json";

	public function new(files:Int = 16, dirs:Int = 1) {
		try {
			final dir = haxe.io.Path.directory(savePath);
			if (dir != null && dir != "") G2.ensureDir(dir);
			if (FileSystem.exists(savePath)) {
				final content = File.getContent(savePath);
				if (content != null && content.length > 0) {
					data = Json.parse(content);
					if (data == null) data = {};
				}
			}
			status = SUCCESSFUL;
		} catch (e:Dynamic) {
			trace("CitroSave wiiu error: " + e);
			data = {};
			status = SUCCESSFUL;
		}
	}

	public function flush():Bool {
		try {
			final jsonStr = Json.stringify(data);
			if (jsonStr != null && jsonStr.length > 0) {
				File.saveContent(savePath, jsonStr);
			}
			return true;
		} catch (e:Dynamic) {
			trace("Failed to flush save: " + e);
			return false;
		}
	}

	public function delete(alsoResetData:Bool = true):Bool {
		if (alsoResetData) data = {};
		try {
			if (FileSystem.exists(savePath)) FileSystem.deleteFile(savePath);
			return true;
		} catch (e:Dynamic) {
			return false;
		}
	}
}
