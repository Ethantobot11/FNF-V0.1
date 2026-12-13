package;
import haxe.Json;
#if sys
import sys.io.File;
import sys.FileSystem;
#end
using StringTools;

class JsonUtil {
    public static function sanitizeJson(json:String):String {
        if (json == null) return "";
        if (json.charCodeAt(0) == 65279) {
            json = json.substr(1);
        }
        var buf = new StringBuf();
        for (i in 0...json.length) {
            var code = json.charCodeAt(i);
            if (code >= 32 || code == 9 || code == 10 || code == 13 || code > 127) {
                buf.addChar(code);
            }
        }
        return buf.toString().trim();
    }

    public static function getFieldTrimmed(obj:Dynamic, key:String):Dynamic {
        if (obj == null) return null;
        if (Reflect.hasField(obj, key)) return Reflect.field(obj, key);
        for (f in Reflect.fields(obj)) {
            if (f.trim() == key) return Reflect.field(obj, f);
        }
        return null;
    }

    public static function loadJson(path:String):Dynamic {
        #if sys
        if (FileSystem.exists(path)) {
            var raw = File.getContent(path);
            var clean = sanitizeJson(raw);
            try {
                return Json.parse(clean);
            } catch (e:Dynamic) {
                trace("JSON parse error for " + path + ": " + e);
                try {
                    return Json.parse(raw);
                } catch(e2:Dynamic) {
                    trace("Fallback parse also failed for " + path + ": " + e2);
                    return {};
                }
            }
        } else {
            trace("File not found: " + path);
            return {};
        }
        #else
        return {};
        #end
    }
}