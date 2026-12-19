package;

#if LUA_ALLOWED
import llua.Lua;
import citro.CitroG;
import citro.object.CitroSprite;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import sys.io.File;

using StringTools;

/**
 * Lua scripting, modelled on Psych Engine 0.6.3's FunkinLua (a smaller subset, adapted to the 3DS: 400x240 top screen).
 *
 * Scripts are loaded by PlayState from: scripts/*.lua, data/<song>/*.lua, stages/<stage>.lua, custom_events/<Event>.lua
 * (mods first, then the base game). Only the base, string, math and table libraries are available.
 *
 * Callbacks that are called: onCreate, onCreatePost, onUpdate(elapsed), onUpdatePost(elapsed), onBeatHit, onStepHit,
 * onEvent(name, v1, v2), goodNoteHit(id, data, type, sustain), opponentNoteHit(id, data, type, sustain),
 * noteMiss(id, data, type, sustain), onSongStart, onEndSong, onGameOver, onTimerCompleted(tag, loops, loopsLeft),
 * onTweenCompleted(tag).
 *
 * Functions: debugPrint, getProperty, setProperty, getRandomInt, getRandomFloat, playSound, triggerEvent,
 * characterPlayAnim, keyJustPressed, getSongPosition, cameraSetTarget, makeLuaSprite, makeGraphic, scaleObject,
 * addLuaSprite, removeLuaSprite, doTweenX / doTweenY / doTweenAlpha, runTimer, endSong, close.
 */
class FunkinLua {
	public static inline var Function_Stop:String = '##PSYCHLUA_FUNCTIONSTOP';
	public static inline var Function_Continue:String = '##PSYCHLUA_FUNCTIONCONTINUE';

	/** Script that is currently running (the C callbacks have no other way to know). */
	static var current:FunkinLua = null;
	static var callbacks:Map<String, Array<Dynamic>->Dynamic> = null;

	public var lua:State;
	public var scriptName:String;
	public var closed:Bool = false;
	var sprites:Map<String, CitroSprite> = new Map();

	public function new(path:String) {
		scriptName = path;
		if (callbacks == null) initCallbacks();

		lua = Lua.newstate();
		if (lua == null) {
			trace('[lua ' + path + '] could not create Lua state');
			closed = true;
			return;
		}
		Lua.openSafeLibs(lua);

		for (name in callbacks.keys()) registerCallback(lua, name);

		var ps = PlayState.instance;
		setVar('Function_Stop', Function_Stop);
		setVar('Function_Continue', Function_Continue);
		setVar('luaScriptName', path);
		setVar('screenWidth', 400);
		setVar('screenHeight', 240);
		setVar('isStoryMode', false);
		setVar('songName', PlayState.SONG.songNameLower);
		setVar('bpm', PlayState.SONG.bpm);
		setVar('crochet', ps != null ? ps.crochet : 0);
		setVar('stepCrochet', ps != null ? ps.crochet / 4 : 0);
		setVar('scrollSpeed', ps != null ? ps.songSpeed : 1);
		setVar('botPlay', ps != null ? ps.botplay : false);
		setVar('downscroll', ClientPrefs.data.downScroll);
		setVar('middlescroll', ClientPrefs.data.middleScroll);

		final prev:FunkinLua = current;
		current = this;
		try {
			final status:Int = Lua.loadstring(lua, File.getContent(path));
			if (status != 0 || Lua.pcall(lua, 0, 0, 0) != 0) {
				trace('[lua ' + path + '] ' + Lua.tostring(lua, -1));
				close();
			} else if (closed) {
				close();
			}
		} catch (e:Dynamic) {
			trace('[lua ' + path + '] could not load: ' + e);
			close();
		}
		current = prev;
	}

	public function close():Void {
		if (closed) return;
		closed = true;
		for (spr in sprites) {
			spr.visible = false;
			spr.destroy();
		}
		sprites = new Map();
		if (lua != null) Lua.close(lua);
		lua = null;
	}

	// ---------------------------------------------------------------- calling Lua

	public function setVar(name:String, value:Dynamic):Void {
		if (closed || lua == null) return;
		toLua(lua, value);
		Lua.setglobal(lua, name);
	}

	public function call(func:String, ?args:Array<Dynamic>):Dynamic {
		if (closed || lua == null) return Function_Continue;
		Lua.getglobal(lua, func);
		if (Lua.type(lua, -1) != 6) { // LUA_TFUNCTION
			Lua.pop(lua, 1);
			return Function_Continue;
		}
		if (args == null) args = [];
		final prev:FunkinLua = current;
		current = this;
		for (a in args) toLua(lua, a);
		if (Lua.pcall(lua, args.length, 1, 0) != 0) {
			trace('[lua ' + scriptName + '] ' + Lua.tostring(lua, -1));
			Lua.pop(lua, 1);
			current = prev;
			return Function_Continue;
		}
		final r:Dynamic = fromLua(lua, -1);
		Lua.pop(lua, 1);
		if (closed) close(); // the script called the Lua close() function
		current = prev;
		return r == null ? Function_Continue : r;
	}

