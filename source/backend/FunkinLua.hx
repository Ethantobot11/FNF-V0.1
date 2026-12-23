package backend;

#if LUA_ALLOWED
import llua.Lua;
import llua.LuaL;
import llua.Convert;
import llua.Lua_helper;
import citro.CitroG;
import citro.object.CitroObject;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;
import citro.object.CitroText;
import citro.object.CitroCamera;
import citro.backend.CitroTween;
import citro.backend.CitroTimer;
import citro.backend.CitroSound;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import sys.FileSystem;
import sys.io.File;

using StringTools;


class FunkinLua {
	public static inline var Function_Stop:String = '##PSYCHLUA_FUNCTIONSTOP';
	public static inline var Function_Continue:String = '##PSYCHLUA_FUNCTIONCONTINUE';
	public static inline var Function_StopLua:String = '##PSYCHLUA_FUNCTIONSTOPLUA';

	/** Lua scripts keep working in Psych's 1280x720 space; the port scales values at the boundary. */
	public static inline var VS:Float = StageData.SCALE;
	public static inline function vs(v:Float):Float return v * VS;
	public static inline function uvs(v:Float):Float return v / VS;

	static function coordinateScale(path:String, root:Dynamic):Float {
		return VS;
	}

	public var lua:State = null;
	public var scriptName:String = '';
	public var closed:Bool = false;

	var sprites:Map<String, CitroObject> = new Map();
	var texts:Map<String, ModchartText> = new Map();
	var spriteCam:Map<String, String> = new Map();
	var textCam:Map<String, String> = new Map();
	var spriteAdded:Map<String, Bool> = new Map();
	var sounds:Map<String, CitroSound> = new Map();
	var tweenTargets:Map<String, Dynamic> = new Map();
	var timerCancelled:Map<String, Bool> = new Map();
	var lastSet:Map<String, Dynamic> = new Map();
	var loggedErrors:Int = 0;

	public function new(script:String) {
		lua = LuaL.newstate();
		if (lua == null) {
			trace('[lua] could not create state for $script');
			closed = true;
			return;
		}
		LuaL.openlibs(lua);
		Lua.init_callbacks(lua);

		scriptName = script;
		registerCallbacks();

		var ps = PlayState.instance;
		var song = PlayState.SONG;

		set('Function_Stop', Function_Stop);
		set('Function_StopLua', Function_StopLua);
		set('Function_Continue', Function_Continue);
		set('luaDebugMode', false);
		set('luaDeprecatedWarnings', true);
		set('inChartEditor', false);
		set('scriptName', scriptName);

		set('curBpm', ps != null ? ps.bpm : 0);
		set('bpm', song != null ? song.bpm : 0);
		set('scrollSpeed', ps != null ? ps.songSpeed : 1);
		set('crochet', ps != null ? ps.crochet : 0);
		set('stepCrochet', ps != null ? ps.crochet / 4 : 0);
		set('songLength', ps != null ? ps.songLength : 0);
		set('songName', song != null ? song.songNameLower : '');
		set('songPath', song != null ? Paths.formatSong(song.songNameLower) : '');
		set('startedCountdown', false);
		set('curStage', song != null && song.stage != null ? song.stage : 'stage');
		set('defaultCamZoom', ps != null && ps.stageData != null ? ps.stageData.defaultZoom : 1);

		set('isStoryMode', false);
		set('difficulty', 0);
		set('difficultyName', 'Normal');
		set('difficultyPath', 'normal');
		set('weekRaw', 0);
		set('week', 1);
		set('seenCutscene', false);

		set('cameraX', ps != null && ps.cam != null ? ps.cam.x / VS : 0);
		set('cameraY', ps != null && ps.cam != null ? ps.cam.y / VS : 0);
		set('screenWidth', CitroG.WIDTH / VS);
		set('screenHeight', CitroG.HEIGHT / VS);

		set('curBeat', 0);
		set('curStep', 0);
		set('curDecBeat', 0);
		set('curDecStep', 0);

		set('score', ps != null ? ps.songScore : 0);
		set('misses', ps != null ? ps.songMisses : 0);
		set('hits', ps != null ? ps.songHits : 0);
		set('combo', ps != null ? ps.combo : 0);
		set('rating', ps != null ? ps.ratingPercent : 0);
		set('ratingName', ps != null ? ps.ratingName : '');
		set('ratingFC', ps != null ? ps.ratingFC : '');
		set('version', '3DS');

		set('inGameOver', false);
		set('mustHitSection', false);
		set('altAnim', false);
		set('gfSection', false);

		set('health', ps != null ? ps.health : 1);
		set('healthGainMult', ps != null ? ps.healthGain : 1);
		set('healthLossMult', ps != null ? ps.healthLoss : 1);
		set('playbackRate', ps != null ? ps.playbackRate : 1);
		set('instakillOnMiss', ps != null ? ps.instakill : false);
		set('botPlay', ps != null ? ps.botplay : false);
		set('practice', ps != null ? ps.practiceMode : false);

		for (i in 0...4) {
			var strum = ps != null && i < ps.strumLineNotes.length ? ps.strumLineNotes[i] : null;
			set('defaultOpponentStrumX' + i, strum != null ? strum.staticX / VS : 0);
			set('defaultOpponentStrumY' + i, strum != null ? strum.staticY / VS : 0);
			var pStrum = ps != null && i + 4 < ps.strumLineNotes.length ? ps.strumLineNotes[i + 4] : null;
			set('defaultPlayerStrumX' + i, pStrum != null ? pStrum.staticX / VS : 0);
			set('defaultPlayerStrumY' + i, pStrum != null ? pStrum.staticY / VS : 0);
		}

		set('defaultBoyfriendX', ps != null && ps.boyfriend != null ? ps.boyfriend.x / VS : 0);
		set('defaultBoyfriendY', ps != null && ps.boyfriend != null ? ps.boyfriend.y / VS : 0);
		set('defaultOpponentX', ps != null && ps.dad != null ? ps.dad.x / VS : 0);
		set('defaultOpponentY', ps != null && ps.dad != null ? ps.dad.y / VS : 0);
		set('defaultGirlfriendX', ps != null && ps.gf != null ? ps.gf.x / VS : 0);
		set('defaultGirlfriendY', ps != null && ps.gf != null ? ps.gf.y / VS : 0);

		set('boyfriendName', song != null ? song.player1 : 'bf');
		set('dadName', song != null ? song.player2 : 'dad');
		set('gfName', song != null ? song.gfVersion : 'gf');

		set('downscroll', ClientPrefs.data.downScroll);
		set('middlescroll', ClientPrefs.data.middleScroll);
		set('framerate', ClientPrefs.data.framerate);
		set('ghostTapping', ClientPrefs.data.ghostTapping);
		set('lowQuality', ClientPrefs.data.lowQuality);
		set('shadersEnabled', ClientPrefs.data.shaders);
		set('flashingLights', ClientPrefs.data.flashing);
		set('buildTarget', '3ds');

		var status:Int = LuaL.dofile(lua, script);
		if (status != Lua.LUA_OK) {
			trace('[lua $script] ' + Lua.tostring(lua, -1));
			close();
			return;
		}
	}

	public function close():Void {
		closed = true;
		for (spr in sprites) {
			if (PlayState.instance != null) {
				PlayState.instance.cam.members.remove(spr);
				PlayState.instance.members.remove(spr);
			}
			spr.visible = false;
			spr.destroy();
		}
		for (txt in texts) {
			if (PlayState.instance != null) PlayState.instance.members.remove(txt);
			txt.destroy();
		}
		for (snd in sounds) snd.stop();
		sprites = new Map();
		texts = new Map();
		sounds = new Map();
		tweenTargets = new Map();
		if (lua != null) {
			Lua.close(lua);
			lua = null;
		}
	}

	

	public function set(variable:String, data:Dynamic):Void {
		if (closed || lua == null) return;
		if (lastSet.exists(variable) && lastSet.get(variable) == data) return;
		lastSet.set(variable, data);
		Convert.toLua(lua, data);
		Lua.setglobal(lua, variable);
	}

	public function call(func:String, ?args:Array<Dynamic>):Dynamic {
		if (closed || lua == null) return Function_Continue;
		if (args == null) args = [];

		Lua.getglobal(lua, func);
		if (Lua.type(lua, -1) != Lua.LUA_TFUNCTION) {
			Lua.pop(lua, 1);
			return Function_Continue;
		}
		for (a in args) Convert.toLua(lua, a);
		var status:Int = Lua.pcall(lua, args.length, 1, 0);
		if (status != Lua.LUA_OK) {
			if (loggedErrors < 5) {
				loggedErrors++;
				trace('[lua ' + scriptName + '] ' + func + ': ' + Lua.tostring(lua, -1));
				if (loggedErrors == 5) trace('[lua ' + scriptName + '] further Lua errors suppressed.');
			}
			Lua.pop(lua, 1);
			return Function_Continue;
		}
		var result:Dynamic = Convert.fromLua(lua, -1);
		Lua.pop(lua, 1);
		return result == null ? Function_Continue : result;
	}

	function luaTrace(text:String, ignoreCheck:Bool = false, deprecated:Bool = false):Void {
		if (lua == null) return;
		Lua.getglobal(lua, 'luaDebugMode');
		var debug:Bool = Lua.toboolean(lua, -1) != 0;
		Lua.pop(lua, 1);
		if (!ignoreCheck && !debug) return;
		if (deprecated) {
			Lua.getglobal(lua, 'luaDeprecatedWarnings');
			var warn:Bool = Lua.toboolean(lua, -1) != 0;
			Lua.pop(lua, 1);
			if (!warn) return;
		}
		trace('[lua] ' + text);
	}

	function unsupported(name:String):Dynamic {
		luaTrace(name + ' is not supported on 3DS.');
		return null;
	}

	

	static inline function str(v:Dynamic):String {
		return v == null ? '' : Std.string(v);
	}

	static function num(v:Dynamic, def:Float):Float {
		if (v == null) return def;
		var f:Float = Std.parseFloat(Std.string(v));
		return Math.isNaN(f) ? def : f;
	}

	static inline function intVal(v:Dynamic, def:Int):Int {
		return Std.int(num(v, def));
	}

	static function boolVal(v:Dynamic, def:Bool):Bool {
		if (v == null) return def;
		if (Std.isOfType(v, Bool)) return cast v;
		var s:String = Std.string(v).toLowerCase();
		return s == 'true' || s == '1';
	}

	static function isMapLike(obj:Dynamic):Bool {
		return Std.isOfType(obj, haxe.ds.StringMap) || Std.isOfType(obj, haxe.ds.IntMap)
			|| Std.isOfType(obj, haxe.ds.ObjectMap) || Std.isOfType(obj, haxe.ds.EnumValueMap);
	}

	static function isClassVal(v:Dynamic):Bool {
		if (v == null) return false;
		return switch (Type.typeof(v)) {
			case TClass(c): (c : Dynamic) == (Class : Dynamic);
			default: false;
		}
	}

