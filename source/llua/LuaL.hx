package llua;

#if LUA_ALLOWED
import llua.Lua.State;

class LuaL {
	public static inline function newstate():State {
		return Lua.newstate();
	}

	public static inline function openlibs(l:State):Void {
		Lua.openSafeLibs(l);
	}

	public static inline function loadfile(l:State, filename:String):Int {
		return untyped __cpp__('lua_hx_loadfilex({0}, {1}.c_str())', l, filename);
	}

	public static function dofile(l:State, filename:String):Int {
		var status:Int = loadfile(l, filename);
		if (status != Lua.LUA_OK) return status;
		return Lua.pcall(l, 0, 0, 0);
	}

	public static function dostring(l:State, code:String):Int {
		var status:Int = Lua.loadstring(l, code);
		if (status != Lua.LUA_OK) return status;
		return Lua.pcall(l, 0, 0, 0);
	}

	public static function loadstring(l:State, code:String):Int {
		return Lua.loadstring(l, code);
	}

	public static function error(l:State, message:String):Void {
		trace('[lua] ' + message);
		Lua.pushstring(l, message);
	}

	public static function typename(l:State, index:Int):String {
		var name:String = Lua.tostring(l, index);
		return name == null ? "unknown" : name;
	}
}
#end
