package llua;

#if LUA_ALLOWED

/**
 * Minimal Lua 5.4 C API bindings (only what FunkinLua needs).
 * Needs liblua.a from the 3DS portlibs (the GitHub workflow builds and installs it) and "-llua" in haxe3ds.json.
 * Macros of the Lua API are called through __cpp__ so no extern name has to be a macro.
 */
@:include('lua_hx.h')
@:native('lua_State')
extern class LuaStateStruct {}

typedef State = cpp.RawPointer<LuaStateStruct>;

@:include('lua_hx.h')
extern class Lua {
	@:native('luaL_newstate') static function newstate():State;
	@:native('lua_close') static function close(l:State):Void;
	@:native('luaL_loadstring') static function loadstring(l:State, code:cpp.ConstCharStar):Int;
	@:native('lua_getglobal') static function getglobal(l:State, name:cpp.ConstCharStar):Int;
	@:native('lua_setglobal') static function setglobal(l:State, name:cpp.ConstCharStar):Void;
	@:native('lua_pushnumber') static function pushnumber(l:State, n:Float):Void;
	@:native('lua_pushstring') static function pushstring(l:State, s:cpp.ConstCharStar):Void;
	@:native('lua_pushboolean') static function pushboolean(l:State, b:Int):Void;
	@:native('lua_pushnil') static function pushnil(l:State):Void;
	@:native('lua_pushcclosure') static function pushcclosure(l:State, fn:cpp.Callable<State->Int>, upvalues:Int):Void;
	@:native('lua_type') static function type(l:State, index:Int):Int;
	@:native('lua_toboolean') static function toboolean(l:State, index:Int):Int;
	@:native('lua_gettop') static function gettop(l:State):Int;

	public static inline function pcall(l:State, nargs:Int, nresults:Int, errfunc:Int):Int {
		return untyped __cpp__('lua_pcall({0}, {1}, {2}, {3})', l, nargs, nresults, errfunc);
	}

	public static inline function pop(l:State, n:Int):Void {
		untyped __cpp__('lua_settop({0}, -({1}) - 1);', l, n);
	}

	public static inline function tonumber(l:State, index:Int):Float {
		return untyped __cpp__('lua_tonumberx({0}, {1}, NULL)', l, index);
	}

	public static inline function tostring(l:State, index:Int):String {
		return untyped __cpp__('::String(lua_hx_tolstring({0}, {1}))', l, index);
	}

	public static inline function upvalueIndex1():Int {
		return untyped __cpp__('lua_upvalueindex(1)');
	}

	/** base + string + math + table only: no io / os / package, so scripts cannot touch the SD card or run commands. */
	public static inline function openSafeLibs(l:State):Void {
		untyped __cpp__('luaL_requiref({0}, "_G", luaopen_base, 1); lua_settop({0}, -2);', l);
		untyped __cpp__('luaL_requiref({0}, LUA_STRLIBNAME, luaopen_string, 1); lua_settop({0}, -2);', l);
		untyped __cpp__('luaL_requiref({0}, LUA_MATHLIBNAME, luaopen_math, 1); lua_settop({0}, -2);', l);
		untyped __cpp__('luaL_requiref({0}, LUA_TABLIBNAME, luaopen_table, 1); lua_settop({0}, -2);', l);
	}
}

#end
