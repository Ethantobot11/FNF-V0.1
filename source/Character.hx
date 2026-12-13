package;
import citro.object.CitroAnimate;
import citro.CitroG;
import JsonUtil;
#if sys
import sys.FileSystem;
#end

class Character extends CitroAnimate {
    public var animMap:Map<String, String> = new Map();
    public var characterName:String;
    public var heyTimer:Float = 0;
    public var healthColor:Int = 0xFFFFFFFF;

    public function new(x:Float, y:Float, charName:String) {
        var imagePath:String = "characters/" + charName.toUpperCase();
        var sdmcPath = "sdmc:/FNF/characters/" + charName + ".json";
        var romfsPath = "romfs:/assets/data/characters/" + charName + ".json";
        
        #if sys
        var data:Dynamic = null;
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
        }
        #end
        
        super('romfs:/assets/images/' + imagePath + '.cea');
        
        this.x = x;
        this.y = y;
        this.scale.set(0.5, 0.5);
        this.bottom = false;
        
        characterName = charName;
        loadCharacterJson(data);
        this.play('idle');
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

    public function playAnim(animName:String, ?force:Bool = false):Void {
        if (animName == null || animName.trim() == "") {
            this.play('idle');
            return;
        }
        var atlasName = animMap.get(animName);
        if (atlasName != null) {
            this.play(atlasName);
        } else {
            this.play(animName);
        }
    }

    override public function update():Bool {
        super.update();
        if (heyTimer > 0) {
            heyTimer -= CitroG.deltaTime / 1000.0;
            if (heyTimer <= 0) {
                heyTimer = 0;
                if (this.curAnim == "hey" || this.curAnim == "cheer") {
                    this.play('idle');
                }
            }
        }
        return true;
    }
}