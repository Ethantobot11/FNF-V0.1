package;
import citro.object.CitroAnimate;
import citro.CitroG;
import JsonUtil;
#if sys
import sys.FileSystem;
#end
using StringTools;

class Character extends CitroAnimate {
    public var animMap:Map<String, String> = new Map();
    public var characterName:String;
    public var heyTimer:Float = 0;
    public var healthColor:Int = 0xFF00FFFF;
    public var healthIcon:String = "face";
    public var cameraPosition:Array<Float> = [0.0, 0.0];
    public var positionArray:Array<Float> = [0.0, 0.0];
    public var jsonScale:Float = 1.0;

    public function new(x:Float, y:Float, charName:String) {
        var imagePath:String = "characters/" + charName.toUpperCase();
        var sdmcPath = "sdmc:/FNF/characters/" + charName + ".json";
        var romfsPath = "romfs:/assets/data/characters/" + charName + ".json";

        var data:Dynamic = null;
        #if sys
        if (FileSystem.exists(sdmcPath)) {
            data = JsonUtil.loadJson(sdmcPath);
        } else if (FileSystem.exists(romfsPath)) {
            data = JsonUtil.loadJson(romfsPath);
        }

        if (data != null) {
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
            if (rawIcon != null && Std.string(rawIcon).trim().length > 0) {
                healthIcon = Std.string(rawIcon).trim();
            }

            var rawCam = JsonUtil.getFieldTrimmed(data, "camera_position");
            if (rawCam != null) {
                var camArr:Array<Dynamic> = cast rawCam;
                if (camArr != null && camArr.length >= 2) {
                    cameraPosition = [Std.parseFloat(Std.string(camArr[0])), Std.parseFloat(Std.string(camArr[1]))];
                }
            }

            var rawPos = JsonUtil.getFieldTrimmed(data, "position");
            if (rawPos != null) {
                var posArr:Array<Dynamic> = cast rawPos;
                if (posArr != null && posArr.length >= 2) {
                    positionArray = [Std.parseFloat(Std.string(posArr[0])), Std.parseFloat(Std.string(posArr[1]))];
                }
            }

            var rawScale = JsonUtil.getFieldTrimmed(data, "scale");
            if (rawScale != null) jsonScale = Std.parseFloat(Std.string(rawScale));
        }
        #end

        super('romfs:/assets/images/' + imagePath + '.cea');

        this.x = x;
        this.y = y;
        this.scale.set(0.5 * jsonScale, 0.5 * jsonScale);
        this.bottom = false;

        characterName = charName;
        loadCharacterJson(data);
        this.playAnim('idle'); 
    }

    function loadCharacterJson(data:Dynamic):Void {
        if (data != null && JsonUtil.getFieldTrimmed(data, "animations") != null) {
            var anims:Array<Dynamic> = cast JsonUtil.getFieldTrimmed(data, "animations");
            for (animData in anims) {
                var name:String = Std.string(JsonUtil.getFieldTrimmed(animData, "name")).trim();
                var anim:String = Std.string(JsonUtil.getFieldTrimmed(animData, "anim")).trim();
                if (name != "null" && anim != "null" && name != "") {
                    animMap.set(anim, name);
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

    public function playAnim(animName:String, ?force:Bool = false):Void {
        if (animName == null || animName.trim() == "") { this.play('idle'); return; }
        var atlasName = animMap.get(animName);
        if (atlasName == null) atlasName = findFrameAnim(animName);
        this.play(atlasName != null ? atlasName : animName);
    }

    override public function update():Bool {
        super.update();
        if (heyTimer > 0) {
            heyTimer -= CitroG.deltaTime / 1000.0;
            if (heyTimer <= 0) {
                heyTimer = 0;
                if (this.curAnim == "hey" || this.curAnim == "cheer") this.playAnim('idle');
            }
        }
        return true;
    }
}