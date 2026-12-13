package;
import haxe.Json;
#if sys
import sys.io.File;
import sys.FileSystem;
#end
using StringTools;

class JsonUtil {
    public static function sanitizeText(raw:String):String {
        if (raw == null || raw.length == 0) return "";
        if (raw.length >= 3 && raw.charCodeAt(0) == 239 && raw.charCodeAt(1) == 187 && raw.charCodeAt(2) == 191) {
            raw = raw.substr(3);
        }
        var buf = new StringBuf();
        for (i in 0...raw.length) {
            var c = raw.charCodeAt(i);
            if (c == 9 || c == 10 || c == 13) { buf.addChar(c); continue; }
            if (c == 0 || c == 65533 || c == 0xFFFE) continue;
            if (c >= 32 && c <= 126) buf.addChar(c);
        }
        raw = buf.toString();

        var first = -1, firstChar = 0;
        for (i in 0...raw.length) {
            var c = raw.charCodeAt(i);
            if (c == '{'.code || c == '['.code) { first = i; firstChar = c; break; }
        }
        if (first < 0) return raw;
        var last = -1;
        var i = raw.length - 1;
        while (i >= first) {
            var c = raw.charCodeAt(i);
            if ((firstChar == '{'.code && c == '}'.code) || (firstChar == '['.code && c == ']'.code)) {
                last = i; break;
            }
            i--;
        }
        if (last < 0) return raw;
        return raw.substr(first, last - first + 1);
    }

    public static function sanitizeJson(raw:String):String {
        return sanitizeText(raw);
    }

    public static function getFieldTrimmed(obj:Dynamic, key:String):Dynamic {
        if (obj == null) return null;
        if (Reflect.hasField(obj, key)) return Reflect.field(obj, key);
        for (f in Reflect.fields(obj)) {
            if (f != null && f.trim() == key) return Reflect.field(obj, f);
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
                return {};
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