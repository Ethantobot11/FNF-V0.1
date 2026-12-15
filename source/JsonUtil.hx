package;

#if sys
import sys.io.File;
import sys.FileSystem;
#end
using StringTools;

@:headerInclude("cJSON.h")
@:headerInclude("cJSON.c")
@:headerInclude("cJSON_Utils.h")
@:headerInclude("cJSON_Utils.c")
class JsonUtil {
    static inline var CJSON_FALSE:Int  = 1;
    static inline var CJSON_TRUE:Int   = 2;
    static inline var CJSON_NULL:Int   = 4;
    static inline var CJSON_NUMBER:Int = 8;
    static inline var CJSON_STRING:Int = 16;
    static inline var CJSON_ARRAY:Int  = 32;
    static inline var CJSON_OBJECT:Int = 64;

    public static function sanitizeText(raw:String):String {
        if (raw == null || raw.length == 0) return "";
        if (raw.length >= 3 && raw.charCodeAt(0) == 239 && raw.charCodeAt(1) == 187 && raw.charCodeAt(2) == 191) {
            raw = raw.substr(3);
        }
        var first = raw.indexOf("{");
        var firstArr = raw.indexOf("[");
        if (firstArr != -1 && (first == -1 || firstArr < first)) first = firstArr;
        if (first < 0) return raw;

        var last = raw.lastIndexOf("}");
        var lastArr = raw.lastIndexOf("]");
        if (lastArr > last) last = lastArr;
        if (last < first) return raw;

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

    static function convertNode(node:cpp.Pointer<CJsonNode>):Dynamic {
        if (node == null) return null;
        var t = node.ptr.type & 0xFF;

        if ((t & CJSON_FALSE) != 0) return false;
        if ((t & CJSON_TRUE) != 0) return true;
        if ((t & CJSON_NULL) != 0) return null;
        if ((t & CJSON_NUMBER) != 0) return node.ptr.valuedouble;
        if ((t & CJSON_STRING) != 0) {
            var s:String = node.ptr.valuestring;
            return s != null ? s : "";
        }
        if ((t & CJSON_ARRAY) != 0) {
            var arr:Array<Dynamic> = [];
            var child = node.ptr.child;
            while (child != null) {
                arr.push(convertNode(child));
                child = child.ptr.next;
            }
            return arr;
        }
        if ((t & CJSON_OBJECT) != 0) {
            var obj:Dynamic = {};
            var child = node.ptr.child;
            while (child != null) {
                var key:String = child.ptr.string;
                if (key != null) {
                    Reflect.setField(obj, key.trim(), convertNode(child));
                }
                child = child.ptr.next;
            }
            return obj;
        }
        return null;
    }

    public static function loadJson(path:String):Dynamic {
        #if sys
        if (!FileSystem.exists(path)) {
            trace("File not found: " + path);
            return {};
        }

        var raw = File.getContent(path);
        var clean = sanitizeText(raw);
        var root = CJson.parse(clean);

        if (root == null) {
            trace("cJSON parse error for " + path);
            return {};
        }

        var result = convertNode(root);
        CJson.delete(root);
        return result != null ? result : {};
        #else
        return {};
        #end
    }
}
