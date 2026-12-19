package llua;

#if LUA_ALLOWED

@:include('lua_hx.h')
@:native('lua_State')
extern class LuaStateStruct {}

typedef State = cpp.RawPointer<LuaStateStruct>;

@:include('lua_hx.h')
extern class Lua {
	public static inline var LUA_OK:Int = 0;
	public static inline var LUA_YIELD:Int = 1;
	public static inline var LUA_ERRRUN:Int = 2;
	public static inline var LUA_ERRSYNTAX:Int = 3;
	public static inline var LUA_ERRMEM:Int = 4;
	public static inline var LUA_ERRERR:Int = 5;

	public static inline var LUA_TNONE:Int = -1;
	public static inline var LUA_TNIL:Int = 0;
	public static inline var LUA_TBOOLEAN:Int = 1;
	public static inline var LUA_TLIGHTUSERDATA:Int = 2;
	public static inline var LUA_TNUMBER:Int = 3;
	public static inline var LUA_TSTRING:Int = 4;
	public static inline var LUA_TTABLE:Int = 5;
	public static inline var LUA_TFUNCTION:Int = 6;
	public static inline var LUA_TUSERDATA:Int = 7;
	public static inline var LUA_TTHREAD:Int = 8;

	@:native('luaL_newstate') public static function newstate():State;
	@:native('lua_close') public static function close(l:State):Void;
	@:native('luaL_loadstring') public static function loadstring(l:State, code:cpp.ConstCharStar):Int;
	@:native('lua_getglobal') public static function getglobal(l:State, name:cpp.ConstCharStar):Int;
	@:native('lua_setglobal') public static function setglobal(l:State, name:cpp.ConstCharStar):Void;
	@:native('lua_pushnumber') public static function pushnumber(l:State, n:Float):Void;
	@:native('lua_pushinteger') public static function pushinteger(l:State, n:Int):Void;
	@:native('lua_pushstring') public static function pushstring(l:State, s:cpp.ConstCharStar):Void;
	@:native('lua_pushboolean') public static function pushboolean(l:State, b:Int):Void;
	@:native('lua_pushnil') public static function pushnil(l:State):Void;
	@:native('lua_pushcclosure') public static function pushcclosure(l:State, fn:cpp.Callable<State->Int>, upvalues:Int):Void;
	@:native('lua_type') public static function type(l:State, index:Int):Int;
	@:native('lua_toboolean') public static function toboolean(l:State, index:Int):Int;
	@:native('lua_gettop') public static function gettop(l:State):Int;
	@:native('lua_tolstring') public static function tolstring(l:State, index:Int, len:cpp.RawPointer<cpp.SizeT>):cpp.ConstCharStar;

	public static inline function pcall(l:State, nargs:Int, nresults:Int, errfunc:Int):Int {
		return untyped __cpp__('lua_hx_pcall({0}, {1}, {2}, {3})', l, nargs, nresults, errfunc);
	}

	public static inline function settop(l:State, idx:Int):Void {
		untyped __cpp__('lua_hx_settop({0}, {1})', l, idx);
	}

	public static inline function pop(l:State, n:Int):Void {
		untyped __cpp__('lua_settop({0}, -({1}) - 1)', l, n);
	}

	public static inline function tonumber(l:State, index:Int):Float {
		return untyped __cpp__('lua_tonumberx({0}, {1}, NULL)', l, index);
	}

	public static inline function tointeger(l:State, index:Int):Int {
		return untyped __cpp__('lua_tointegerx({0}, {1}, NULL)', l, index);
	}

	public static inline function tostring(l:State, index:Int):String {
		return untyped __cpp__('::String(lua_hx_tolstring({0}, {1}))', l, index);
	}

	public static inline function upvalueIndex1():Int {
		return untyped __cpp__('lua_upvalueindex(1)');
	}

	public static inline function createtable(l:State, narr:Int, nrec:Int):Void {
		untyped __cpp__('lua_hx_createtable({0}, {1}, {2})', l, narr, nrec);
	}

	public static inline function newtable(l:State):Void {
		untyped __cpp__('lua_hx_newtable({0})', l);
	}

	public static inline function pushvalue(l:State, index:Int):Void {
		untyped __cpp__('lua_hx_pushvalue({0}, {1})', l, index);
	}

	public static inline function rawget(l:State, index:Int):Void {
		untyped __cpp__('lua_hx_rawget({0}, {1})', l, index);
	}

	public static inline function rawset(l:State, index:Int):Void {
		untyped __cpp__('lua_hx_rawset({0}, {1})', l, index);
	}

	public static inline function getfield(l:State, index:Int, k:cpp.ConstCharStar):Void {
		untyped __cpp__('lua_hx_getfield({0}, {1}, {2})', l, index, k);
	}

	public static inline function setfield(l:State, index:Int, k:cpp.ConstCharStar):Void {
		untyped __cpp__('lua_hx_setfield({0}, {1}, {2})', l, index, k);
	}

	public static inline function next(l:State, index:Int):Int {
		return untyped __cpp__('lua_hx_next({0}, {1})', l, index);
	}

	public static inline function isnumber(l:State, index:Int):Bool {
		return untyped __cpp__('lua_isnumber({0}, {1}) != 0', l, index);
	}

	public static inline function isstring(l:State, index:Int):Bool {
		return untyped __cpp__('lua_isstring({0}, {1}) != 0', l, index);
	}

	public static inline function isboolean(l:State, index:Int):Bool {
		return untyped __cpp__('lua_isboolean({0}, {1}) != 0', l, index);
	}

	public static inline function isnil(l:State, index:Int):Bool {
		return untyped __cpp__('lua_isnil({0}, {1}) != 0', l, index);
	}

	public static inline function istable(l:State, index:Int):Bool {
		return untyped __cpp__('lua_istable({0}, {1}) != 0', l, index);
	}

	public static inline function isfunction(l:State, index:Int):Bool {
		return untyped __cpp__('lua_isfunction({0}, {1}) != 0', l, index);
	}

	public static inline function absoluteIndex(l:State, index:Int):Int {
		return untyped __cpp__('lua_hx_absolute_index({0}, {1})', l, index);
	}

	public static inline function pushglobaltable(l:State):Void {
		untyped __cpp__('lua_hx_pushglobaltable({0})', l);
	}

	public static inline function openSafeLibs(l:State):Void {
		untyped __cpp__('luaL_requiref({0}, "_G", luaopen_base, 1); lua_settop({0}, -2);', l);
		untyped __cpp__('luaL_requiref({0}, LUA_STRLIBNAME, luaopen_string, 1); lua_settop({0}, -2);', l);
		untyped __cpp__('luaL_requiref({0}, LUA_MATHLIBNAME, luaopen_math, 1); lua_settop({0}, -2);', l);
		untyped __cpp__('luaL_requiref({0}, LUA_TABLIBNAME, luaopen_table, 1); lua_settop({0}, -2);', l);
		untyped __cpp__('luaL_requiref({0}, LUA_UTF8LIBNAME, luaopen_utf8, 1); lua_settop({0}, -2);', l);
	}

	public static inline function init_callbacks(l:State):Void {
	}

	public static inline function version():String {
		return "Lua 5.4";
	}
}

#end
