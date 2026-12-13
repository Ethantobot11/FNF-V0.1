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
        if (raw.length >= 3 && raw.charCodeAt(0) == 0xEF && raw.charCodeAt(1) == 0xBB && raw.charCodeAt(2) == 0xBF) {
            raw = raw.substr(3);
        } else if (raw.length >= 2 && raw.charCodeAt(0) == 0xFF && raw.charCodeAt(1) == 0xFE) {
            raw = raw.substr(2);
        } else if (raw.length > 0 && (raw.charCodeAt(0) == 0xFEFF || raw.charCodeAt(0) == 0xFFFE)) {
            raw = raw.substr(1);
        }

        var buf = new StringBuf();
        for (i in 0...raw.length) {
            var c = raw.charCodeAt(i);
            if (c == 9 || c == 10 || c == 13) { buf.addChar(c); continue; }
            if (c == 0 || c == 65533 || c == 0xFFFE) continue;
            if (c >= 32) buf.addChar(c);
        }
        return buf.toString();
    }

    public static function sanitizeJson(raw:String):String {
        var clean = sanitizeText(raw);
        if (clean.length == 0) return "";
        
        var first = -1, firstChar = 0;
        for (i in 0...clean.length) {
            var c = clean.charCodeAt(i);
            if (c == '{'.code || c == '['.code) { first = i; firstChar = c; break; }
        }
        if (first < 0) return clean;
        
        var last = -1;
        var i = clean.length - 1;
        while (i >= first) {
            var c = clean.charCodeAt(i);
            if ((firstChar == '{'.code && c == '}'.code) || (firstChar == '['.code && c == ']'.code)) { 
                last = i; 
                break; 
            }
            i--;
        }
        if (last < 0) return clean;
        
        return clean.substr(first, last - first + 1);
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