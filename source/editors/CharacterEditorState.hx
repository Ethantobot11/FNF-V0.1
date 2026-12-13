package editors;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import haxe3ds.applet.SWKBD.SWKBDHandler;
import haxe3ds.applet.SWKBD.SWKBDType;
import sys.io.File;
import sys.FileSystem;
import haxe.Json;
import JsonUtil;
import Character;

using StringTools;

class CharacterEditorState extends CitroState {
    public var char:Character;
    public var ghostChar:Character;
    public var infoText:CitroText;
    public var animText:CitroText;
    public var offsetText:CitroText;
    
    public var curAnim:Int = 0;
    public var daAnim:String = "bf";
    public var animOffsets:Map<String, Array<Int>> = new Map();
    public var stageBg:CitroSprite;
    public var stageFront:CitroSprite;

    override public function create():Void {
        super.create();
        stageBg = new CitroSprite(0, 0);
        stageBg.loadGraphic('romfs:/assets/images/stageback.t3x');
        stageBg.scale.set(0.35, 0.35);
        CitroG.state.members.push(stageBg);
        
        stageFront = new CitroSprite(0, 0);
        stageFront.loadGraphic('romfs:/assets/images/stagefront.t3x');
        stageFront.scale.set(0.35, 0.35);
        CitroG.state.members.push(stageFront);
        
        loadCharacterVisuals(daAnim);
        setupUI();
        playCurrentAnim();
    }
    
    function setupUI():Void {
        infoText = new CitroText(20, 20, "Character: " + daAnim);
        infoText.scale.set(0.5, 0.5);
        CitroG.state.members.push(infoText);
        
        animText = new CitroText(20, 50, "Anim: idle");
        animText.scale.set(0.5, 0.5);
        CitroG.state.members.push(animText);
        
        offsetText = new CitroText(20, 80, "Offset: [0, 0]");
        offsetText.scale.set(0.5, 0.5);
        CitroG.state.members.push(offsetText);
        
        var helpText = new CitroText(0, CitroG.HEIGHT - 25, "L/R: Anim | D-Pad: Offset | Select: 10x | Y: Save | X: Load | B: Back");
        helpText.alignment = LEFT;
        helpText.screenCenter(X);
        helpText.scale.set(0.4, 0.4);
        CitroG.state.members.push(helpText);
    }

    function loadCharacterVisuals(animName:String):Void {
        if (animName == null) animName = "bf";
        if (char != null) {
            CitroG.state.members.remove(char);
            CitroG.state.members.remove(ghostChar);
        }
        
        daAnim = animName;
        char = new Character(CitroG.WIDTH / 2, 160, daAnim);
        char.scale.set(0.6, 0.6);
        CitroG.state.members.push(char);
        
        ghostChar = new Character(char.x, char.y, daAnim);
        ghostChar.scale.set(0.6, 0.6);
        ghostChar.alpha = 0.5;
        CitroG.state.members.push(ghostChar);
        
        infoText.text = "Character: " + daAnim;
        var sdmcPath = "sdmc:/FNF/characters/" + daAnim + ".json";
        var romfsPath = "romfs:/assets/data/characters/" + daAnim + ".json";
        
        animOffsets = new Map();
        #if sys
        var data:Dynamic = null;
        if (FileSystem.exists(sdmcPath)) {
            data = JsonUtil.loadJson(sdmcPath);
        } else if (FileSystem.exists(romfsPath)) {
            data = JsonUtil.loadJson(romfsPath);
        }
        
        if (data != null) {
            var rawAnims = JsonUtil.getFieldTrimmed(data, "animations");
            if (rawAnims != null) {
                var animsArray:Array<Dynamic> = cast rawAnims;
                for (anim in animsArray) {
                    var animObj = JsonUtil.getFieldTrimmed(anim, "anim");
                    var offsets = JsonUtil.getFieldTrimmed(anim, "offsets");
                    if (animObj != null && offsets != null) {
                        var name = Std.string(animObj).trim();
                        var off:Array<Dynamic> = cast offsets;
                        if (name != "null" && name != "" && off != null && off.length >= 2) {
                            animOffsets.set(name, [Std.int(off[0]), Std.int(off[1])]);
                        }
                    }
                }
            }
        }
        #end
        curAnim = 0;
    }
    
