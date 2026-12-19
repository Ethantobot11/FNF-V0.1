package editors;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import citro.object.CitroCamera;
import citro.object.CitroButton;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import haxe3ds.applet.SWKBD.SWKBDHandler;
import haxe3ds.applet.SWKBD.SWKBDType;
import sys.io.File;
import sys.FileSystem;
import haxe.Json;
import JsonUtil;
import Song;
import Section.SwagSection;

class ChartingState extends MusicBeatState {
    public var _song:Song;
    public var curSec:Int = 0;
    public var strumTime:Float = 0;
    public var curLane:Int = 0;
    
    public var infoText:CitroText;
    public var gridLines:Array<CitroSprite> = [];
    public var noteSprites:Array<CitroSprite> = [];
    public var strumLine:CitroSprite;
    public var cam:CitroCamera;
    public var cursorSprite:CitroSprite;
    public var backButton:CitroButton;
    var fnfColors:Array<Int> = [0xFF9271FD, 0xFF00FFFF, 0xFF12FA05, 0xFFFF0000, 0xFFFFFF00];

    override public function create():Void {
        super.create();
        setMusic(Paths.music('freakyMenu'), 1.0, true);

        if (PlayState.SONG == null) {
            _song = new Song(150, [], "bf", "dad", "gf", "stage", "NOTE_assets", true, [], "tutorial");
            _song.notes.push({
                sectionNotes: [], mustHitSection: true, typeOfSection: 0, sectionBeats: 4.0,
                gfSection: false, changeBPM: false, bpm: 150.0, altAnim: false
            });
        } else {
            _song = PlayState.SONG;
        }
        
        cam = new CitroCamera(false);
        cam.bottom = false;
        cam.lerp = 0.2;
        CitroG.state.members.push(cam);
        
        infoText = new CitroText(20, 10, "Sec: 0 | Time: 0ms | Lane: 0");
        infoText.bottom = true;
        infoText.scale.set(0.5, 0.5);
        CitroG.state.members.push(infoText);
        
        var helpText = new CitroText(0, 215, "UD: Time | LR: Lane | A: Add | B: Del | X: Sustain | Y: Save | START: Test | SELECT: Back");
        helpText.bottom = true;
        helpText.alignment = LEFT;
        helpText.screenCenter(X);
        helpText.scale.set(0.4, 0.4);
        CitroG.state.members.push(helpText);
        backButton = new CitroButton(10, 190, 100, 30, "BACK", function() {
            CitroG.switchState(new EditorMenuState());
        });
        backButton.bottom = true;
        CitroG.state.members.push(backButton);

        var startX:Float = 100.0;
        strumLine = new CitroSprite(startX, 180);
        strumLine.bottom = false;
        strumLine.makeGraphic(200, 2, 0xFFFFFFFF);
        cam.add(strumLine);

        cursorSprite = new CitroSprite(startX, 180);
        cursorSprite.bottom = false;
        cursorSprite.makeGraphic(40, 20, 0x66FFFFFF);
        cam.add(cursorSprite);

        for (i in 0...5) {
            var line = new CitroSprite(startX + (i * 40), 50);
            line.bottom = false;
            line.makeGraphic(2, 130, 0xFF444444);
            cam.add(line);
            gridLines.push(line);
        }
        
        updateDisplay();
    }
    
    function updateDisplay():Void {
        for (spr in noteSprites) {
            cam.members.remove(spr);
            spr.destroy();
        }
        noteSprites = [];
        
        var startX:Float = 100.0;
        if (curSec < _song.notes.length) {
            var sec = _song.notes[curSec];
            for (noteData in sec.sectionNotes) {
                var time:Float = noteData[0];
                var lane:Int = noteData[1];
                var color:Int = fnfColors[lane < 4 ? lane : 4];
                
                var spr = new CitroSprite(startX + (lane * 40), 180 - ((time - strumTime) / 10)); 
                spr.bottom = false;
                spr.makeGraphic(30, 10, color);
                cam.add(spr);
                noteSprites.push(spr);
            }
        }
        
        cursorSprite.x = 100.0 + (curLane * 40);
        cursorSprite.y = 180;
        
        infoText.text = "Sec: " + curSec + "/" + (_song.notes.length - 1) + 
                        " | Time: " + Math.round(strumTime) + "ms" + 
                        " | Lane: " + (curLane < 4 ? ["L", "D", "U", "R"][curLane] : "EVT");
    }

