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

typedef DialogueLine = {
    var portrait:String;
    var text:String;
    var boxState:String;
    var speed:Float;
    var sound:String;
}

class DialogueEditorState extends MusicBeatState {
    public var dialogueLines:Array<DialogueLine> = [];
    public var curSelected:Int = 0;
    public var infoText:CitroText;
    public var charText:CitroText;
    public var textPreview:CitroText;

    override public function create():Void {
        super.create();
        setMusic('romfs:/assets/music/freakyMenu.cwav', 1.0, true);

        var bg = new CitroSprite(0, 0);
        bg.loadGraphic('romfs:/assets/images/menuBG.t3x');
        bg.scale.set(0.5, 0.5);
        bg.screenCenter();
        CitroG.state.members.push(bg);

        var bgbottom = new CitroSprite(0, 0);
        bgbottom.loadGraphic('romfs:/assets/images/menuBG.t3x');
        bgbottom.scale.set(0.5, 0.5);
        bgbottom.bottom = true;
        bgbottom.screenCenter();
        CitroG.state.members.push(bgbottom);
        
        dialogueLines.push({portrait: "bf", text: "Beep bop skdoo bep", boxState: "normal", speed: 0.05, sound: ""});
        
        infoText = new CitroText(10, 10, "Line: 1/1");
        infoText.scale.set(0.5, 0.5);
        CitroG.state.members.push(infoText);
        
        charText = new CitroText(10, 35, "Char: bf");
        charText.scale.set(0.5, 0.5);
        CitroG.state.members.push(charText);
        
        textPreview = new CitroText(10, 60, "Text: Beep bop skdoo bep");
        textPreview.scale.set(0.4, 0.4);
        CitroG.state.members.push(textPreview);
        
        var helpText = new CitroText(0, CitroG.HEIGHT - 25, "A: Edit Text | L/R: Change Line | Y: Save | X: Load | B: Back");
        helpText.alignment = LEFT;
        helpText.screenCenter(X);
        helpText.scale.set(0.4, 0.4);
        CitroG.state.members.push(helpText);
        
        updateDisplay();
    }
    
    function updateDisplay():Void {
        var line = dialogueLines[curSelected];
        infoText.text = "Line: " + (curSelected + 1) + "/" + dialogueLines.length;
        charText.text = "Char: " + line.portrait;
        textPreview.text = "Text: " + line.text;
    }

    override public function update(delta:Int):Void {
        super.update(delta);
        
        if (HID.keyPressed(HIDKey.B)) {
            CitroG.switchState(new EditorMenuState());
            return;
        }
        
        if (HID.keyPressed(HIDKey.L)) {
            curSelected--;
            if (curSelected < 0) curSelected = dialogueLines.length - 1;
            updateDisplay();
        }
        if (HID.keyPressed(HIDKey.R)) {
            curSelected++;
            if (curSelected >= dialogueLines.length) curSelected = 0;
            updateDisplay();
        }
        
        if (HID.keyPressed(HIDKey.A)) editCurrentLine();
        if (HID.keyPressed(HIDKey.Y)) saveDialogue();
        if (HID.keyPressed(HIDKey.X)) loadDialogue();
    }
    
    function editCurrentLine():Void {
        var line = dialogueLines[curSelected];
        var kb = new SWKBDHandler(SWKBDType.NORMAL, 2, 256);
        kb.hintText = "Enter dialogue text";
        kb.initialText = line.text;
        kb.buttonData[0] = {input: "Cancel", buttonWillSubmit: false};
        kb.buttonData[1] = {input: "OK", buttonWillSubmit: true};
        
        var result = kb.display();
        if (result != null && result.length > 0) {
            line.text = result;
            updateDisplay();
        }
    }
    
    function saveDialogue():Void {
        var kb = new SWKBDHandler(SWKBDType.QWERTY, 1, 64);
        kb.hintText = "Enter filename (without .json)";
        kb.initialText = "dialogue";
        var filename = kb.display();
        if (filename != null && filename.length > 0) {
            var path = "sdmc:/FNF/dialogue/" + filename + ".json";
            #if sys
            if (!FileSystem.isDirectory("sdmc:/FNF/dialogue/")) FileSystem.createDirectory("sdmc:/FNF/dialogue/");
            File.saveContent(path, Json.stringify({dialogue: dialogueLines}, "\t"));
            #end
        }
    }
    
    function loadDialogue():Void {
        var kb = new SWKBDHandler(SWKBDType.QWERTY, 1, 64);
        kb.hintText = "Enter filename to load";
        var filename = kb.display();
        if (filename != null && filename.length > 0) {
            var path = "sdmc:/FNF/dialogue/" + filename + ".json";
            #if sys
            if (FileSystem.exists(path)) {
                var data = Json.parse(File.getContent(path));
                if (data.dialogue != null) {
                    dialogueLines = cast data.dialogue;
                    curSelected = 0;
                    updateDisplay();
                }
            }
            #end
        }
    }
}