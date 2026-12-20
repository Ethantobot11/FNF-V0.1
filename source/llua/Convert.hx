package llua;

#if LUA_ALLOWED
import llua.Lua.State;

class Convert {
	public static function toLua(l:State, v:Dynamic):Int {
		if (v == null) {
			Lua.pushnil(l);
			return 1;
		}
		// A Class value has no Lua representation; matching it against the
		// TClass(...) patterns below can crash hxcpp's dynamic_cast.
		switch (Type.typeof(v)) {
			case TClass(c) if ((c : Dynamic) == (Class : Dynamic)):
				Lua.pushnil(l);
				return 1;
			default:
		}
		switch (Type.typeof(v)) {
			case TBool:
				Lua.pushboolean(l, v == true ? 1 : 0);
			case TInt:
				Lua.pushinteger(l, cast(v, Int));
			case TFloat:
				Lua.pushnumber(l, cast(v, Float));
			case TClass(String):
				Lua.pushstring(l, cast(v, String));
			case TClass(Array):
				var arr:Array<Dynamic> = cast v;
				Lua.createtable(l, arr.length, 0);
				for (i in 0...arr.length) {
					Lua.pushinteger(l, i + 1);
					toLua(l, arr[i]);
					Lua.rawset(l, -3);
				}
				return 1;
			case TClass(haxe.ds.StringMap) | TClass(haxe.ds.IntMap) | TClass(haxe.ds.ObjectMap):
				var map:Dynamic = v;
				Lua.createtable(l, 0, 0);
				var keys:Iterator<Dynamic> = map.keys();
				for (k in keys) {
					toLua(l, k);
					toLua(l, map.get(k));
					Lua.rawset(l, -3);
				}
				return 1;
			case TObject:
				Lua.createtable(l, 0, 0);
				for (field in Reflect.fields(v)) {
					Lua.pushstring(l, field);
					toLua(l, Reflect.field(v, field));
					Lua.rawset(l, -3);
				}
				return 1;
			default:
				Lua.pushnil(l);
		}
		return 1;
	}

	public static function fromLua(l:State, index:Int):Dynamic {
		return switch (Lua.type(l, index)) {
			case Lua.LUA_TNIL, Lua.LUA_TNONE:
				null;
			case Lua.LUA_TBOOLEAN:
				Lua.toboolean(l, index) != 0;
			case Lua.LUA_TNUMBER:
				var f:Float = Lua.tonumber(l, index);
				if (Math.isFinite(f) && Math.floor(f) == f && Math.abs(f) <= 2147483647) Std.int(f) else f;
			case Lua.LUA_TSTRING:
				Lua.tostring(l, index);
			case Lua.LUA_TTABLE:
				fromTable(l, index);
			default:
				null;
		}
	}

	static function fromTable(l:State, index:Int):Dynamic {
		var abs:Int = Lua.absoluteIndex(l, index);
		Lua.pushvalue(l, abs);
		var tableIndex:Int = Lua.gettop(l);
		var keys:Array<Dynamic> = [];
		var values:Array<Dynamic> = [];
		Lua.pushnil(l);
		while (Lua.next(l, tableIndex) != 0) {
			var val:Dynamic = fromLua(l, -1);
			var key:Dynamic = fromLua(l, -2);
			keys.push(key);
			values.push(val);
			Lua.pop(l, 1);
		}
		Lua.pop(l, 1);
		var isArray:Bool = true;
		var maxIndex:Int = 0;
		for (k in keys) {
			if (!Std.isOfType(k, Int) || cast(k, Int) < 1) {
				isArray = false;
				break;
			}
			if (cast(k, Int) > maxIndex) maxIndex = cast(k, Int);
		}
		if (isArray && maxIndex == keys.length) {
			var out:Array<Dynamic> = [];
			out.resize(maxIndex + 1);
			for (i in 0...keys.length) out[cast(keys[i], Int)] = values[i];
			var arranged:Array<Dynamic> = [];
			for (i in 1...out.length) arranged.push(out[i]);
			if (arranged.length == 0) arranged.resize(0);
			return arranged;
		}
		var obj:Dynamic = {};
		for (i in 0...keys.length) {
			var keyName:String = Std.string(keys[i]);
			Reflect.setField(obj, keyName, values[i]);
		}
		return obj;
	}
}
#end