	static function toLua(l:State, v:Dynamic):Void {
		switch (Type.typeof(v)) {
			case TBool: Lua.pushboolean(l, v == true ? 1 : 0);
			case TInt, TFloat: Lua.pushnumber(l, v);
			case TClass(String): Lua.pushstring(l, cast(v, String));
			default: Lua.pushnil(l);
		}
	}

	static function fromLua(l:State, i:Int):Dynamic {
		return switch (Lua.type(l, i)) {
			case 1: Lua.toboolean(l, i) != 0;
			case 3: Lua.tonumber(l, i);
			case 4: Lua.tostring(l, i);
			default: null;
		}
	}

	// ---------------------------------------------------------------- Haxe functions Lua can call

	static function registerCallback(l:State, name:String):Void {
		Lua.pushstring(l, name);
		Lua.pushcclosure(l, cpp.Function.fromStaticFunction(callbackHandler), 1);
		Lua.setglobal(l, name);
	}

	@:keep
	static function callbackHandler(l:State):Int {
		final name:String = Lua.tostring(l, Lua.upvalueIndex1());
		final fn = callbacks.get(name);
		if (fn == null) return 0;
		final args:Array<Dynamic> = [];
		final n:Int = Lua.gettop(l);
		for (i in 1...n + 1) args.push(fromLua(l, i));
		var ret:Dynamic = null;
		try {
			ret = fn(args);
		} catch (e:Dynamic) {
			trace('[lua] ' + name + ' failed: ' + e);
		}
		if (ret == null) return 0;
		toLua(l, ret);
		return 1;
	}

	static function alias(name:String):String {
		return switch (name) {
			case 'camGame': 'cam';
			case 'boyfriendGroup': 'boyfriend';
			case 'dadGroup': 'dad';
			case 'gfGroup': 'gf';
			default: name;
		}
	}

	/** Walks "boyfriend.x", "camGame.zoom", "mySprite.alpha" ... and returns the object that holds the last field. */
	function owner(path:String):{obj:Dynamic, field:String} {
		final parts:Array<String> = path.split('.');
		var obj:Dynamic = null;
		var i:Int = 0;
		if (parts.length > 1 && sprites.exists(parts[0])) {
			obj = sprites.get(parts[0]);
			i = 1;
		} else {
			obj = PlayState.instance;
		}
		while (i < parts.length - 1 && obj != null) {
			obj = Reflect.getProperty(obj, alias(parts[i]));
			i++;
		}
		return {obj: obj, field: alias(parts[parts.length - 1])};
	}

	/** A sprite tag, or any object reachable from PlayState. */
	function object(path:String):Dynamic {
		if (sprites.exists(path)) return sprites.get(path);
		final o = owner(path);
		return o.obj != null ? Reflect.getProperty(o.obj, o.field) : null;
	}

	static function charOf(name:String):Character {
		final ps = PlayState.instance;
		return switch (name.toLowerCase()) {
			case 'dad', 'opponent': ps.dad;
			case 'gf', 'girlfriend': ps.gf;
			default: ps.boyfriend;
		}
	}

	static function num(v:Dynamic, def:Float):Float {
		if (v == null) return def;
		final f:Float = Std.parseFloat(Std.string(v));
		return Math.isNaN(f) ? def : f;
	}

