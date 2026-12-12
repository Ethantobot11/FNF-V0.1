package;
import citro.object.CitroAnimate;
import JsonUtil;

class Character extends CitroAnimate {
    public var animMap:Map<String, String> = new Map();
    public var characterName:String;

    public function new(x:Float, y:Float, charName:String) {
        super('romfs:/assets/images/characters/' + charName + '.cea');
        this.x = x;
        this.y = y;
        this.scale.set(0.35, 0.35);
        
        characterName = charName;
        loadCharacterJson(charName);
        this.play('idle');
    }

    function loadCharacterJson(charName:String):Void {
        var path = 'romfs:/assets/data/characters/' + charName + '.json';
        var data = JsonUtil.loadJson(path);
        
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

    public function playAnim(animName:String, force:Bool = false):Void {
        var atlasName = animMap.get(animName);
        if (atlasName != null) {
            this.play(atlasName, force);
        } else {
            this.play(animName, force);
        }
    }
}