	static function getFieldSafe(obj:Dynamic, field:String):Dynamic {
		if (obj == null) return null;
		// Std.isOfType on a Class value crashes hxcpp's dynamic_cast, so
		// resolve static fields before any isOfType check.
		switch (Type.typeof(obj)) {
			case TClass(c) if ((c : Dynamic) == (Class : Dynamic)):
				return try Reflect.field(obj, field) catch (e:Dynamic) null;
			default:
		}
		if (Std.isOfType(obj, Array)) {
			var arr:Array<Dynamic> = cast obj;
			if (field == 'length') return arr.length;
			var idx:Null<Int> = Std.parseInt(field);
			if (idx != null && idx >= 0 && idx < arr.length) return arr[idx];
			return null;
		}
		if (Std.isOfType(obj, String)) {
			var s:String = cast obj;
			if (field == 'length') return s.length;
			return null;
		}
		if (isMapLike(obj)) {
			var map:Map<Dynamic, Dynamic> = cast obj;
			return map.get(field);
		}
		try {
			return Reflect.getProperty(obj, field);
		} catch (e:Dynamic) {
			return null;
		}
	}

	static function setFieldSafe(obj:Dynamic, field:String, value:Dynamic):Bool {
		if (obj == null) return false;
		switch (Type.typeof(obj)) {
			case TClass(c) if ((c : Dynamic) == (Class : Dynamic)):
				try {
					Reflect.setField(obj, field, value);
					return true;
				} catch (e:Dynamic) return false;
			default:
		}
		if (Std.isOfType(obj, Array)) {
			var arr:Array<Dynamic> = cast obj;
			var idx:Null<Int> = Std.parseInt(field);
			if (idx != null) {
				if (idx >= arr.length) arr.resize(idx + 1);
				arr[idx] = value;
				return true;
			}
			return false;
		}
		if (isMapLike(obj)) {
			var map:Map<Dynamic, Dynamic> = cast obj;
			map.set(field, value);
			return true;
		}
		try {
			Reflect.setProperty(obj, field, value);
			return true;
		} catch (e:Dynamic) {
			return false;
		}
	}

	static function getOne(obj:Dynamic, part:String):Dynamic {
		if (obj == null) return null;
		var bracket:Int = part.indexOf('[');
		var name:String = bracket == -1 ? part : part.substr(0, bracket);
		var cur:Dynamic = name.length == 0 ? obj : getFieldSafe(obj, name);
		if (bracket != -1) {
			var rest:String = part.substr(bracket);
			while (rest.length > 0 && rest.charAt(0) == '[') {
				var end:Int = rest.indexOf(']');
				if (end == -1) break;
				cur = getFieldSafe(cur, rest.substr(1, end - 1).trim());
				rest = rest.substr(end + 1);
			}
		}
		return cur;
	}

	static function alias(name:String):String {
		return switch (name) {
			case 'camGame', 'camera': 'cam';
			case 'boyfriendGroup': 'boyfriend';
			case 'dadGroup': 'dad';
			case 'gfGroup': 'gf';
			case 'healthBar': 'healthBarBf';
			case 'healthBarBG': 'healthBarBg';
			default: name;
		}
	}

	static var pathCache:Map<String, Array<String>> = new Map();

	static function splitPath(variable:String):Array<String> {
		var cached:Array<String> = pathCache.get(variable);
		if (cached != null) return cached;
		var parts:Array<String> = variable.split('.');
		parts[0] = alias(parts[0]);
		pathCache.set(variable, parts);
		return parts;
	}

	static function getVarInArray(base:Dynamic, variable:String):Dynamic {
		if (base == null || variable == null) return null;
		var parts:Array<String> = splitPath(variable);
		var cur:Dynamic = base;
		for (part in parts) {
			cur = getOne(cur, part);
			if (cur == null) return null;
		}
		return cur;
	}

	function resolveRoot(name:String):Dynamic {
		if (sprites.exists(name)) return sprites.get(name);
		if (texts.exists(name)) return texts.get(name);
		var o:Dynamic = getVarInArray(getInstance(), name);
		if (o == null && PlayState.instance != null) o = getVarInArray(PlayState.instance.cam, name);
		return o;
	}

	function getObject(name:String):Dynamic {
		if (name == null) return null;
		if (sprites.exists(name)) return sprites.get(name);
		if (texts.exists(name)) return texts.get(name);
		var parts:Array<String> = splitPath(name);
		var cur:Dynamic = resolveRoot(parts[0]);
		if (cur != null) {
			var i:Int = 1;
			while (i < parts.length) {
				cur = getOne(cur, parts[i]);
				if (cur == null) return null;
				i++;
			}
			return isClassVal(cur) ? null : cur;
		}
		if (parts.length == 1) {
			Lua.getglobal(lua, parts[0]);
			var o:Dynamic = Convert.fromLua(lua, -1);
			Lua.pop(lua, 1);
			return isClassVal(o) ? null : o;
		}
		return null;
	}

	static function lastField(path:String):String {
		var idx:Int = path.lastIndexOf('.');
		return idx == -1 ? path : path.substr(idx + 1);
	}

	static function isXY(field:String):Bool {
		var f:String = field.toLowerCase();
		return f == 'x' || f == 'y';
	}

	static function isRawPath(path:String):Bool {
		var p:String = path.toLowerCase();
		// Scale/offset/scroll values are not world positions: they must not be
		// multiplied by the 1280x720 -> 400x240 factor.
		return p.indexOf('scalemode') != -1
			|| p.indexOf('.scale.') != -1
			|| p.indexOf('.offset.') != -1
			|| p.indexOf('.scroll.') != -1;
	}

	/** Lua often hands us numeric strings ("0.35"); make them match the target field type. */
	static function coerceForField(holder:Dynamic, field:String, value:Dynamic):Dynamic {
		if (holder == null || isClassVal(value)) return value;
		var cur:Dynamic = getFieldSafe(holder, field);
		if (isClassVal(cur)) return value;
		if (Std.isOfType(cur, Float)) {
			if (Std.isOfType(value, Int)) return (cast value : Float);
			if (Std.isOfType(value, String)) {
				var f:Float = Std.parseFloat(str(value));
				return Math.isNaN(f) ? value : f;
			}
			return value;
		}
		if (!Std.isOfType(value, String)) return value;
		if (Std.isOfType(cur, Int)) {
			var i:Null<Int> = Std.parseInt(str(value));
			return i == null ? value : i;
		}
		if (Std.isOfType(cur, Bool)) return boolVal(value, false);
		return value;
	}

	static function convertGet(path:String, root:Dynamic, value:Dynamic):Dynamic {
		if (root == null || value == null || isClassVal(value) || isRawPath(path) || !(Std.isOfType(value, Int) || Std.isOfType(value, Float))) return value;
		var field:String = lastField(path);
		var s:Float = coordinateScale(path, root);
		if (isXY(field)) return num(value, 0) / s;
		if (!isClassVal(root) && Std.isOfType(root, CitroText)) {
			var txt:CitroText = cast root;
			if (field == 'width') return (txt.fieldWidth > 0 ? txt.fieldWidth : num(value, 0)) / s;
			if (field == 'height') return num(value, 0) / s;
		}
		return value;
	}

	static function convertSet(path:String, root:Dynamic, holder:Dynamic, field:String, value:Dynamic):Dynamic {
		if (value == null || isClassVal(value) || isRawPath(path) || !(Std.isOfType(value, Int) || Std.isOfType(value, Float))) return value;
		var s:Float = coordinateScale(path, root);
		if (isXY(field)) return num(value, 0) * s;
		if (!isClassVal(holder) && Std.isOfType(holder, CitroText) && (field == 'width' || field == 'height')) return num(value, 0) * s;
		return value;
	}

	function classObject(classVar:String):Dynamic {
		switch (classVar.toLowerCase()) {
			case 'flixel.flxg', 'flxg':
				var cam:Dynamic = PlayState.instance != null ? PlayState.instance.cam : null;
				return {
					width: CitroG.WIDTH / VS,
					height: CitroG.HEIGHT / VS,
					scaleMode: {scale: {x: 1.0, y: 1.0}},
					sound: {music: {pitch: 1.0}},
					camera: cam,
					camGame: cam
				};
			case 'states.playstate', 'playstate':
				return PlayState.instance != null ? PlayState.instance : PlayState;
			default:
				var cl:Class<Dynamic> = Type.resolveClass(classVar);
				if (cl == null) cl = Type.resolveClass(classVar.split('.').pop());
				return cl;
		}
	}

	function getLuaProperty(path:String):Dynamic {
		var parts:Array<String> = splitPath(path);
		var cur:Dynamic = resolveRoot(parts[0]);
		if (cur == null) {
			if (parts.length != 1) return null;
			Lua.getglobal(lua, parts[0]);
			var o:Dynamic = Convert.fromLua(lua, -1);
			Lua.pop(lua, 1);
			return convertGet(path, null, o);
		}
		var root:Dynamic = cur;
		var i:Int = 1;
		while (i < parts.length) {
			cur = getOne(cur, parts[i]);
			if (cur == null) return null;
			i++;
		}
		if (isClassVal(cur)) return null;
		return convertGet(path, root, cur);
	}

	function setObjectProperty(path:String, value:Dynamic):Bool {
		if (path == null) return false;
		var parts:Array<String> = splitPath(path);
		if (parts.length == 1) {
			var tag:String = parts[0];
			if (sprites.exists(tag)) return setFieldSafe(sprites.get(tag), 'x', convertSet(path, sprites.get(tag), sprites.get(tag), 'x', coerceForField(sprites.get(tag), 'x', value)));
			if (texts.exists(tag)) return setFieldSafe(texts.get(tag), 'x', convertSet(path, texts.get(tag), texts.get(tag), 'x', coerceForField(texts.get(tag), 'x', value)));
			var target:Dynamic = getInstance();
			if (target != null && Reflect.hasField(target, tag)) return setFieldSafe(target, tag, coerceForField(target, tag, value));
			Convert.toLua(lua, value);
			Lua.setglobal(lua, path);
			return true;
		}
		var root:Dynamic = resolveRoot(parts[0]);
		if (root != null) {
			var holder:Dynamic = root;
			var i:Int = 1;
			while (i < parts.length - 1) {
				holder = getOne(holder, parts[i]);
				if (holder == null) return false;
				i++;
			}
			var field:String = parts[parts.length - 1];
			if (!isClassVal(holder)) {
				if (Std.isOfType(holder, CitroText) && field == 'width') {
					(cast holder:CitroText).fieldWidth = vs(num(value, 0));
					return true;
				}
				if (Std.isOfType(holder, CitroSprite) && field == 'frame') {
					(cast holder:CitroSprite).frame = intVal(value, 0);
					return true;
				}
				if (Std.isOfType(holder, PlayState.CamFollowPoint) && (field == 'x' || field == 'y')) {
					var cf:PlayState.CamFollowPoint = cast holder;
					var v:Float = num(value, 0) * coordinateScale(path, root);
					if (field == 'x') cf.x = v; else cf.y = v;
					return true;
				}
			}
			return setFieldSafe(holder, field, convertSet(path, root, holder, field, coerceForField(holder, field, value)));
		}
		var idx:Int = path.lastIndexOf('.');
		var obj:Dynamic = getVarInArray(getInstance(), path.substr(0, idx));
		if (obj == null && PlayState.instance != null) obj = getVarInArray(PlayState.instance.cam, path.substr(0, idx));
		var field:String = path.substr(idx + 1);
		return setFieldSafe(obj, field, convertSet(path, obj, obj, field, coerceForField(obj, field, value)));
	}