	static function initCallbacks():Void {
		callbacks = new Map();

		callbacks.set('debugPrint', function(a) {
			trace('[lua] ' + [for (x in a) Std.string(x)].join(' '));
			return null;
		});
		callbacks.set('getProperty', function(a) {
			final o = current.owner(Std.string(a[0]));
			return o.obj != null ? Reflect.getProperty(o.obj, o.field) : null;
		});
		callbacks.set('setProperty', function(a) {
			final o = current.owner(Std.string(a[0]));
			if (o.obj != null) Reflect.setProperty(o.obj, o.field, a[1]);
			return null;
		});
		callbacks.set('getRandomInt', function(a) {
			final mn:Int = Std.int(num(a[0], 0));
			final mx:Int = Std.int(num(a[1], 2147483646));
			return mn + Std.random(mx - mn + 1);
		});
		callbacks.set('getRandomFloat', function(a) {
			final mn:Float = num(a[0], 0);
			final mx:Float = num(a[1], 1);
			return mn + Math.random() * (mx - mn);
		});
		callbacks.set('playSound', function(a) {
			CitroG.sound.play(Paths.sound(Std.string(a[0])), num(a[1], 1.0));
			return null;
		});
		callbacks.set('triggerEvent', function(a) {
			PlayState.instance.triggerEvent(Std.string(a[0]), a[1] == null ? '' : Std.string(a[1]), a[2] == null ? '' : Std.string(a[2]));
			return null;
		});
		callbacks.set('characterPlayAnim', function(a) {
			final c = charOf(Std.string(a[0]));
			if (c != null) c.playAnim(Std.string(a[1]), a[2] == true);
			return null;
		});
		callbacks.set('keyJustPressed', function(a) {
			final ps = PlayState.instance;
			return switch (Std.string(a[0]).toLowerCase()) {
				case 'left': ps.controls.NOTE_LEFT_P;
				case 'down': ps.controls.NOTE_DOWN_P;
				case 'up': ps.controls.NOTE_UP_P;
				case 'right': ps.controls.NOTE_RIGHT_P;
				case 'accept': HID.keyPressed(HIDKey.A);
				case 'back': HID.keyPressed(HIDKey.B);
				default: false;
			}
		});
		callbacks.set('getSongPosition', function(a) return PlayState.instance.songPosition);
		callbacks.set('cameraSetTarget', function(a) {
			final t:String = Std.string(a[0]).toLowerCase();
			PlayState.instance.moveCamera(t == 'dad' || t == 'opponent');
			return null;
		});
		callbacks.set('endSong', function(a) {
			PlayState.instance.songPosition = PlayState.instance.songLength;
			return null;
		});
		callbacks.set('close', function(a) {
			current.closed = true; // really closed by PlayState after this call returns
			return null;
		});

		// ---- sprites
		callbacks.set('makeLuaSprite', function(a) {
			final spr:CitroSprite = new CitroSprite(num(a[2], 0), num(a[3], 0));
			spr.bottom = false;
			final image:String = a[1] == null ? '' : Std.string(a[1]);
			if (image != '') spr.loadGraphic(Paths.image(image));
			else spr.makeGraphic(1, 1, 0xFFFFFFFF);
			spr.visible = false; // hidden until addLuaSprite
			current.sprites.set(Std.string(a[0]), spr);
			return null;
		});
		callbacks.set('makeGraphic', function(a) {
			final spr = current.sprites.get(Std.string(a[0]));
			if (spr == null) return null;
			final hex:Null<Int> = Std.parseInt('0xFF' + (a[3] == null ? 'FFFFFF' : Std.string(a[3])));
			spr.makeGraphic(num(a[1], 1), num(a[2], 1), hex == null ? 0xFFFFFFFF : hex);
			return null;
		});
		callbacks.set('scaleObject', function(a) {
			final spr = current.sprites.get(Std.string(a[0]));
			if (spr != null) spr.scale.set(num(a[1], 1), num(a[2], num(a[1], 1)));
			return null;
		});
		callbacks.set('addLuaSprite', function(a) {
			final spr = current.sprites.get(Std.string(a[0]));
			if (spr == null) return null;
			spr.visible = true;
			// front = in front of the characters, otherwise behind everything.
			if (a[1] == true) PlayState.instance.cam.add(spr);
			else PlayState.instance.cam.insert(0, spr);
			return null;
		});
		callbacks.set('removeLuaSprite', function(a) {
			final tag:String = Std.string(a[0]);
			final spr = current.sprites.get(tag);
			if (spr == null) return null;
			spr.visible = false;
			PlayState.instance.cam.members.remove(spr);
			if (a[1] != false) spr.destroy();
			current.sprites.remove(tag);
			return null;
		});

		// ---- tweens and timers
		callbacks.set('doTweenX', function(a) return tween(a, 'x'));
		callbacks.set('doTweenY', function(a) return tween(a, 'y'));
		callbacks.set('doTweenAlpha', function(a) return tween(a, 'alpha'));
		callbacks.set('runTimer', function(a) {
			final self:FunkinLua = current;
			final tag:String = Std.string(a[0]);
			final loops:Int = Std.int(Math.max(1, num(a[2], 1)));
			var done:Int = 0;
			CitroTimer.start(num(a[1], 1), function() {
				done++;
				self.call('onTimerCompleted', [tag, loops, loops - done]);
			}, loops);
			return null;
		});
	}

	// doTweenX(tag, objectName, value, duration, ease)  (ease is ignored: CitroTween default easing)
	static function tween(a:Array<Dynamic>, field:String):Dynamic {
		final self:FunkinLua = current;
		final tag:String = Std.string(a[0]);
		final obj:Dynamic = self.object(Std.string(a[1]));
		if (obj == null) return null;
		final props:Dynamic = {};
		Reflect.setField(props, field, num(a[2], 0));
		CitroTween.tweenObject(obj, props, num(a[3], 1), {
			onComplete: function() self.call('onTweenCompleted', [tag])
		});
		return null;
	}
}
#end