    function getOffset(anim:String):Array<Int> {
        if (!animOffsets.exists(anim)) animOffsets.set(anim, [0, 0]);
        return animOffsets.get(anim);
    }
    
    function playCurrentAnim():Void {
        if (char.animMap != null && char.animMap.keys().hasNext()) {
            var keys = [for (k in char.animMap.keys()) k];
            if (curAnim >= keys.length) curAnim = 0;
            if (curAnim < 0) curAnim = keys.length - 1;
            var animName = keys[curAnim];
            
            if (animName != null) {
                animText.text = "Anim: " + animName + " (" + (curAnim + 1) + "/" + keys.length + ")";
                char.playAnim(animName, true);
                ghostChar.playAnim(animName, true);
            } else {
                animText.text = "Anim: idle (Fallback)";
                char.playAnim('idle', true);
                ghostChar.playAnim('idle', true);
            }
        } else {
            animText.text = "Anim: idle (No anims loaded)";
            char.playAnim('idle', true);
            ghostChar.playAnim('idle', true);
        }
    }
    
    override public function update(delta:Int):Void {
        super.update(delta);
        
        if (HID.keyPressed(HIDKey.B)) {
            CitroG.switchState(new EditorMenuState());
            return;
        }
        
        if (HID.keyPressed(HIDKey.L)) { curAnim--; playCurrentAnim(); }
        if (HID.keyPressed(HIDKey.R)) { curAnim++; playCurrentAnim(); }
        
        var currentAnimName = animText.text.split(": ")[1].split(" (")[0];
        var offset = getOffset(currentAnimName);
        var moveSpeed = HID.keyHeld(HIDKey.SELECT) ? 10 : 1;
        
        if (HID.keyHeld(HIDKey.LEFT)) offset[0] -= moveSpeed;
        if (HID.keyHeld(HIDKey.RIGHT)) offset[0] += moveSpeed;
        if (HID.keyHeld(HIDKey.UP)) offset[1] -= moveSpeed;
        if (HID.keyHeld(HIDKey.DOWN)) offset[1] += moveSpeed;
        
        animOffsets.set(currentAnimName, offset);
        offsetText.text = "Offset: [" + offset[0] + ", " + offset[1] + "]";
        
        if (HID.keyPressed(HIDKey.Y)) saveCharacter();
        if (HID.keyPressed(HIDKey.X)) loadCharacter();
        
        char.update();
        ghostChar.x = char.x;
        ghostChar.y = char.y;
    }
    
    function saveCharacter():Void {
        var kb = new SWKBDHandler(SWKBDType.QWERTY, 1, 64);
        kb.hintText = "Enter filename (without .json)";
        kb.initialText = daAnim;
        var filename = kb.display();
        if (filename != null && filename.length > 0) {
            var path = "sdmc:/FNF/characters/" + filename + ".json";
            #if sys
            if (!FileSystem.isDirectory("sdmc:/FNF/characters/")) FileSystem.createDirectory("sdmc:/FNF/characters/");
            
            var anims = [];
            for (key in animOffsets.keys()) {
                anims.push({anim: key, name: key, fps: 24, loop: false, indices: [], offsets: animOffsets.get(key)});
            }
            var json = {
                animations: anims, 
                image: "characters/" + daAnim, 
                scale: 1, 
                sing_duration: 4, 
                healthicon: daAnim, 
                position: [0, 0], 
                camera_position: [0, 0], 
                flip_x: false, 
                no_antialiasing: false, 
                healthbar_colors: [255, 255, 255]
            };
            File.saveContent(path, Json.stringify(json, "\t"));
            #end
        }
    }
    
    function loadCharacter():Void {
        var kb = new SWKBDHandler(SWKBDType.QWERTY, 1, 64);
        kb.hintText = "Enter filename to load";
        var filename = kb.display();
        if (filename != null && filename.length > 0) {
            loadCharacterVisuals(filename);
            playCurrentAnim();
        }
    }
}