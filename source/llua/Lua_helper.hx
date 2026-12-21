package llua;

#if LUA_ALLOWED
import llua.Lua.State;

class Lua_helper {
	static var registered:Array<Dynamic> = [];

	public static function add_callback(l:State, name:String, func:Dynamic):Void {
		registered.push(func);
		var id:Int = registered.length;
		Lua.pushnumber(l, id);
		Lua.pushcclosure(l, cpp.Function.fromStaticFunction(trampoline), 1);
		Lua.setglobal(l, name);
	}

	@:keep
	static function trampoline(l:State):Int {
		var id:Int = Std.int(Lua.tonumber(l, Lua.upvalueIndex1()));
		if (id < 1 || id > registered.length) return 0;
		var fn:Dynamic = registered[id - 1];
		var base:Int = Lua.gettop(l);
		var args:Array<Dynamic> = [];
		for (i in 1...base + 1) args.push(Convert.fromLua(l, i));
		var ret:Dynamic = null;
		try {
			ret = Reflect.callMethod(null, fn, args);
		} catch (e:Dynamic) {
			trace('[lua callback error] ' + e);
		}
		var top:Int = Lua.gettop(l);
		if (ret == null) {
			var extra:Int = top - base;
			if (extra > 0) return 1;
			// Always return one value so Lua sees nil instead of "no value".
			Lua.pushnil(l);
			return 1;
		}
		Convert.toLua(l, ret);
		return 1;
	}
}
#end