	public static function getInstance():Dynamic {
		if (PlayState.instance == null) return null;
		if (PlayState.instance.isDead && GameOverSubstate.instance != null) return GameOverSubstate.instance;
		return PlayState.instance;
	}

	static function charOf(name:String):Character {
		var ps = PlayState.instance;
		if (ps == null) return null;
		return switch (str(name).toLowerCase()) {
			case 'dad', 'opponent': ps.dad;
			case 'gf', 'girlfriend': ps.gf;
			default: ps.boyfriend;
		}
	}

	static function cameraFromString(cam:String):CitroCamera {
		return PlayState.instance != null ? PlayState.instance.cam : null;
	}

	static function strumAt(index:Int):Dynamic {
		var ps = PlayState.instance;
		if (ps == null || ps.strumLineNotes.length == 0) return null;
		var i:Int = index % ps.strumLineNotes.length;
		if (i < 0) i += ps.strumLineNotes.length;
		return ps.strumLineNotes[i];
	}

	static function midpoint(o:Dynamic, axis:String):Float {
		if (o == null) return 0;
		if (!isClassVal(o) && Std.isOfType(o, CitroCamera)) {
			var cam:CitroCamera = cast o;
			return (axis == 'x' ? cam.x + CitroG.WIDTH / 2 : cam.y + CitroG.HEIGHT / 2) / VS;
		}
		var pos:Float = num(Reflect.getProperty(o, axis), 0);
		var size:Float = num(getVarInArray(o, axis == 'x' ? 'width' : 'height'), 0);
		var sc:Float = num(getVarInArray(o, axis == 'x' ? 'scale.x' : 'scale.y'), 1);
		return (pos + size * sc / 2) / VS;
	}

	static function groupAt(group:Dynamic, index:Int):Dynamic {		if (group == null) return null;
		if (Std.isOfType(group, Array)) {
			var arr:Array<Dynamic> = cast group;
			return index >= 0 && index < arr.length ? arr[index] : null;
		}
		var members:Dynamic = Reflect.getProperty(group, 'members');
		if (members != null) {
			var arr:Array<Dynamic> = cast members;
			return index >= 0 && index < arr.length ? arr[index] : null;
		}
		return null;
	}

	static function hidKey(name:String):Dynamic {
		return switch (name.toLowerCase().trim()) {
			case 'a': HIDKey.A;
			case 'b': HIDKey.B;
			case 'x': HIDKey.X;
			case 'y': HIDKey.Y;
			case 'l', 'leftshoulder': HIDKey.L;
			case 'r', 'rightshoulder': HIDKey.R;
			case 'zl': HIDKey.ZL;
			case 'zr': HIDKey.ZR;
			case 'start': HIDKey.START;
			case 'select', 'back': HIDKey.SELECT;
			case 'up': HIDKey.DUP;
			case 'down': HIDKey.DDOWN;
			case 'left': HIDKey.DLEFT;
			case 'right': HIDKey.DRIGHT;
			default: null;
		}
	}

	static function colorFromHex(color:String):Int {
		var c:String = color == null ? 'FFFFFF' : color.trim();
		if (c.startsWith('#')) c = c.substr(1);
		if (c.startsWith('0x') || c.startsWith('0X')) c = c.substr(2);
		if (c.length == 0) return 0xFFFFFFFF;
		// Six-digit (or shorter) colors have no alpha; Psych treats them as opaque.
		if (c.length <= 6) c = 'FF' + c;
		while (c.length < 8) c = '0' + c;
		var v:Int = 0;
		for (i in 0...8) {
			var ch:String = c.charAt(i).toLowerCase();
			var code:Int = ch.charCodeAt(0);
			var d:Int = code >= 48 && code <= 57 ? code - 48 : (code >= 97 && code <= 102 ? code - 87 : -1);
			if (d < 0) return 0xFFFFFFFF;
			v = (v << 4) | d;
		}
		return v;
	}

	static function asColor(value:Int):CitroColor {
		return cast value;
	}

	function pushNil():Dynamic {
		if (lua != null) Lua.pushnil(lua);
		return null;
	}

	

