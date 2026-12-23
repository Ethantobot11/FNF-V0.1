package objects;
import citro.object.CitroAnimate;
import citro.CitroG;
import backend.JsonUtil;
#if sys
import sys.FileSystem;
#end
using StringTools;

class Character extends CitroAnimate {
    public var animMap:Map<String, String> = new Map();
    public var animLoopMap:Map<String, Bool> = new Map();
    public var characterName:String;
    public var heyTimer:Float = 0;
    public var healthColor:Int = 0xFF00FFFF;
    public var healthIcon:String = "face";
    public var cameraPosition:Array<Float> = [0.0, 0.0];
    public var positionArray:Array<Float> = [0.0, 0.0];
    public var jsonScale:Float = 0.5;
    /** CEA file this character was built from, kept so a failed atlas load can be retried. */
    public var ceaPath:String = '';
    public var singDuration:Float = 4.0;
    public var holdTimer:Float = 0;
    public var midWidth:Float = 0;
    public var midHeight:Float = 0;
    
    public var isPlayer:Bool = false;
    
    public var jsonFlipX:Bool = false;

    var animOffsets:Map<String, Array<Float>> = new Map();
    var lastAnim:String = "";
    var danced:Bool = false;
    public var glitchTimer:Float = 0;
    public var sliceTimer:Float = 0;
    var glitchClock:Float = 0;

    static var hardcodedAnims:Map<String, Map<String, {name: String, loop: Bool}>> = new Map();
    
    public static function findCaseInsensitivePath(path:String):String {
        #if sys
        if (FileSystem.exists(path)) return path;
        var lastSlash = path.lastIndexOf("/");
        if (lastSlash == -1) return path;
        var dir = path.substr(0, lastSlash);
        var file = path.substr(lastSlash + 1);
        var fileLower = file.toLowerCase();
        if (FileSystem.exists(dir)) {
            var files = FileSystem.readDirectory(dir);
            for (f in files) {
                if (f.toLowerCase() == fileLower) {
                    return dir + "/" + f;
                }
            }
        }
        #end
        return path;
    }

