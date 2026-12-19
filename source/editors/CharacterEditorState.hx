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

class CharacterEditorState extends MusicBeatState {
    public var char:Character;
    public var ghostChar:Character;
    public var infoText:CitroText;
    public var animText:CitroText;
    public var offsetText:CitroText;
    
    public var curAnim:Int = 0;
    public var daAnim:String = "bf";
    public var animOffsets:Map<String, Array<Int>> = new Map();
    public var currentAnimName:String = "idle";
    public var editMode:Int = 0;
    public var modeText:CitroText;
    static inline var MODE_OFFSET:Int = 0;
    static inline var MODE_SCALE:Int = 1;
    static inline var MODE_POSITION:Int = 2;
    static inline var MODE_FLIP:Int = 3;
    public var stageBg:CitroSprite;
    public var stageFront:CitroSprite;

    override public function create():Void {
        super.create();
        setMusic(Paths.music('freakyMenu'), 1.0, true);

        stageBg = new CitroSprite(0, 0);
        stageBg.loadGraphic(Paths.image('stageback'));
        stageBg.scale.set(0.5, 0.5);
        CitroG.state.members.push(stageBg);
            
        stageFront = new CitroSprite(0, -140);
        stageFront.loadGraphic(Paths.image('stagefront'));
        stageFront.scale.set(0.55, 0.55);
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

        modeText = new CitroText(20, 110, "Mode: Offset");
        modeText.scale.set(0.5, 0.5);
        CitroG.state.members.push(modeText);
        
        var helpText = new CitroText(0, CitroG.HEIGHT - 25, "L/R: Anim | D-Pad: Edit | START: Mode | A: Reset | Select: 10x | Y: Save | X: Load | B: Back");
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
        var modPath = Paths.resolve('characters/' + daAnim + '.json');
        
        animOffsets = new Map();
        #if sys
        var data:Dynamic = null;
        if (FileSystem.exists(sdmcPath)) {
            data = JsonUtil.loadJson(sdmcPath);
        } else if (modPath != null) {
            data = JsonUtil.loadJson(modPath);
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
        var keys = [for (k in char.animMap.keys()) k];
        if (keys.length == 0) {
            keys = ["idle", "singLEFT", "singDOWN", "singUP", "singRIGHT", "hey"];
        }
        if (curAnim >= keys.length) curAnim = 0;
        if (curAnim < 0) curAnim = keys.length - 1;
        var animName = keys[curAnim];
        currentAnimName = animName;
        animText.text = "Anim: " + animName + " (" + (curAnim + 1) + "/" + keys.length + ")";
        var offset = getOffset(animName);
        char.addOffset(animName, offset[0], offset[1]);
        char.playAnim(animName, true);
        char.looped = true;
        ghostChar.playAnim(animName, true);
        ghostChar.looped = true;
    }
    
    override public function update(delta:Int):Void {
        super.update(delta);
        
        if (HID.keyPressed(HIDKey.B)) {
            CitroG.switchState(new EditorMenuState());
            return;
        }
        
        if (HID.keyPressed(HIDKey.L)) { curAnim--; playCurrentAnim(); }
        if (HID.keyPressed(HIDKey.R)) { curAnim++; playCurrentAnim(); }
        
        if (HID.keyPressed(HIDKey.START)) {
            editMode = (editMode + 1) % 4;
            modeText.text = "Mode: " + ["Offset", "Scale", "Position", "Flip"][editMode];
        }

        var offset = getOffset(currentAnimName);
        var moveSpeed = HID.keyHeld(HIDKey.SELECT) ? 10 : 1;

        switch (editMode) {
            case MODE_OFFSET:
                if (HID.keyHeld(HIDKey.LEFT)) offset[0] -= moveSpeed;
                if (HID.keyHeld(HIDKey.RIGHT)) offset[0] += moveSpeed;
                if (HID.keyHeld(HIDKey.UP)) offset[1] -= moveSpeed;
                if (HID.keyHeld(HIDKey.DOWN)) offset[1] += moveSpeed;
                animOffsets.set(currentAnimName, offset);
                char.addOffset(currentAnimName, offset[0], offset[1]);
                char.playAnim(currentAnimName, true);
                char.looped = true;
                offsetText.text = "Offset: [" + offset[0] + ", " + offset[1] + "]";
            case MODE_SCALE:
                var s:Float = char.scale.x;
                if (HID.keyHeld(HIDKey.LEFT)) s -= 0.01 * moveSpeed;
                if (HID.keyHeld(HIDKey.RIGHT)) s += 0.01 * moveSpeed;
                s = Math.max(0.1, s);
                char.scale.set(s, s);
                ghostChar.scale.set(s, s);
                offsetText.text = "Scale: " + Std.int(s * 100) / 100;
            case MODE_POSITION:
                if (HID.keyHeld(HIDKey.LEFT)) char.x -= moveSpeed;
                if (HID.keyHeld(HIDKey.RIGHT)) char.x += moveSpeed;
                if (HID.keyHeld(HIDKey.UP)) char.y -= moveSpeed;
                if (HID.keyHeld(HIDKey.DOWN)) char.y += moveSpeed;
                offsetText.text = "Pos: [" + Math.round(char.x) + ", " + Math.round(char.y) + "]";
            case MODE_FLIP:
                if (HID.keyPressed(HIDKey.LEFT) || HID.keyPressed(HIDKey.RIGHT)) {
                    char.flipX = !char.flipX;
                    ghostChar.flipX = !ghostChar.flipX;
                }
                offsetText.text = "Flip X: " + char.flipX;
        }

        if (HID.keyPressed(HIDKey.A)) resetMode();
        
        if (HID.keyPressed(HIDKey.Y)) saveCharacter();
        if (HID.keyPressed(HIDKey.X)) loadCharacter();
        
        char.update();
        ghostChar.x = char.x;
        ghostChar.y = char.y;
    }
    
    function resetMode():Void {
        switch (editMode) {
            case MODE_OFFSET:
                animOffsets.set(currentAnimName, [0, 0]);
                char.addOffset(currentAnimName, 0, 0);
                char.playAnim(currentAnimName, true);
                char.looped = true;
            case MODE_SCALE:
                char.scale.set(0.6, 0.6);
                ghostChar.scale.set(0.6, 0.6);
            case MODE_POSITION:
                char.x = CitroG.WIDTH / 2;
                char.y = 160;
            case MODE_FLIP:
                char.flipX = false;
                ghostChar.flipX = false;
        }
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
                scale: char.scale.x, 
                sing_duration: 4, 
                healthicon: daAnim, 
                position: [Math.round(char.x - CitroG.WIDTH / 2), Math.round(char.y - 160)], 
                camera_position: [0, 0], 
                flip_x: char.flipX, 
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