	function registerCallbacks():Void {
		
		Lua_helper.add_callback(lua, "debugPrint", function(t1:Dynamic, t2:Dynamic, t3:Dynamic, t4:Dynamic, t5:Dynamic) {
			luaTrace(str(t1) + str(t2) + str(t3) + str(t4) + str(t5), true);
			return null;
		});
		Lua_helper.add_callback(lua, "luaTrace", function(text:Dynamic, ignoreCheck:Dynamic, deprecated:Dynamic) {
			luaTrace(str(text), boolVal(ignoreCheck, false), boolVal(deprecated, false));
			return null;
		});
		Lua_helper.add_callback(lua, "getRunningScripts", function() {
			var out:Array<String> = [];
			if (PlayState.instance != null) for (s in PlayState.instance.luaArray) out.push(s.scriptName);
			return out;
		});
		Lua_helper.add_callback(lua, "callOnLuas", function(funcName:Dynamic, args:Dynamic, ignoreStops:Dynamic, ignoreSelf:Dynamic, exclusions:Dynamic) {
			if (funcName == null) return null;
			var argArray:Array<Dynamic> = args == null ? [] : (Std.isOfType(args, Array) ? cast args : [args]);
			var excl:Array<String> = [];
			if (exclusions != null && Std.isOfType(exclusions, Array)) excl = cast exclusions;
			excl.push(scriptName);
			if (PlayState.instance != null) {
				for (s in PlayState.instance.luaArray) {
					if (excl.indexOf(s.scriptName) != -1) continue;
					s.call(str(funcName), argArray);
				}
			}
			return null;
		});
		Lua_helper.add_callback(lua, "callScript", function(luaFile:Dynamic, funcName:Dynamic, args:Dynamic) {
			var s = findScript(str(luaFile));
			var argArray:Array<Dynamic> = args == null ? [] : (Std.isOfType(args, Array) ? cast args : [args]);
			if (s != null && funcName != null) return s.call(str(funcName), argArray);
			return pushNil();
		});
		Lua_helper.add_callback(lua, "getGlobalFromScript", function(luaFile:Dynamic, global:Dynamic) {
			var s = findScript(str(luaFile));
			if (s == null || s.lua == null || global == null) return pushNil();
			Lua.getglobal(s.lua, str(global));
			var v:Dynamic = Convert.fromLua(s.lua, -1);
			Lua.pop(s.lua, 1);
			Convert.toLua(lua, v);
			return null;
		});
		Lua_helper.add_callback(lua, "setGlobalFromScript", function(luaFile:Dynamic, global:Dynamic, val:Dynamic) {
			var s = findScript(str(luaFile));
			if (s != null && global != null) s.set(str(global), val);
			return null;
		});
		Lua_helper.add_callback(lua, "isRunning", function(luaFile:Dynamic) {
			return findScript(str(luaFile)) != null;
		});
		Lua_helper.add_callback(lua, "addLuaScript", function(luaFile:Dynamic, ignoreAlreadyRunning:Dynamic) {
			var path:String = resolveScriptPath(str(luaFile));
			if (path == null) return null;
			if (!boolVal(ignoreAlreadyRunning, false) && findScript(str(luaFile)) != null) {
				luaTrace('addLuaScript: The script "$luaFile" is already running!');
				return null;
			}
			var s:FunkinLua = new FunkinLua(path);
			if (!s.closed && PlayState.instance != null) {
				PlayState.instance.luaArray.push(s);
				s.call('onCreate', []);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "removeLuaScript", function(luaFile:Dynamic) {
			var s = findScript(str(luaFile));
			if (s == this) {
				closed = true;
				return null;
			}
			if (s != null && PlayState.instance != null) {
				PlayState.instance.luaArray.remove(s);
				CitroTimer.start(0.05, function() s.close(), 1);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "runHaxeCode", function(code:Dynamic) {
			luaTrace('runHaxeCode: HScript is not supported on this platform!');
			return pushNil();
		});
		Lua_helper.add_callback(lua, "addHaxeLibrary", function(libName:Dynamic, libPackage:Dynamic) {
			return null;
		});

		
		Lua_helper.add_callback(lua, "loadSong", function(name:Dynamic, difficultyNum:Dynamic) {
			var songName:String = name == null || str(name).length < 1
				? (PlayState.SONG != null ? PlayState.SONG.songNameLower : 'tutorial') : str(name);
			if (PlayState.instance != null) {
				PlayState.instance.pendingLuaSong = songName;
				PlayState.instance.pendingLuaAction = 'loadsong';
			}
			return null;
		});
		Lua_helper.add_callback(lua, "startCountdown", function() {
			if (PlayState.instance != null) PlayState.instance.startCountdown();
			return true;
		});
		Lua_helper.add_callback(lua, "endSong", function() {
			if (PlayState.instance != null) PlayState.instance.songPosition = PlayState.instance.songLength;
			return true;
		});
		Lua_helper.add_callback(lua, "restartSong", function(skipTransition:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.pendingLuaAction = 'restart';
			return true;
		});
		Lua_helper.add_callback(lua, "exitSong", function(skipTransition:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.pendingLuaAction = 'exit';
			return true;
		});
		Lua_helper.add_callback(lua, "getSongPosition", function() {
			return PlayState.instance != null ? PlayState.instance.songPosition : 0;
		});

		
		Lua_helper.add_callback(lua, "getProperty", function(variable:Dynamic) {
			return getLuaProperty(str(variable));
		});
		Lua_helper.add_callback(lua, "setProperty", function(variable:Dynamic, value:Dynamic) {
			return setObjectProperty(str(variable), value);
		});
		Lua_helper.add_callback(lua, "getPropertyFromGroup", function(obj:Dynamic, index:Dynamic, variable:Dynamic) {
			var group:Dynamic = getObject(str(obj));
			var member:Dynamic = groupAt(group, intVal(index, 0));
			var path:String = str(variable);
			return member == null ? null : convertGet(path, member, getVarInArray(member, path));
		});
		Lua_helper.add_callback(lua, "setPropertyFromGroup", function(obj:Dynamic, index:Dynamic, variable:Dynamic, value:Dynamic) {
			var group:Dynamic = getObject(str(obj));
			var member:Dynamic = groupAt(group, intVal(index, 0));
			if (member == null) return false;
			var path:String = str(variable);
			var dot:Int = path.lastIndexOf('.');
			if (dot == -1) return setFieldSafe(member, path, convertSet(path, member, member, path, coerceForField(member, path, value)));
			var holder:Dynamic = getVarInArray(member, path.substr(0, dot));
			var field:String = path.substr(dot + 1);
			return setFieldSafe(holder, field, convertSet(path, member, holder, field, coerceForField(holder, field, value)));
		});
		Lua_helper.add_callback(lua, "removeFromGroup", function(obj:Dynamic, index:Dynamic, dontDestroy:Dynamic) {
			var group:Dynamic = getObject(str(obj));
			if (group == null) return null;
			var idx:Int = intVal(index, 0);
			if (Std.isOfType(group, Array)) {
				var arr:Array<Dynamic> = cast group;
				if (idx >= 0 && idx < arr.length) arr.splice(idx, 1);
				return null;
			}
			var members:Dynamic = Reflect.getProperty(group, 'members');
			if (members != null) {
				var arr:Array<Dynamic> = cast members;
				if (idx >= 0 && idx < arr.length) arr.splice(idx, 1);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "getPropertyFromClass", function(classVar:Dynamic, variable:Dynamic) {
			var cl:Dynamic = classObject(str(classVar));
			if (cl == null) return null;
			var path:String = str(variable);
			return convertGet(path, cl, getVarInArray(cl, path));
		});
		Lua_helper.add_callback(lua, "setPropertyFromClass", function(classVar:Dynamic, variable:Dynamic, value:Dynamic) {
			var cl:Dynamic = classObject(str(classVar));
			if (cl == null) return false;
			var path:String = str(variable);
			var dot:Int = path.lastIndexOf('.');
			if (dot == -1) return setFieldSafe(cl, path, convertSet(path, cl, cl, path, coerceForField(cl, path, value)));
			var holder:Dynamic = getVarInArray(cl, path.substr(0, dot));
			var field:String = path.substr(dot + 1);
			return setFieldSafe(holder, field, convertSet(path, cl, holder, field, coerceForField(holder, field, value)));
		});
		Lua_helper.add_callback(lua, "getObjectOrder", function(obj:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (o == null || isClassVal(o) || PlayState.instance == null) return -1;
			var idx:Int = PlayState.instance.cam.members.indexOf(cast o);
			if (idx != -1) return idx;
			return PlayState.instance.members.indexOf(cast o);
		});
		Lua_helper.add_callback(lua, "setObjectOrder", function(obj:Dynamic, position:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (o == null || isClassVal(o) || PlayState.instance == null) return null;
			var stateObj:CitroObject = cast o;
			var members:Array<CitroObject>;
			if (PlayState.instance.members.indexOf(stateObj) != -1) members = PlayState.instance.members;
			else if (PlayState.instance.cam.members.indexOf(stateObj) != -1) members = PlayState.instance.cam.members;
			else members = stateObj.bottom ? PlayState.instance.members : PlayState.instance.cam.members;
			PlayState.instance.cam.members.remove(stateObj);
			PlayState.instance.members.remove(stateObj);
			var pos:Int = intVal(position, 0);
			if (pos < 0) pos = 0;
			if (pos > members.length) pos = members.length;
			members.insert(pos, stateObj);
			return null;
		});

		
		Lua_helper.add_callback(lua, "getCharacterX", function(type:Dynamic) {
			var c = charOf(str(type));
			return c == null ? 0 : c.x / VS;
		});
		Lua_helper.add_callback(lua, "setCharacterX", function(type:Dynamic, value:Dynamic) {
			var c = charOf(str(type));
			if (c != null) c.x = vs(num(value, 0));
			return null;
		});
		Lua_helper.add_callback(lua, "getCharacterY", function(type:Dynamic) {
			var c = charOf(str(type));
			return c == null ? 0 : c.y / VS;
		});
		Lua_helper.add_callback(lua, "setCharacterY", function(type:Dynamic, value:Dynamic) {
			var c = charOf(str(type));
			if (c != null) c.y = vs(num(value, 0));
			return null;
		});
		Lua_helper.add_callback(lua, "characterDance", function(character:Dynamic) {
			var c = charOf(str(character));
			if (c != null) c.dance();
			return null;
		});
		Lua_helper.add_callback(lua, "addCharacterToList", function(name:Dynamic, type:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.addCharacterToList(str(name), PlayState.charTypeFromString(str(type)));
			return null;
		});
		Lua_helper.add_callback(lua, "cameraSetTarget", function(target:Dynamic) {
			var isDad:Bool = str(target).toLowerCase() == 'dad';
			if (PlayState.instance != null) PlayState.instance.moveCamera(isDad);
			return isDad;
		});
		Lua_helper.add_callback(lua, "cameraShake", function(camera:Dynamic, intensity:Dynamic, duration:Dynamic) {
			luaTrace('cameraShake is not supported by the 3DS camera.');
			return null;
		});
		Lua_helper.add_callback(lua, "cameraFlash", function(camera:Dynamic, color:Dynamic, duration:Dynamic, forced:Dynamic) {
			var cam = cameraFromString(str(camera));
			if (cam == null) return null;
			var overlay:CitroSprite = new CitroSprite(0, 0);
			overlay.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, asColor(colorFromHex(str(color))));
			overlay.alpha = 1;
			cam.add(overlay);
			CitroTween.tweenObject(overlay, {alpha: 0}, Math.max(0.01, num(duration, 1)), {
				onComplete: function() {
					cam.members.remove(overlay);
					overlay.destroy();
				}
			});
			return null;
		});
		Lua_helper.add_callback(lua, "cameraFade", function(camera:Dynamic, color:Dynamic, duration:Dynamic, forced:Dynamic) {
			var cam = cameraFromString(str(camera));
			if (cam == null) return null;
			var overlay:CitroSprite = new CitroSprite(0, 0);
			var col:Int = colorFromHex(str(color));
			overlay.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, asColor(col));
			overlay.alpha = 0;
			cam.add(overlay);
			CitroTween.tweenObject(overlay, {alpha: 1}, Math.max(0.01, num(duration, 1)), null);
			return null;
		});
		Lua_helper.add_callback(lua, "setRatingPercent", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.ratingPercent = num(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "setRatingName", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.ratingName = str(value);
			return null;
		});
		Lua_helper.add_callback(lua, "setRatingFC", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.ratingFC = str(value);
			return null;
		});
		Lua_helper.add_callback(lua, "getMouseX", function(camera:Dynamic) return 0);
		Lua_helper.add_callback(lua, "getMouseY", function(camera:Dynamic) return 0);

		Lua_helper.add_callback(lua, "getMidpointX", function(variable:Dynamic) return midpoint(getObject(str(variable)), 'x'));
		Lua_helper.add_callback(lua, "getMidpointY", function(variable:Dynamic) return midpoint(getObject(str(variable)), 'y'));
		Lua_helper.add_callback(lua, "getGraphicMidpointX", function(variable:Dynamic) return midpoint(getObject(str(variable)), 'x'));
		Lua_helper.add_callback(lua, "getGraphicMidpointY", function(variable:Dynamic) return midpoint(getObject(str(variable)), 'y'));
		Lua_helper.add_callback(lua, "getScreenPositionX", function(variable:Dynamic) {
			var o:Dynamic = getObject(str(variable));
			var cam:CitroCamera = cameraFromString('');
			return o == null ? 0 : (num(Reflect.getProperty(o, 'x'), 0) - (cam != null ? cam.x : 0)) / VS;
		});
		Lua_helper.add_callback(lua, "getScreenPositionY", function(variable:Dynamic) {
			var o:Dynamic = getObject(str(variable));
			var cam:CitroCamera = cameraFromString('');
			return o == null ? 0 : (num(Reflect.getProperty(o, 'y'), 0) - (cam != null ? cam.y : 0)) / VS;
		});

		
		Lua_helper.add_callback(lua, "precacheImage", function(name:Dynamic) {
			if (Paths.exists('images/' + str(name) + '.t3x')) return Paths.image(str(name));
			return null;
		});
		Lua_helper.add_callback(lua, "precacheSound", function(name:Dynamic) return Paths.sound(str(name)));
		Lua_helper.add_callback(lua, "precacheMusic", function(name:Dynamic) return Paths.music(str(name)));
		Lua_helper.add_callback(lua, "loadGraphic", function(variable:Dynamic, image:Dynamic, gridX:Dynamic, gridY:Dynamic) {
			var o:Dynamic = getObject(str(variable));
			if (o == null || image == null) return null;
			var img:String = str(image);
			if (Std.isOfType(o, CitroAnimate)) {
				if (Paths.exists('images/' + img + '.cea')) {
					var anim:CitroAnimate = cast o;
					anim.reloadCEA(Paths.cea(img), null);
				}
			} else if (Std.isOfType(o, CitroSprite)) {
				var spr:CitroSprite = cast o;
				if (Paths.exists('images/' + img + '.t3x')) {
					var gw:Float = num(gridX, 0);
					var gh:Float = num(gridY, gw > 0 ? gw : 0);
					spr.loadGraphic(Paths.image(img), gw, gh);
				}
			}
			return null;
		});
		Lua_helper.add_callback(lua, "loadFrames", function(variable:Dynamic, image:Dynamic, spriteType:Dynamic) {
			var o:Dynamic = getObject(str(variable));
			if (o == null || image == null) return null;
			if (Std.isOfType(o, CitroAnimate) && Paths.exists('images/' + str(image) + '.cea')) {
				var anim:CitroAnimate = cast o;
				anim.reloadCEA(Paths.cea(str(image)), null);
			} else if (Std.isOfType(o, CitroSprite) && Paths.exists('images/' + str(image) + '.t3x')) {
				var spr:CitroSprite = cast o;
				spr.loadGraphic(Paths.image(str(image)));
			}
			return null;
		});
		function removeOldSprite(t:String):Void {
			if (!sprites.exists(t)) return;
			var old:CitroObject = sprites.get(t);
			if (spriteAdded.get(t) == true && PlayState.instance != null) {
				PlayState.instance.cam.members.remove(old);
				PlayState.instance.remove(old);
			}
			old.destroy();
			sprites.remove(t);
			spriteAdded.remove(t);
		}
		Lua_helper.add_callback(lua, "makeLuaSprite", function(tag:Dynamic, image:Dynamic, x:Dynamic, y:Dynamic) {
			var t:String = str(tag).replace('.', '');
			if (t == 'iconP1' || t == 'iconP2') return null;
			removeOldSprite(t);
			var spr:ModchartSprite = new ModchartSprite(vs(num(x, 0)), vs(num(y, 0)));
			spr.scale.set(VS, VS);
			var img:String = str(image);
			if (img.length > 0 && Paths.exists('images/' + img + '.t3x')) spr.loadGraphic(Paths.image(img));
			else spr.makeGraphic(1, 1, asColor(0xFFFFFFFF));
			spr.visible = false;
			sprites.set(t, spr);
			return null;
		});
		Lua_helper.add_callback(lua, "makeAnimatedLuaSprite", function(tag:Dynamic, image:Dynamic, x:Dynamic, y:Dynamic, spriteType:Dynamic) {
			var t:String = str(tag).replace('.', '');
			if (t == 'iconP1' || t == 'iconP2') return null;
			removeOldSprite(t);
			var img:String = str(image);
			if (img.length > 0 && Paths.exists('images/' + img + '.cea')) {
				var anim:ModchartAnimate = new ModchartAnimate(Paths.cea(img));
				anim.x = vs(num(x, 0));
				anim.y = vs(num(y, 0));
				anim.scale.set(VS, VS);
				anim.visible = false;
				sprites.set(t, anim);
			} else {
				var spr:ModchartSprite = new ModchartSprite(vs(num(x, 0)), vs(num(y, 0)));
				spr.scale.set(VS, VS);
				if (img.length > 0 && Paths.exists('images/' + img + '.t3x')) spr.loadGraphic(Paths.image(img));
				spr.visible = false;
				sprites.set(t, spr);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "makeGraphic", function(obj:Dynamic, width:Dynamic, height:Dynamic, color:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (Std.isOfType(o, CitroSprite)) {
				var spr:CitroSprite = cast o;
				spr.makeGraphic(num(width, 1), num(height, 1), asColor(colorFromHex(str(color))));
			}
			return null;
		});
		Lua_helper.add_callback(lua, "addAnimationByPrefix", function(obj:Dynamic, name:Dynamic, prefix:Dynamic, framerate:Dynamic, loop:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (!Std.isOfType(o, CitroAnimate)) return null;
			var anim:CitroAnimate = cast o;
			var p:String = str(prefix);
			var names:Array<String> = [];
			var n:Int = 0;
			while (anim.frames.exists(p + '-' + n)) {
				names.push(p + '-' + n);
				n++;
			}
			if (names.length == 0) return null;
			anim.addAnimByName(str(name), names);
			return true;
		});
		Lua_helper.add_callback(lua, "addAnimation", function(obj:Dynamic, name:Dynamic, frames:Dynamic, framerate:Dynamic, loop:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (Std.isOfType(o, CitroAnimate) && Std.isOfType(frames, Array)) {
				var anim:CitroAnimate = cast o;
				var list:Array<Int> = [];
				for (f in (cast frames:Array<Dynamic>)) list.push(intVal(f, 0));
				anim.addAnim(str(name), list);
			}
			return null;
		});
		function addByIndices(obj:Dynamic, name:Dynamic, prefix:Dynamic, indices:Dynamic):Dynamic {
			var o:Dynamic = getObject(str(obj));
			if (!Std.isOfType(o, CitroAnimate) || !Std.isOfType(indices, Array)) return null;
			var anim:CitroAnimate = cast o;
			var p:String = str(prefix);
			var names:Array<String> = [];
			for (f in (cast indices:Array<Dynamic>)) {
				var i:Int = intVal(f, 0);
				var key:String = p + '-' + i;
				if (!anim.frames.exists(key)) key = 'frame-' + i;
				if (!anim.frames.exists(key)) return null;
				names.push(key);
			}
			if (names.length == 0) return null;
			anim.addAnimByName(str(name), names);
			return true;
		}
		Lua_helper.add_callback(lua, "addAnimationByIndices", function(obj:Dynamic, name:Dynamic, prefix:Dynamic, indices:Dynamic, framerate:Dynamic) {
			return addByIndices(obj, name, prefix, indices);
		});
		Lua_helper.add_callback(lua, "addAnimationByIndicesLoop", function(obj:Dynamic, name:Dynamic, prefix:Dynamic, indices:Dynamic, framerate:Dynamic) {
			return addByIndices(obj, name, prefix, indices);
		});
		Lua_helper.add_callback(lua, "playAnim", function(obj:Dynamic, name:Dynamic, forced:Dynamic, reverse:Dynamic, startFrame:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (o == null || name == null) return false;
			if (Std.isOfType(o, Character)) {
				var c:Character = cast o;
				c.playAnim(str(name), boolVal(forced, false));
				return true;
			}
			if (Std.isOfType(o, StrumNote)) {
				var s:StrumNote = cast o;
				s.playAnim(str(name), boolVal(forced, false));
				return true;
			}
			if (Std.isOfType(o, CitroAnimate)) {
				var a:CitroAnimate = cast o;
				return a.play(str(name), boolVal(forced, false));
			}
			return false;
		});
		Lua_helper.add_callback(lua, "addOffset", function(obj:Dynamic, anim:Dynamic, x:Dynamic, y:Dynamic) {
			var c = charOf(str(obj));
			if (c != null) {
				c.addOffset(str(anim), vs(num(x, 0)), vs(num(y, 0)));
				return true;
			}
			return false;
		});
		Lua_helper.add_callback(lua, "addLuaSprite", function(tag:Dynamic, front:Dynamic) {
			var t:String = str(tag);
			var spr:CitroObject = sprites.get(t);
			if (spr == null || PlayState.instance == null) return null;
			if (spriteAdded.get(t) != true) {
				var camName:String = spriteCam.exists(t) ? spriteCam.get(t) : '';
				if (camName.indexOf('hud') != -1) {
					spr.bottom = true;
					PlayState.instance.add(spr);
				} else if (camName.indexOf('other') != -1) {
					spr.bottom = false;
					PlayState.instance.add(spr);
				} else {
					spr.bottom = false;
					if (boolVal(front, false)) {
						PlayState.instance.cam.add(spr);
					} else {
						var pos:Int = 0;
						var gf = PlayState.instance.gf;
						if (gf != null) {
							var idx:Int = PlayState.instance.cam.members.indexOf(gf);
							if (idx != -1) pos = idx;
						}
						PlayState.instance.cam.insert(pos, spr);
					}
				}
				spriteAdded.set(t, true);
			}
			spr.visible = true;
			return null;
		});
		Lua_helper.add_callback(lua, "removeLuaSprite", function(tag:Dynamic, destroy:Dynamic) {
			var t:String = str(tag);
			var spr:CitroObject = sprites.get(t);
			if (spr == null) return null;
			if (PlayState.instance != null) {
				PlayState.instance.cam.members.remove(spr);
				PlayState.instance.remove(spr);
			}
			spr.visible = false;
			if (boolVal(destroy, true)) {
				spr.destroy();
				sprites.remove(t);
				spriteAdded.remove(t);
			} else {
				spriteAdded.set(t, false);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "luaSpriteExists", function(tag:Dynamic) return sprites.exists(str(tag)));
		Lua_helper.add_callback(lua, "scaleObject", function(obj:Dynamic, x:Dynamic, y:Dynamic, updateHitbox:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			var scale:Dynamic = o == null ? null : Reflect.getProperty(o, 'scale');
			if (scale != null) {
				scale.set(vs(num(x, 1)), vs(num(y, num(x, 1))));
			}
			return null;
		});
		Lua_helper.add_callback(lua, "setGraphicSize", function(obj:Dynamic, x:Dynamic, y:Dynamic, updateHitbox:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (o == null) return null;
			var w:Float = num(Reflect.getProperty(o, 'width'), 0);
			var h:Float = num(Reflect.getProperty(o, 'height'), 0);
			var scale:Dynamic = Reflect.getProperty(o, 'scale');
			if (scale == null) return null;
			var nx:Float = w > 0 ? vs(num(x, w)) / w : VS;
			var ny:Float = h > 0 ? (num(y, 0) > 0 ? vs(num(y, 0)) / h : nx) : nx;
			scale.set(nx, ny);
			return null;
		});
		Lua_helper.add_callback(lua, "updateHitbox", function(obj:Dynamic) return null);
		Lua_helper.add_callback(lua, "updateHitboxFromGroup", function(group:Dynamic, index:Dynamic) return null);
		Lua_helper.add_callback(lua, "screenCenter", function(obj:Dynamic, pos:Dynamic) {
			var o:Dynamic = getObject(str(obj));
			if (o == null) return null;
			var p:String = str(pos).toLowerCase();
			if (Std.isOfType(o, CitroObject)) {
				var c:CitroObject = cast o;
				c.screenCenter(p == 'x' ? X : (p == 'y' ? Y : XY));
			}
			return null;
		});
		Lua_helper.add_callback(lua, "objectsOverlap", function(obj1:Dynamic, obj2:Dynamic) {
			var a:Dynamic = getObject(str(obj1));
			var b:Dynamic = getObject(str(obj2));
			if (Std.isOfType(a, CitroObject) && Std.isOfType(b, CitroObject)) {
				return CitroG.overlaps(cast a, cast b);
			}
			return false;
		});
		Lua_helper.add_callback(lua, "getPixelColor", function(obj:Dynamic, x:Dynamic, y:Dynamic) return 0);
		Lua_helper.add_callback(lua, "setScrollFactor", function(obj:Dynamic, scrollX:Dynamic, scrollY:Dynamic) {
			luaTrace('setScrollFactor is not supported by the 3DS renderer.');
			return null;
		});
		Lua_helper.add_callback(lua, "setObjectCamera", function(obj:Dynamic, camera:Dynamic) {
			var name:String = str(obj);
			var camName:String = str(camera).toLowerCase();
			if (sprites.exists(name)) {
				spriteCam.set(name, camName);
				if (spriteAdded.get(name) == true && PlayState.instance != null) {
					var spr:CitroObject = sprites.get(name);
					PlayState.instance.cam.members.remove(spr);
					PlayState.instance.members.remove(spr);
					if (camName.indexOf('hud') != -1) {
						spr.bottom = true;
						PlayState.instance.add(spr);
					} else if (camName.indexOf('other') != -1) {
						spr.bottom = false;
						PlayState.instance.add(spr);
					} else {
						spr.bottom = false;
						PlayState.instance.cam.add(spr);
					}
				}
				return true;
			}
			if (texts.exists(name)) {
				textCam.set(name, camName);
				var txt:ModchartText = texts.get(name);
				if (txt.wasAdded) txt.bottom = camName.indexOf('hud') != -1;
				return true;
			}
			return false;
		});
		Lua_helper.add_callback(lua, "setBlendMode", function(obj:Dynamic, blend:Dynamic) {
			luaTrace('setBlendMode is not supported by the 3DS renderer.');
			return false;
		});
		Lua_helper.add_callback(lua, "setHealthBarColors", function(leftHex:Dynamic, rightHex:Dynamic) {
			if (PlayState.instance == null) return null;
			PlayState.instance.healthBarDad.color = asColor(colorFromHex(str(leftHex)));
			PlayState.instance.healthBarBf.color = asColor(colorFromHex(str(rightHex)));
			return null;
		});
		Lua_helper.add_callback(lua, "setTimeBarColors", function(leftHex:Dynamic, rightHex:Dynamic) return null);

		
		Lua_helper.add_callback(lua, "getRandomInt", function(min:Dynamic, max:Dynamic, exclude:Dynamic) {
			var mn:Int = intVal(min, 0);
			var mx:Int = intVal(max, 2147483647);
			var ex:String = str(exclude);
			for (i in 0...50) {
				var v:Int = CitroG.random.integer(mn, mx);
				if (ex.length == 0 || ex.indexOf(Std.string(v)) == -1) return v;
			}
			return CitroG.random.integer(mn, mx);
		});
		Lua_helper.add_callback(lua, "getRandomFloat", function(min:Dynamic, max:Dynamic, exclude:Dynamic) {
			return CitroG.random.floating(num(min, 0), num(max, 1));
		});
		Lua_helper.add_callback(lua, "getRandomBool", function(chance:Dynamic) {
			return CitroG.random.boolean(num(chance, 50));
		});

		
		Lua_helper.add_callback(lua, "playMusic", function(sound:Dynamic, volume:Dynamic, loop:Dynamic) {
			CitroG.sound.playMusic(Paths.music(str(sound)), num(volume, 1), boolVal(loop, false));
			return null;
		});
		Lua_helper.add_callback(lua, "playSound", function(sound:Dynamic, volume:Dynamic, tag:Dynamic) {
			var s:CitroSound = CitroG.sound.play(Paths.sound(str(sound)), num(volume, 1));
			if (s != null && tag != null && str(tag).length > 0) {
				var t:String = str(tag).replace('.', '');
				if (sounds.exists(t)) sounds.get(t).stop();
				sounds.set(t, s);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "stopSound", function(tag:Dynamic) {
			var t:String = str(tag);
			if (sounds.exists(t)) {
				sounds.get(t).stop();
				sounds.remove(t);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "pauseSound", function(tag:Dynamic) {
			var t:String = str(tag);
			if (sounds.exists(t)) sounds.get(t).pause();
			return null;
		});
		Lua_helper.add_callback(lua, "resumeSound", function(tag:Dynamic) {
			var t:String = str(tag);
			if (sounds.exists(t)) sounds.get(t).resume();
			return null;
		});
		Lua_helper.add_callback(lua, "soundFadeIn", function(tag:Dynamic, duration:Dynamic, fromValue:Dynamic, toValue:Dynamic) {
			var s:CitroSound = soundOf(str(tag));
			if (s == null) return null;
			s.volume = num(fromValue, 0);
			CitroTween.tweenObject(s, {volume: num(toValue, 1)}, Math.max(0.01, num(duration, 1)), null);
			return null;
		});
		Lua_helper.add_callback(lua, "soundFadeOut", function(tag:Dynamic, duration:Dynamic, toValue:Dynamic) {
			var s:CitroSound = soundOf(str(tag));
			if (s == null) return null;
			CitroTween.tweenObject(s, {volume: num(toValue, 0)}, Math.max(0.01, num(duration, 1)), null);
			return null;
		});
		Lua_helper.add_callback(lua, "soundFadeCancel", function(tag:Dynamic) {
			var s:CitroSound = soundOf(str(tag));
			if (s != null) CitroTween.cancelTweensOf(s);
			return null;
		});
		Lua_helper.add_callback(lua, "getSoundVolume", function(tag:Dynamic) {
			var s:CitroSound = soundOf(str(tag));
			return s == null ? 0 : s.volume;
		});
		Lua_helper.add_callback(lua, "setSoundVolume", function(tag:Dynamic, value:Dynamic) {
			var s:CitroSound = soundOf(str(tag));
			if (s != null) s.volume = num(value, 1);
			return null;
		});
		Lua_helper.add_callback(lua, "getSoundTime", function(tag:Dynamic) {
			var s:CitroSound = soundOf(str(tag));
			return s == null ? 0 : s.getTime();
		});
		Lua_helper.add_callback(lua, "setSoundTime", function(tag:Dynamic, value:Dynamic) {
			luaTrace('setSoundTime is not supported by the 3DS audio backend.');
			return null;
		});
		Lua_helper.add_callback(lua, "musicFadeIn", function(duration:Dynamic, fromValue:Dynamic, toValue:Dynamic) {
			var s:CitroSound = soundOf('');
			if (s != null) {
				s.volume = num(fromValue, 0);
				CitroTween.tweenObject(s, {volume: num(toValue, 1)}, Math.max(0.01, num(duration, 1)), null);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "musicFadeOut", function(duration:Dynamic, toValue:Dynamic) {
			var s:CitroSound = soundOf('');
			if (s != null) CitroTween.tweenObject(s, {volume: num(toValue, 0)}, Math.max(0.01, num(duration, 1)), null);
			return null;
		});

		
		Lua_helper.add_callback(lua, "addScore", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.addScore(intVal(value, 0));
			return null;
		});
		Lua_helper.add_callback(lua, "addMisses", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.songMisses += intVal(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "addHits", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.songHits += intVal(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "setScore", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.songScore = intVal(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "setMisses", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.songMisses = intVal(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "setHits", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.songHits = intVal(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "getScore", function() return PlayState.instance != null ? PlayState.instance.songScore : 0);
		Lua_helper.add_callback(lua, "getMisses", function() return PlayState.instance != null ? PlayState.instance.songMisses : 0);
		Lua_helper.add_callback(lua, "getHits", function() return PlayState.instance != null ? PlayState.instance.songHits : 0);
		Lua_helper.add_callback(lua, "setHealth", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.health = num(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "addHealth", function(value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.health += num(value, 0);
			return null;
		});
		Lua_helper.add_callback(lua, "getHealth", function() return PlayState.instance != null ? PlayState.instance.health : 0);
		Lua_helper.add_callback(lua, "getColorFromHex", function(color:Dynamic) {
			return colorFromHex(str(color));
		});
		Lua_helper.add_callback(lua, "getFlxColor", function(color:Dynamic) return colorFromHex(str(color)));

		
		Lua_helper.add_callback(lua, "keyboardJustPressed", function(name:Dynamic) {
			var k = hidKey(str(name));
			return k != null && HID.keyPressed(k);
		});
		Lua_helper.add_callback(lua, "keyboardPressed", function(name:Dynamic) {
			var k = hidKey(str(name));
			return k != null && HID.keyHeld(k);
		});
		Lua_helper.add_callback(lua, "keyboardReleased", function(name:Dynamic) {
			var k = hidKey(str(name));
			return k != null && HID.keyUp(k);
		});
		Lua_helper.add_callback(lua, "anyGamepadJustPressed", function(name:Dynamic) return false);
		Lua_helper.add_callback(lua, "anyGamepadPressed", function(name:Dynamic) return false);
		Lua_helper.add_callback(lua, "anyGamepadReleased", function(name:Dynamic) return false);
		Lua_helper.add_callback(lua, "gamepadAnalogX", function(id:Dynamic, leftStick:Dynamic) return 0.0);
		Lua_helper.add_callback(lua, "gamepadAnalogY", function(id:Dynamic, leftStick:Dynamic) return 0.0);
		Lua_helper.add_callback(lua, "gamepadJustPressed", function(id:Dynamic, name:Dynamic) return false);
		Lua_helper.add_callback(lua, "gamepadPressed", function(id:Dynamic, name:Dynamic) return false);
		Lua_helper.add_callback(lua, "gamepadReleased", function(id:Dynamic, name:Dynamic) return false);
		Lua_helper.add_callback(lua, "keyJustPressed", function(name:Dynamic) {
			var ps = PlayState.instance;
			if (ps == null) return false;
			return switch (str(name).toLowerCase()) {
				case 'left': ps.controls.NOTE_LEFT_P;
				case 'down': ps.controls.NOTE_DOWN_P;
				case 'up': ps.controls.NOTE_UP_P;
				case 'right': ps.controls.NOTE_RIGHT_P;
				case 'accept': ps.controls.ACCEPT;
				case 'back': ps.controls.BACK;
				case 'pause': ps.controls.PAUSE;
				case 'reset': ps.controls.RESET;
				case 'space', 'a': HID.keyPressed(HIDKey.A);
				case 'b': HID.keyPressed(HIDKey.B);
				default: false;
			}
		});
		Lua_helper.add_callback(lua, "keyPressed", function(name:Dynamic) {
			var ps = PlayState.instance;
			if (ps == null) return false;
			return switch (str(name).toLowerCase()) {
				case 'left': ps.controls.NOTE_LEFT;
				case 'down': ps.controls.NOTE_DOWN;
				case 'up': ps.controls.NOTE_UP;
				case 'right': ps.controls.NOTE_RIGHT;
				case 'accept': ps.controls.ACCEPT;
				case 'back': ps.controls.BACK;
				case 'pause': ps.controls.PAUSE;
				case 'reset': ps.controls.RESET;
				case 'space', 'a': HID.keyHeld(HIDKey.A);
				case 'b': HID.keyHeld(HIDKey.B);
				default: false;
			}
		});
		Lua_helper.add_callback(lua, "keyReleased", function(name:Dynamic) {
			var ps = PlayState.instance;
			if (ps == null) return false;
			return switch (str(name).toLowerCase()) {
				case 'accept': HID.keyUp(HIDKey.A);
				case 'back': HID.keyUp(HIDKey.B);
				case 'space', 'a': HID.keyUp(HIDKey.A);
				case 'b': HID.keyUp(HIDKey.B);
				default: false;
			}
		});
		Lua_helper.add_callback(lua, "mouseClicked", function(button:Dynamic) return false);
		Lua_helper.add_callback(lua, "mousePressed", function(button:Dynamic) return false);
		Lua_helper.add_callback(lua, "mouseReleased", function(button:Dynamic) return false);

		
		Lua_helper.add_callback(lua, "triggerEvent", function(name:Dynamic, arg1:Dynamic, arg2:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.triggerEvent(str(name), str(arg1), str(arg2));
			return true;
		});

		
		Lua_helper.add_callback(lua, "doTweenX", function(tag:Dynamic, vars:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, vars, 'x', value, duration, ease));
		Lua_helper.add_callback(lua, "doTweenY", function(tag:Dynamic, vars:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, vars, 'y', value, duration, ease));
		Lua_helper.add_callback(lua, "doTweenAngle", function(tag:Dynamic, vars:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, vars, 'angle', value, duration, ease));
		Lua_helper.add_callback(lua, "doTweenAlpha", function(tag:Dynamic, vars:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, vars, 'alpha', value, duration, ease));
		Lua_helper.add_callback(lua, "doTweenZoom", function(tag:Dynamic, vars:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, vars, 'zoom', value, duration, ease));
		Lua_helper.add_callback(lua, "doTweenColor", function(tag:Dynamic, vars:Dynamic, targetColor:Dynamic, duration:Dynamic, ease:Dynamic) {
			cancelTween(str(tag));
			var o:Dynamic = getObject(str(vars));
			if (o == null) return null;
			var col:Int = colorFromHex(str(targetColor));
			tweenTargets.set(str(tag), o);
			CitroTween.tweenColor(o, 'color', cast col, Math.max(0.01, num(duration, 1)), {
				ease: easeFromString(str(ease)),
				onComplete: function() {
					tweenTargets.remove(str(tag));
					call('onTweenCompleted', [str(tag)]);
				}
			});
			return null;
		});
		Lua_helper.add_callback(lua, "noteTweenX", function(tag:Dynamic, note:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, strumAt(intVal(note, 0)), 'x', value, duration, ease));
		Lua_helper.add_callback(lua, "noteTweenY", function(tag:Dynamic, note:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, strumAt(intVal(note, 0)), 'y', value, duration, ease));
		Lua_helper.add_callback(lua, "noteTweenAngle", function(tag:Dynamic, note:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, strumAt(intVal(note, 0)), 'angle', value, duration, ease));
		Lua_helper.add_callback(lua, "noteTweenAlpha", function(tag:Dynamic, note:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) return tweenField(tag, strumAt(intVal(note, 0)), 'alpha', value, duration, ease));
		Lua_helper.add_callback(lua, "noteTweenDirection", function(tag:Dynamic, note:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic) {
			luaTrace('noteTweenDirection is not supported on 3DS.');
			return null;
		});
		Lua_helper.add_callback(lua, "cancelTween", function(tag:Dynamic) {
			cancelTween(str(tag));
			return null;
		});

		
		Lua_helper.add_callback(lua, "runTimer", function(tag:Dynamic, time:Dynamic, loops:Dynamic) {
			var t:String = str(tag);
			var maxLoops:Int = intVal(loops, 1);
			timerCancelled.set(t, false);
			var done:Int = 0;
			CitroTimer.start(num(time, 1), function() {
				if (timerCancelled.get(t) == true) return;
				done++;
				if (maxLoops > 0 && done > maxLoops) return;
				call('onTimerCompleted', [t, maxLoops, maxLoops < 0 ? -1 : maxLoops - done]);
			}, maxLoops < 1 ? -1 : maxLoops);
			return null;
		});
		Lua_helper.add_callback(lua, "cancelTimer", function(tag:Dynamic) {
			timerCancelled.set(str(tag), true);
			return null;
		});

		
		Lua_helper.add_callback(lua, "makeLuaText", function(tag:Dynamic, text:Dynamic, width:Dynamic, x:Dynamic, y:Dynamic) {
			var t:String = str(tag).replace('.', '');
			if (texts.exists(t)) {
				var old = texts.get(t);
				if (old.wasAdded && PlayState.instance != null) PlayState.instance.remove(old, true);
				old.destroy();
				texts.remove(t);
			}
			var txt:ModchartText = new ModchartText(vs(num(x, 0)), vs(num(y, 0)), str(text));
			txt.scale.set(VS, VS);
			txt.fieldWidth = vs(num(width, 0));
			texts.set(t, txt);
			return null;
		});
		Lua_helper.add_callback(lua, "setTextString", function(tag:Dynamic, text:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return false;
			txt.text = str(text);
			return true;
		});
		Lua_helper.add_callback(lua, "setTextSize", function(tag:Dynamic, size:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return false;
			var s:Float = vs(Math.max(1, num(size, 16)) / txt.getFontLineHeight());
			txt.scale.set(s, s);
			return true;
		});
		Lua_helper.add_callback(lua, "setTextWidth", function(tag:Dynamic, width:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return false;
			txt.fieldWidth = vs(num(width, 0));
			return true;
		});
		Lua_helper.add_callback(lua, "setTextBorder", function(tag:Dynamic, size:Dynamic, color:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return false;
			txt.borderSize = num(size, 1);
			txt.borderColor = asColor(colorFromHex(str(color)));
			return true;
		});
		Lua_helper.add_callback(lua, "setTextColor", function(tag:Dynamic, color:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return false;
			txt.color = asColor(colorFromHex(str(color)));
			return true;
		});
		Lua_helper.add_callback(lua, "setTextFont", function(tag:Dynamic, newFont:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return false;
			var font:String = str(newFont);
			if (font.endsWith('.ttf')) font = font.substr(0, font.length - 4) + '.bcfnt';
			txt.loadFont(Paths.font(font));
			return true;
		});
		Lua_helper.add_callback(lua, "setTextItalic", function(tag:Dynamic, italic:Dynamic) {
			return texts.exists(str(tag));
		});
		Lua_helper.add_callback(lua, "setTextAlignment", function(tag:Dynamic, alignment:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return false;
			txt.alignment = switch (str(alignment).toLowerCase()) {
				case 'right': RIGHT;
				case 'center': CENTER;
				default: LEFT;
			};
			return true;
		});
		Lua_helper.add_callback(lua, "getTextString", function(tag:Dynamic) {
			var txt = texts.get(str(tag));
			return txt == null ? null : txt.text;
		});
		Lua_helper.add_callback(lua, "getTextSize", function(tag:Dynamic) {
			var txt = texts.get(str(tag));
			return txt == null ? -1 : Std.int(txt.scale.x / VS * txt.getFontLineHeight());
		});
		Lua_helper.add_callback(lua, "getTextFont", function(tag:Dynamic) {
			return texts.exists(str(tag)) ? 'vcr.bcfnt' : null;
		});
		Lua_helper.add_callback(lua, "getTextWidth", function(tag:Dynamic) {
			var txt = texts.get(str(tag));
			if (txt == null) return 0.0;
			var w:Float = txt.fieldWidth > 0 ? txt.fieldWidth : txt.width;
			return w / VS;
		});
		Lua_helper.add_callback(lua, "addLuaText", function(tag:Dynamic) {
			var t:String = str(tag);
			var txt = texts.get(t);
			if (txt != null && !txt.wasAdded && PlayState.instance != null) {
				var camName:String = textCam.exists(t) ? textCam.get(t) : '';
				txt.bottom = camName.indexOf('hud') != -1;
				PlayState.instance.add(txt);
				txt.wasAdded = true;
			}
			return null;
		});
		Lua_helper.add_callback(lua, "removeLuaText", function(tag:Dynamic, destroy:Dynamic) {
			var t:String = str(tag);
			var txt = texts.get(t);
			if (txt == null) return null;
			if (PlayState.instance != null) PlayState.instance.remove(txt, true);
			txt.destroy();
			texts.remove(t);
			return null;
		});
		Lua_helper.add_callback(lua, "luaTextExists", function(tag:Dynamic) return texts.exists(str(tag)));
		Lua_helper.add_callback(lua, "luaSoundExists", function(tag:Dynamic) return sounds.exists(str(tag)));

		
		Lua_helper.add_callback(lua, "initSaveData", function(name:Dynamic, folder:Dynamic) {
			saveRoot(str(name), true);
			return null;
		});
		Lua_helper.add_callback(lua, "flushSaveData", function(name:Dynamic) {
			CitroG.save.flush();
			return null;
		});
		Lua_helper.add_callback(lua, "getDataFromSave", function(name:Dynamic, field:Dynamic, defaultValue:Dynamic) {
			var root:Dynamic = saveRoot(str(name), false);
			var v:Dynamic = root == null ? null : Reflect.field(root, str(field));
			return v == null ? defaultValue : v;
		});
		Lua_helper.add_callback(lua, "setDataFromSave", function(name:Dynamic, field:Dynamic, value:Dynamic) {
			var root:Dynamic = saveRoot(str(name), true);
			if (root != null) Reflect.setField(root, str(field), value);
			return null;
		});

		
		Lua_helper.add_callback(lua, "checkFileExists", function(filename:Dynamic, absolute:Dynamic) {
			#if sys
			if (boolVal(absolute, false)) return FileSystem.exists(str(filename));
			return Paths.resolve(str(filename)) != null;
			#else
			return false;
			#end
		});
		Lua_helper.add_callback(lua, "saveFile", function(path:Dynamic, content:Dynamic, absolute:Dynamic) {
			#if sys
			try {
				var target:String = boolVal(absolute, false) ? str(path) : ModManager.ROOT + str(path);
				File.saveContent(target, str(content));
				return true;
			} catch (e:Dynamic) {
				luaTrace('saveFile: ' + e);
			}
			#end
			return false;
		});
		Lua_helper.add_callback(lua, "deleteFile", function(path:Dynamic, ignoreModFolders:Dynamic) {
			#if sys
			var target:Null<String> = Paths.resolve(str(path));
			if (target != null) {
				try {
					FileSystem.deleteFile(target);
					return true;
				} catch (e:Dynamic) {
					luaTrace('deleteFile: ' + e);
				}
			}
			#end
			return false;
		});
		Lua_helper.add_callback(lua, "getTextFromFile", function(path:Dynamic, ignoreModFolders:Dynamic) {
			var text:Null<String> = Paths.getText(str(path));
			return text;
		});

		
		Lua_helper.add_callback(lua, "close", function() {
			closed = true;
			return true;
		});
		Lua_helper.add_callback(lua, "changePresence", function(details:Dynamic, state:Dynamic, smallImageKey:Dynamic, hasStartTimestamp:Dynamic, endTimestamp:Dynamic) {
			return null;
		});
		Lua_helper.add_callback(lua, "startDialogue", function(dialogueFile:Dynamic, music:Dynamic) {
			luaTrace('startDialogue is not supported on this platform.');
			return false;
		});
		Lua_helper.add_callback(lua, "startVideo", function(videoFile:Dynamic) {
			luaTrace('startVideo is not supported on this platform.');
			return false;
		});
		Lua_helper.add_callback(lua, "objectPlayAnimation", function(obj:Dynamic, name:Dynamic, forced:Dynamic, startFrame:Dynamic) {
			luaTrace('objectPlayAnimation is deprecated! Use playAnim instead', false, true);
			var o:Dynamic = getObject(str(obj));
			if (o != null && name != null) {
				var anim:Dynamic = Reflect.getProperty(o, 'animation');
				if (anim != null) Reflect.callMethod(anim, Reflect.field(anim, 'play'), [str(name), boolVal(forced, false)]);
			}
			return null;
		});
		Lua_helper.add_callback(lua, "characterPlayAnim", function(character:Dynamic, anim:Dynamic, forced:Dynamic) {
			luaTrace('characterPlayAnim is deprecated! Use playAnim instead', false, true);
			var c = charOf(str(character));
			if (c != null) c.playAnim(str(anim), boolVal(forced, false));
			return null;
		});
		Lua_helper.add_callback(lua, "luaSpriteMakeGraphic", function(tag:Dynamic, width:Dynamic, height:Dynamic, color:Dynamic) {
			var spr = sprites.get(str(tag));
			if (Std.isOfType(spr, CitroSprite)) (cast spr:CitroSprite).makeGraphic(num(width, 1), num(height, 1), asColor(colorFromHex(str(color))));
			return null;
		});
		Lua_helper.add_callback(lua, "luaSpriteAddAnimationByPrefix", function(tag:Dynamic, name:Dynamic, prefix:Dynamic, framerate:Dynamic, loop:Dynamic) {
			return null;
		});
		Lua_helper.add_callback(lua, "luaSpriteAddAnimationByIndices", function(tag:Dynamic, name:Dynamic, prefix:Dynamic, indices:Dynamic, framerate:Dynamic) {
			return null;
		});
		Lua_helper.add_callback(lua, "luaSpritePlayAnimation", function(tag:Dynamic, name:Dynamic, forced:Dynamic) {
			return null;
		});
		Lua_helper.add_callback(lua, "setLuaSpriteCamera", function(tag:Dynamic, camera:Dynamic) {
			var t:String = str(tag);
			if (!sprites.exists(t)) return false;
			spriteCam.set(t, str(camera).toLowerCase());
			return true;
		});
		Lua_helper.add_callback(lua, "setLuaSpriteScrollFactor", function(tag:Dynamic, scrollX:Dynamic, scrollY:Dynamic) {
			return false;
		});
		Lua_helper.add_callback(lua, "scaleLuaSprite", function(tag:Dynamic, x:Dynamic, y:Dynamic) {
			var spr = sprites.get(str(tag));
			if (spr != null) spr.scale.set(vs(num(x, 1)), vs(num(y, 1)));
			return null;
		});
		Lua_helper.add_callback(lua, "getPropertyLuaSprite", function(tag:Dynamic, variable:Dynamic) {
			var spr = sprites.get(str(tag));
			var path:String = str(variable);
			return spr == null ? null : convertGet(path, spr, getVarInArray(spr, path));
		});
		Lua_helper.add_callback(lua, "setPropertyLuaSprite", function(tag:Dynamic, variable:Dynamic, value:Dynamic) {
			var spr = sprites.get(str(tag));
			if (spr == null) return false;
			var path:String = str(variable);
			var dot:Int = path.lastIndexOf('.');
			if (dot == -1) return setFieldSafe(spr, path, convertSet(path, spr, spr, path, coerceForField(spr, path, value)));
			var holder:Dynamic = getVarInArray(spr, path.substr(0, dot));
			var field:String = path.substr(dot + 1);
			return setFieldSafe(holder, field, convertSet(path, spr, holder, field, coerceForField(holder, field, value)));
		});
		Lua_helper.add_callback(lua, "stringStartsWith", function(s:Dynamic, start:Dynamic) return str(s).startsWith(str(start)));
		Lua_helper.add_callback(lua, "stringEndsWith", function(s:Dynamic, end:Dynamic) return str(s).endsWith(str(end)));
		Lua_helper.add_callback(lua, "stringSplit", function(s:Dynamic, split:Dynamic) return str(s).split(str(split)));
		Lua_helper.add_callback(lua, "stringTrim", function(s:Dynamic) return str(s).trim());
		Lua_helper.add_callback(lua, "directoryFileList", function(folder:Dynamic) {
			var out:Array<String> = [];
			#if sys
			var dir:String = str(folder);
			if (FileSystem.exists(dir)) out = FileSystem.readDirectory(dir);
			#end
			return out;
		});

		
		Lua_helper.add_callback(lua, "setVar", function(name:Dynamic, value:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.variables.set(str(name), value);
			return null;
		});
		Lua_helper.add_callback(lua, "getVar", function(name:Dynamic) {
			if (PlayState.instance != null && PlayState.instance.variables.exists(str(name))) return PlayState.instance.variables.get(str(name));
			return null;
		});
		Lua_helper.add_callback(lua, "removeVar", function(name:Dynamic) {
			if (PlayState.instance != null) PlayState.instance.variables.remove(str(name));
			return null;
		});

		
		Lua_helper.add_callback(lua, "getfenv", function(f:Dynamic) {
			Lua.pushglobaltable(lua);
			return null;
		});
		Lua_helper.add_callback(lua, "getBFcam", function() {
			var cam = cameraFromString('');
			return cam == null ? [0.0, 0.0, 1.0] : [(cam.x + CitroG.WIDTH / 2) / VS, (cam.y + CitroG.HEIGHT / 2) / VS, cam.zoom];
		});
		Lua_helper.add_callback(lua, "getDADcam", function() {
			var cam = cameraFromString('');
			return cam == null ? [0.0, 0.0, 1.0] : [(cam.x + CitroG.WIDTH / 2) / VS, (cam.y + CitroG.HEIGHT / 2) / VS, cam.zoom];
		});
		Lua_helper.add_callback(lua, "doTweenCameraZoom", function(tag:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic, forced:Dynamic) {
			var cam = cameraFromString('');
			return cam == null ? null : tweenField(tag, cam, 'zoom', value, duration, ease);
		});
		Lua_helper.add_callback(lua, "doTweenAlphaDelay", function(tag:Dynamic, vars:Dynamic, value:Dynamic, duration:Dynamic, ease:Dynamic, delay:Dynamic) {
			var done:Bool = false;
			CitroTimer.start(num(delay, 0), function() {
				if (done) return;
				done = true;
				tweenField(tag, vars, 'alpha', value, duration, ease);
			}, 1);
			return null;
		});
		Lua_helper.add_callback(lua, "getSetting", function(name:Dynamic) {
			var n:String = str(name);
			var v:Dynamic = Reflect.field(ClientPrefs.data, n);
			if (v != null) return v;
			return ClientPrefs.getGameplaySetting(n, null);
		});
		Lua_helper.add_callback(lua, "getSongName", function() {
			return PlayState.SONG != null ? PlayState.SONG.songNameLower : '';
		});

		
		for (name in ['initLuaShader', 'setSpriteShader', 'removeSpriteShader', 'getShaderBool', 'getShaderBoolArray',
			'getShaderInt', 'getShaderIntArray', 'getShaderFloat', 'getShaderFloatArray', 'setShaderBool', 'setShaderBoolArray',
			'setShaderInt', 'setShaderIntArray', 'setShaderFloat', 'setShaderFloatArray', 'setShaderSampler2D',
			'setCameraShaders', 'setStrumShaders', 'setCustomShaderFloat', 'makeVideoSprite', 'precacheVideo']) {
			Lua_helper.add_callback(lua, name, function(a:Dynamic, b:Dynamic, c:Dynamic, d:Dynamic, e:Dynamic) return unsupported(name));
		}
	}

	

	function findScript(luaFile:String):FunkinLua {
		if (luaFile == null || PlayState.instance == null) return null;
		var name:String = luaFile.replace('\\', '/').toLowerCase();
		if (name.length == 0) return null;
		for (s in PlayState.instance.luaArray) {
			var sn:String = s.scriptName.replace('\\', '/').toLowerCase();
			if (sn == name || sn.endsWith('/' + name) || sn == name + '.lua' || sn.endsWith('/' + name + '.lua')) return s;
		}
		return null;
	}

	static function resolveScriptPath(luaFile:String):String {
		var name:String = luaFile.replace('\\', '/');
		#if sys
		if (FileSystem.exists(name)) return name;
		#end
		if (!name.endsWith('.lua')) name += '.lua';
		var resolved:Null<String> = Paths.resolve('scripts/' + name);
		if (resolved != null) return resolved;
		resolved = Paths.resolve(name);
		return resolved;
	}

	function soundOf(tag:String):CitroSound {
		if (tag == null || tag.length == 0) return CitroG.sound.currentMusic;
		return sounds.get(tag);
	}

	static function easeFromString(ease:String):CitroEase {
		if (ease == null) return LINEAR;
		return switch (ease.toLowerCase().trim()) {
			case 'sinein': SINE_IN;
			case 'sineout': SINE_OUT;
			case 'sineinout': SINE_INOUT;
			case 'quadin': QUAD_IN;
			case 'quadout': QUAD_OUT;
			case 'quadinout': QUAD_INOUT;
			case 'cubein': CUBE_IN;
			case 'cubeout': CUBE_OUT;
			case 'cubeinout': CUBE_INOUT;
			case 'quartin': QUART_IN;
			case 'quartout': QUART_OUT;
			case 'quartinout': QUART_INOUT;
			case 'quintin': QUINT_IN;
			case 'quintout': QUINT_OUT;
			case 'quintinout': QUINT_INOUT;
			case 'expoin': EXPO_IN;
			case 'expoout': EXPO_OUT;
			case 'expoinout': EXPO_INOUT;
			case 'circin': CIRC_IN;
			case 'circout': CIRC_OUT;
			case 'circinout': CIRC_INOUT;
			case 'elasticin': ELASTIC_IN;
			case 'elasticout': ELASTIC_OUT;
			case 'elasticinout': ELASTIC_INOUT;
			case 'backin': BACK_IN;
			case 'backout': BACK_OUT;
			case 'backinout': BACK_INOUT;
			case 'bouncein': BOUNCE_IN;
			case 'bounceout': BOUNCE_OUT;
			case 'bounceinout': BOUNCE_INOUT;
			default: LINEAR;
		}
	}

	function tweenField(tag:Dynamic, vars:Dynamic, field:String, value:Dynamic, duration:Dynamic, ease:Dynamic):Dynamic {
		var t:String = str(tag);
		cancelTween(t);
		var target:Dynamic = Std.isOfType(vars, String) ? getObject(str(vars)) : vars;
		if (target == null) {
			luaTrace('Tween "$t": object not found.');
			return null;
		}
		var tweenValue:Float = num(value, 0);
		if (field == 'x' || field == 'y') {
			var root:Dynamic = Std.isOfType(vars, String) ? resolveRoot(splitPath(str(vars))[0]) : target;
			var path:String = Std.isOfType(vars, String) ? str(vars) + '.' + field : field;
			tweenValue *= coordinateScale(path, root);
		}
		var props:Dynamic = {};
		Reflect.setField(props, field, tweenValue);
		tweenTargets.set(t, target);
		CitroTween.tweenObject(target, props, Math.max(0.01, num(duration, 1)), {
			ease: easeFromString(str(ease)),
			onComplete: function() {
				tweenTargets.remove(t);
				call('onTweenCompleted', [t]);
			}
		});
		return null;
	}

	function cancelTween(tag:String):Void {
		if (tag != null && tweenTargets.exists(tag)) {
			CitroTween.cancelTweensOf(tweenTargets.get(tag));
			tweenTargets.remove(tag);
		}
	}

	static function saveRoot(name:String, create:Bool):Dynamic {
		var data:Dynamic = CitroG.save.data;
		if (data == null) return null;
		var saves:Dynamic = Reflect.field(data, 'luaSaves');
		if (saves == null) {
			if (!create) return null;
			saves = {};
			Reflect.setField(data, 'luaSaves', saves);
		}
		var root:Dynamic = Reflect.field(saves, name);
		if (root == null && create) {
			root = {};
			Reflect.setField(saves, name, root);
		}
		return root;
	}
}

class ModchartSprite extends CitroSprite {
	public var wasAdded:Bool = false;

	public function new(x:Float = 0, y:Float = 0) {
		super(x, y);
	}
}

class ModchartAnimate extends CitroAnimate {
	public function new(ceaFile:String) {
		super(ceaFile);
	}
}

class ModchartText extends CitroText {
	public var wasAdded:Bool = false;

	public function new(x:Float, y:Float, text:String) {
		super(x, y, text);
		loadFont(Paths.font('vcr.bcfnt'));
	}
}
#end