    override public function update(delta:Int):Void {
        super.update(delta);
        if (HID.keyPressed(HIDKey.SELECT)) {
            CitroG.switchState(new EditorMenuState());
            return;
        }
        
        if (HID.keyPressed(HIDKey.START)) {
            editors.EditorPlayState.SONG = _song;
            editors.EditorPlayState.startPos = strumTime;
            CitroG.switchState(new editors.EditorPlayState());
            return;
        }
        
        if (HID.keyPressed(HIDKey.L)) {
            if (curSec > 0) { curSec--; strumTime = 0; updateDisplay(); }
        }
        if (HID.keyPressed(HIDKey.R)) {
            if (curSec < _song.notes.length - 1) { curSec++; strumTime = 0; updateDisplay(); }
            else {
                _song.notes.push({
                    sectionNotes: [], mustHitSection: true, typeOfSection: 0, sectionBeats: 4.0,
                    gfSection: false, changeBPM: false, bpm: 150.0, altAnim: false
                });
                curSec = _song.notes.length - 1;
                strumTime = 0;
                updateDisplay();
            }
        }

        if (HID.keyHeld(HIDKey.UP)) strumTime -= 10;
        if (HID.keyHeld(HIDKey.DOWN)) strumTime += 10;
        if (strumTime < 0) strumTime = 0;
        
        if (HID.keyPressed(HIDKey.LEFT)) {
            curLane--;
            if (curLane < 0) curLane = 4;
            updateDisplay();
        }
        if (HID.keyPressed(HIDKey.RIGHT)) {
            curLane++;
            if (curLane > 4) curLane = 0;
            updateDisplay();
        }
        
        if (HID.keyPressed(HIDKey.A)) addNote();
        if (HID.keyPressed(HIDKey.B)) deleteNote();
        if (HID.keyPressed(HIDKey.X)) toggleSustain();
        if (HID.keyPressed(HIDKey.Y)) saveChart();
    }
    
    function addNote():Void {
        if (curSec >= _song.notes.length) return;
        var step:Float = 60000 / (_song.bpm > 0 ? _song.bpm : 150) / 4;
        strumTime = Math.round(strumTime / step) * step;
        if (curLane < 4) {
            _song.notes[curSec].sectionNotes.push([strumTime, curLane, 0.0, ""]);
        } else {
            _song.notes[curSec].sectionNotes.push([strumTime, -1, 0.0, "Hey!"]);
        }
        updateDisplay();
    }
    
    function deleteNote():Void {
        if (curSec >= _song.notes.length) return;
        var i = _song.notes[curSec].sectionNotes.length - 1;
        while (i >= 0) {
            var note = _song.notes[curSec].sectionNotes[i];
            var noteLane = note[1] == -1 ? 4 : note[1];
            if (Math.abs(note[0] - strumTime) < 20 && noteLane == curLane) {
                _song.notes[curSec].sectionNotes.remove(note);
                break;
            }
            i--;
        }
        updateDisplay();
    }
    
    function toggleSustain():Void {
        if (curSec >= _song.notes.length || curLane >= 4) return;
        for (note in _song.notes[curSec].sectionNotes) {
            if (Math.abs(note[0] - strumTime) < 20 && note[1] == curLane) {
                note[2] = note[2] > 0 ? 0.0 : 500.0;
                break;
            }
        }
        updateDisplay();
    }
    
    function saveChart():Void {
        var kb = new SWKBDHandler(SWKBDType.QWERTY, 1, 64);
        kb.hintText = "Enter chart name (without .json)";
        kb.initialText = _song.songNameLower != null ? _song.songNameLower : "chart";
        var filename = kb.display();
        
        if (filename != null && filename.length > 0) {
            var path = "sdmc:/FNF/charts/" + filename + ".json";
            #if sys
            if (!FileSystem.isDirectory("sdmc:/FNF/charts/")) FileSystem.createDirectory("sdmc:/FNF/charts/");
            var jsonOutput = {
                song: {
                    bpm: _song.bpm, needsVoices: _song.needsVoices, player1: _song.player1,
                    player2: _song.player2, gfVersion: _song.gfVersion, stage: _song.stage,
                    arrowSkin: _song.arrowSkin, notes: _song.notes
                }
            };
            File.saveContent(path, Json.stringify(jsonOutput, "\t"));
            #end
        }
    }
}