package citro;

#if (!wiiu || !cafe)

import haxe.Json;
import haxe3ds.services.FS;
import sys.FileSystem;
import sys.io.File;

enum CitroSaveStatus {
	SUCCESSFUL;
	FS_ERROR;
	USES_3DSX;
}

class CitroSave {
	public var status(default, null):CitroSaveStatus;
	public var data:Dynamic = {};
	private var savePath:String = "sdmc:/FNF/save.json";

	public function new(files:Int = 16, dirs:Int = 1) {
		try {
			#if IS_3DSX
			status = USES_3DSX;
			trace("Warning: Saves are not supported in 3DSX mode. Use CIA.");
			#else
			if (FS.mountSaveData("sdmc", files, dirs).isFail()) {
				status = FS_ERROR;
				trace("Error: Failed to mount Save Data.");
				data = {};
				return;
			}

			if (FileSystem.exists(savePath)) {
				try {
					var content = File.getContent(savePath);
					if (content != null && content.length > 0) {
						data = Json.parse(content);
						if (data == null) data = {};
					}
				} catch (e:Dynamic) {
					trace("Error parsing save file, resetting: " + e);
					try {
						FileSystem.deleteFile(savePath);
					} catch (e2:Dynamic) {
						trace("Could not delete corrupted save: " + e2);
					}
					data = {};
				}
			} else {
				data = {};
			}
			status = SUCCESSFUL;
			#end
		} catch (e:Dynamic) {
			trace("CitroSave constructor error: " + e);
			data = {};
			status = SUCCESSFUL;
		}
	}

	public function flush():Bool {
		if (status != SUCCESSFUL) return false;

		try {
			var jsonStr = Json.stringify(data);
			if (jsonStr != null && jsonStr.length > 0) {
				File.saveContent(savePath, jsonStr);
				#if !IS_3DSX
				FS.flushAndCommit();
				#end
			}
			return true;
		} catch (e:Dynamic) {
			trace("Failed to flush save: " + e);
			return false;
		}
	}

	public function delete(alsoResetData:Bool = true):Bool {
		if (status != SUCCESSFUL) return false;

		if (alsoResetData) data = {};

		try {
			if (FileSystem.exists(savePath)) {
				FileSystem.deleteFile(savePath);
			}
			#if !IS_3DSX
			FS.flushAndCommit();
			#end
			return true;
		} catch (e:Dynamic) {
			return false;
		}
	}
}
#end