    static function initHardcoded() {
        if (hardcodedAnims.exists("bf")) return;
        var bf = new Map<String, {name: String, loop: Bool}>();
        bf.set("idle", {name: "BF idle dance", loop: false});
        bf.set("singLEFT", {name: "BF NOTE LEFT", loop: false});
        bf.set("singDOWN", {name: "BF NOTE DOWN", loop: false});
        bf.set("singUP", {name: "BF NOTE UP", loop: false});
        bf.set("singRIGHT", {name: "BF NOTE RIGHT", loop: false});
        bf.set("singLEFTmiss", {name: "BF NOTE LEFT MISS", loop: false});
        bf.set("singDOWNmiss", {name: "BF NOTE DOWN MISS", loop: false});
        bf.set("singUPmiss", {name: "BF NOTE UP MISS", loop: false});
        bf.set("singRIGHTmiss", {name: "BF NOTE RIGHT MISS", loop: false});
        bf.set("hey", {name: "BF HEY!!", loop: false});
        bf.set("hurt", {name: "BF hit", loop: false});
        bf.set("scared", {name: "BF idle shaking", loop: true});
        bf.set("dodge", {name: "boyfriend dodge", loop: false});
        bf.set("attack", {name: "boyfriend attack", loop: false});
        bf.set("pre-attack", {name: "bf pre attack", loop: false});
        hardcodedAnims.set("bf", bf);

        var dad = new Map<String, {name: String, loop: Bool}>();
        dad.set("singLEFT", {name: "Dad Sing Note LEFT", loop: false});
        dad.set("singDOWN", {name: "Dad Sing Note DOWN", loop: false});
        dad.set("singUP", {name: "Dad Sing Note UP", loop: false});
        dad.set("singRIGHT", {name: "Dad Sing Note RIGHT", loop: false});
        dad.set("idle", {name: "Dad idle dance", loop: false});
        dad.set("idle-loop", {name: "Dad idle dance", loop: true});
        dad.set("singLEFT-loop", {name: "Dad Sing Note LEFT", loop: true});
        dad.set("singRIGHT-loop", {name: "Dad Sing Note RIGHT", loop: true});
        dad.set("singUP-loop", {name: "Dad Sing Note UP", loop: true});
        hardcodedAnims.set("dad", dad);

        var gf = new Map<String, {name: String, loop: Bool}>();
        gf.set("cheer", {name: "GF Cheer", loop: false});
        gf.set("singLEFT", {name: "GF left note", loop: false});
        gf.set("singDOWN", {name: "GF Down Note", loop: false});
        gf.set("singUP", {name: "GF Up Note", loop: false});
        gf.set("singRIGHT", {name: "GF Right Note", loop: false});
        gf.set("sad", {name: "gf sad", loop: false});
        gf.set("danceLeft", {name: "GF Dancing Beat", loop: true});
        gf.set("danceRight", {name: "GF Dancing Beat", loop: true});
        gf.set("hairBlow", {name: "GF Dancing Beat Hair blowing", loop: true});
        gf.set("hairFall", {name: "GF Dancing Beat Hair Landing", loop: false});
        gf.set("scared", {name: "GF FEAR", loop: true});
        hardcodedAnims.set("gf", gf);
    }

    
    /** Rejects corrupt character names before they are used in a file path. */
    public static function isSafeName(name:String):Bool {
        if (name == null) return false;
        var n:String = name.trim();
        if (n.length == 0 || n.length > 64) return false;
        for (i in 0...n.length) {
            var c:Int = n.charCodeAt(i);
            var ok:Bool = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)
                || c == 45 || c == 95 || c == 32 || c == 46;
            if (!ok) return false;
        }
        return true;
    }

    /** True when a character JSON or atlas can actually be found. */
    public static function characterExists(name:String):Bool {
        if (name == null || name.length == 0) return false;
        #if sys
        if (FileSystem.exists("sdmc:/FNF/characters/" + name + ".json")) return true;
        #end
        return Paths.exists('characters/' + name + '.json') || Paths.exists('images/characters/' + name + '.cea');
    }

    public function new(x:Float, y:Float, charName:String, ?playerChar:Bool = false) {
        initHardcoded();
        isPlayer = playerChar;
        if (!isSafeName(charName)) charName = 'bf';

        var imagePath:String = "characters/" + charName.toUpperCase();

        
        var data:Dynamic = null;
        #if sys
        var legacyPath = findCaseInsensitivePath("sdmc:/FNF/characters/" + charName + ".json");
        var jsonPath:String = FileSystem.exists(legacyPath) ? legacyPath : Paths.resolve('characters/' + charName + '.json');
        if (jsonPath == null) {
            var romfsPath = findCaseInsensitivePath(Paths.BASE + "characters/" + charName + ".json");
            if (FileSystem.exists(romfsPath)) jsonPath = romfsPath;
        }
        if (jsonPath != null) data = JsonUtil.loadJson(jsonPath);
        #end

        if (data != null && Reflect.fields(data).length > 0) {
            var rawImg = JsonUtil.getFieldTrimmed(data, "image");
            if (rawImg != null && Std.string(rawImg).trim().length > 0) {
                imagePath = Std.string(rawImg).trim();
            } else {
                switch(charName.toLowerCase()) {
                    case "bf", "boyfriend": imagePath = "characters/BOYFRIEND";
                    case "dad", "daddy dearest": imagePath = "characters/DADDY_DEAREST";
                    case "gf", "girlfriend": imagePath = "characters/GF_assets";
                    default: imagePath = "characters/" + charName.toUpperCase();
                }
            }

            var rawColor = JsonUtil.getFieldTrimmed(data, "healthbar_colors");
            if (rawColor != null) {
                var cols:Array<Dynamic> = cast rawColor;
                if (cols != null && cols.length >= 3) {
                    healthColor = (0xFF << 24) | (Std.int(cols[0]) << 16) | (Std.int(cols[1]) << 8) | Std.int(cols[2]);
                }
            }

            var rawIcon = JsonUtil.getFieldTrimmed(data, "healthicon");
            if (rawIcon != null && Std.string(rawIcon).trim().length > 0) healthIcon = Std.string(rawIcon).trim();

            var rawCam = JsonUtil.getFieldTrimmed(data, "camera_position");
            if (rawCam != null) {
                var camArr:Array<Dynamic> = cast rawCam;
                if (camArr != null && camArr.length >= 2) cameraPosition = [Std.parseFloat(Std.string(camArr[0])), Std.parseFloat(Std.string(camArr[1]))];
            }

            var rawPos = JsonUtil.getFieldTrimmed(data, "position");
            if (rawPos != null) {
                var posArr:Array<Dynamic> = cast rawPos;
                if (posArr != null && posArr.length >= 2) positionArray = [Std.parseFloat(Std.string(posArr[0])), Std.parseFloat(Std.string(posArr[1]))];
            }

            var rawScale = JsonUtil.getFieldTrimmed(data, "scale");
            if (rawScale != null) jsonScale = Std.parseFloat(Std.string(rawScale));

            var rawSing = JsonUtil.getFieldTrimmed(data, "sing_duration");
            if (rawSing != null) singDuration = Std.parseFloat(Std.string(rawSing));
            var rawFlipX = JsonUtil.getFieldTrimmed(data, "flip_x");
            if (rawFlipX != null) {
                jsonFlipX = (rawFlipX == true);
            }

            loadCharacterJson(data);
        } else {
            var hardAnims = hardcodedAnims.get(charName.toLowerCase());
            if (hardAnims != null) {
                for (key in hardAnims.keys()) {
                    animMap.set(key, hardAnims.get(key).name);
                    animLoopMap.set(key, hardAnims.get(key).loop);
                }
            }
            switch(charName.toLowerCase()) {
                case "bf", "boyfriend": imagePath = "characters/BOYFRIEND";
                case "dad", "daddy dearest": imagePath = "characters/DADDY_DEAREST";
                case "gf", "girlfriend": imagePath = "characters/GF_assets";
                default: imagePath = "characters/" + charName.toUpperCase();
            }
        }

        var ceaKey:String = 'images/' + imagePath + '.cea';
        var resolvedCea:String = Paths.resolve(ceaKey);
        if (resolvedCea == null) resolvedCea = findCaseInsensitivePath(Paths.BASE + ceaKey);
        ceaPath = resolvedCea;
        super(resolvedCea);

        
        flipX = isPlayer ? !jsonFlipX : jsonFlipX;

        this.x = x + positionArray[0] * StageData.SCALE;
        this.y = y + positionArray[1] * StageData.SCALE;
        
        var size:Float = StageData.SCALE * jsonScale / atlasScale;
        this.scale.set(size, size);
        this.bottom = false;

        characterName = charName;
        dance();
        midWidth = this.width * size;
        midHeight = this.height * size;
    }

    static function swapKey<T>(m:Map<String, T>, a:String, b:String):Void {
        var va = m.get(a);
        var vb = m.get(b);
        if (vb != null) m.set(a, vb) else m.remove(a);
        if (va != null) m.set(b, va) else m.remove(b);
    }

    function swapLeftRight():Void {
        for (suffix in ["", "miss", "-alt", "-loop"]) {
            swapKey(animMap, "singLEFT" + suffix, "singRIGHT" + suffix);
            swapKey(animLoopMap, "singLEFT" + suffix, "singRIGHT" + suffix);
            swapKey(animOffsets, "singLEFT" + suffix, "singRIGHT" + suffix);
        }
    }

    /** Exchanges singLEFT/singRIGHT (and their miss/loop/alt variants). */
    public function swapLeftRightAnims():Void {
        swapLeftRight();
    }

    public function dance():Void {
        holdTimer = 0;
        if (animMap.exists('idle')) {
            playAnim('idle');
            return;
        }
        // Characters like GF have no idle: alternate danceLeft/danceRight instead.
        if (animMap.exists('danceLeft') || animMap.exists('danceRight')) {
            danced = !danced;
            var target:String = danced ? 'danceRight' : 'danceLeft';
            if (!animMap.exists(target)) target = animMap.exists('danceLeft') ? 'danceLeft' : 'danceRight';
            playAnim(target);
            return;
        }
        playAnim('idle');
    }

    public function onBeat(beat:Int):Void {
        if (holdTimer > 0 || heyTimer > 0) return;
        if (animMap.exists('idle')) {
            if (beat % 2 == 0) dance();
        } else if (animMap.exists('danceLeft') || animMap.exists('danceRight')) {
            dance();
        }
    }

    public function sing(animName:String, restart:Bool):Void {
        if (restart || lastAnim != animName) {
            playAnim(animName, restart);
            // Hold notes keep the second sing frame instead of replaying the
            // whole animation for every sustain piece.
            if (!restart) freezeFrame(1);
        }
        var stepMs:Float = PlayState.instance != null ? PlayState.instance.crochet / 4 : 100;
        holdTimer = stepMs * 1.1 * singDuration;
    }

    function loadCharacterJson(data:Dynamic):Void {
        if (data != null && JsonUtil.getFieldTrimmed(data, "animations") != null) {
            var anims:Array<Dynamic> = cast JsonUtil.getFieldTrimmed(data, "animations");
            for (animData in anims) {
                var name:String = Std.string(JsonUtil.getFieldTrimmed(animData, "name"));
                var anim:String = Std.string(JsonUtil.getFieldTrimmed(animData, "anim"));
                var loop:Bool = JsonUtil.getFieldTrimmed(animData, "loop") == true;
                
                if (name != "null" && anim != "null" && name != "") {
                    var off:Array<Dynamic> = cast JsonUtil.getFieldTrimmed(animData, "offsets");
                    if (off != null && off.length >= 2) {
                        animOffsets.set(anim, [Std.parseFloat(Std.string(off[0])) * StageData.SCALE, Std.parseFloat(Std.string(off[1])) * StageData.SCALE]);
                    }
                    animMap.set(anim, name);
                    animLoopMap.set(anim, loop);
                }
            }
        }
    }

    function findFrameAnim(animName:String):Null<String> {
        var lower = animName.toLowerCase();
        for (key in frames.keys()) {
            var base = key;
            var dash = base.lastIndexOf("-");
            if (dash != -1) base = base.substr(0, dash);
            if (base.toLowerCase().indexOf(lower) != -1) return base;
        }
        return null;
    }

    public function addOffset(name:String, x:Float = 0, y:Float = 0):Void {
        animOffsets.set(name, [x, y]);
    }

    public function canPlayAnim(animName:String):Bool {
        if (animName == null) return false;
        if (animMap.exists(animName)) return true;
        return findFrameAnim(animName) != null;
    }

    public function playAnim(animName:String, ?force:Bool = false):Void {
        if (animName == null || animName.trim() == "") { this.play('idle'); return; }
        
        var atlasName = animMap.get(animName);
        if (atlasName == null) {
            atlasName = findFrameAnim(animName);
            if (atlasName != null) animMap.set(animName, atlasName);
        }
        if (atlasName != null && !frames.exists(atlasName + '-0')) {
            var trimmed:String = atlasName;
            while (trimmed.endsWith("0")) trimmed = trimmed.substr(0, trimmed.length - 1);
            atlasName = frames.exists(trimmed + '-0') ? trimmed : findFrameAnim(trimmed);
            if (atlasName != null) animMap.set(animName, atlasName);
        }

        if (this.play(atlasName != null ? atlasName : animName, force)) {
            lastAnim = animName;
            var off = animOffsets.get(animName);
            drawOffX = off != null ? off[0] : 0;
            drawOffY = off != null ? off[1] : 0;
        }
        
        if (animLoopMap.exists(animName)) {
            this.looped = animLoopMap.get(animName);
        } else {
            this.looped = false;
        }
    }

    /** Retries the CEA/T3X load after a failed one (e.g. texture memory ran out during preload). */
    public function reloadAtlas(clearFrames:Bool = true):Bool {
        if (ceaPath == null || ceaPath.length == 0) {
            trace('[Character] cannot reload atlas: no CEA path');
            return false;
        }
        trace('[Character] reloading atlas: ' + ceaPath);
        // Forget cached frame data in case the previous load was bad.
        if (clearFrames) CitroAnimate.clearCache();
        reloadCEA(ceaPath, '');
        return atlasSprite != null;
    }

    public function startGlitch(duration:Float = 0.5):Void {
        glitchTimer = duration;
        glitchClock = 0;
    }

    /** Slices the character into offset bands for a Pibby-style glitch. */
    public function startSlice(duration:Float = 0.5, invert:Bool = true):Void {
        sliceCount = 4;
        sliceHeight = 18;
        sliceJitter = 5;
        sliceInvert = invert;
        sliceTimer = duration;
    }

    public function stopSlice():Void {
        sliceTimer = 0;
        sliceCount = 0;
        sliceInvert = false;
    }

    override public function update():Bool {
        if (sliceTimer > 0) {
            sliceTimer -= CitroG.deltaTime / 1000.0;
            if (sliceTimer <= 0) stopSlice();
        }
        var ox:Float = x, oy:Float = y, oa:Float = angle, oalpha:Float = alpha;
        var osx:Float = scale.x, osy:Float = scale.y;
        var ocolor = color;
        var glitching:Bool = glitchTimer > 0;
        if (glitching) {
            glitchClock += CitroG.deltaTime / 1000.0;
            glitchTimer -= CitroG.deltaTime / 1000.0;
            GlitchEffect.apply(this, glitchClock * 1000.0);
            scale.x *= 1.0 + Math.sin(glitchClock * 37.0) * 0.08;
            scale.y *= 1.0 + Math.cos(glitchClock * 29.0) * 0.08;
        }
        super.update();
        if (glitching) {
            x = ox; y = oy; angle = oa; alpha = oalpha; color = ocolor;
            scale.set(osx, osy);
        }
        if (holdTimer > 0) {
            holdTimer -= CitroG.deltaTime;
            if (holdTimer <= 0) dance();
        }
        if (heyTimer > 0) {
            heyTimer -= CitroG.deltaTime / 1000.0;
            if (heyTimer <= 0) {
                heyTimer = 0;
                if (this.curAnim == "hey" || this.curAnim == "cheer") dance();
            }
        }
        return true;
    }
}
