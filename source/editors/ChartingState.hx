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
import backend.JsonUtil;
import backend.Song;
import objects.Section.SwagSection;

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
    var helpText:CitroText;
    var sectionText:CitroText;
    var fnfColors:Array<Int> = [0xFF9271FD, 0xFF00FFFF, 0xFF12FA05, 0xFFFF0000, 0xFFFFFF00];

    var sectionMode:Bool = false;
    var sectionButton:CitroButton;
    var pendingAction:String = null;
    var skipFrames:Int = 0;

    var undoStack:Array<{notes:Array<SwagSection>, events:Array<Dynamic>}> = [];

    override public function create():Void {
        super.create();
        setMusic(Paths.music('freakyMenu'), 1.0, true);

        if (PlayState.SONG == null) {
            _song = new Song(150, [], "bf", "dad", "gf", "stage", "NOTE_assets", true, [], "tutorial");
            _song.notes.push(section());
        } else {
            _song = PlayState.SONG;
            if (_song.notes.length == 0) _song.notes.push(section());
        }
        if (_song.events == null) _song.events = [];

        cam = new CitroCamera(false);
        cam.bottom = false;
        cam.lerp = 0.2;
        add(cam);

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

        infoText = text(20, 10, "", 0.45, false);
        sectionText = text(20, 26, "", 0.35, false);

        button(4, 4, 100, 26, "Test", 'test');
        button(110, 4, 100, 26, "Save", 'save');
        button(216, 4, 100, 26, "Undo", 'undo');
        sectionButton = button(4, 34, 100, 26, "Section", 'section');
        button(216, 34, 100, 26, "Back", 'back');
        helpText = text(8, 70, "", 0.32, true);
        text(8, 176, "Section mode: A mustHit  B gf  X altAnim  Y BPM", 0.3, true);
        text(8, 194, "L add section  R delete section", 0.3, true);

        updateHelp();
        updateDisplay();
    }

    function section():SwagSection {
        return {
            sectionNotes: [], mustHitSection: true, typeOfSection: 0, sectionBeats: 4.0,
            gfSection: false, changeBPM: false, bpm: 150.0, altAnim: false
        };
    }

    function text(x:Float, y:Float, t:String, scale:Float, bottomScreen:Bool):CitroText {
        final label:CitroText = new CitroText(x, y, t);
        label.alignment = LEFT;
        label.scale.set(scale, scale);
        label.bottom = bottomScreen;
        add(label);
        return label;
    }

    function button(x:Float, y:Float, w:Float, h:Float, label:String, action:String):CitroButton {
        final b:CitroButton = new CitroButton(x, y, w, h, label, function() pendingAction = action);
        b.bottom = true;
        add(b);
        return b;
    }

    function sectionBpm(sec:Int):Float {
        if (sec >= 0 && sec < _song.notes.length) {
            final s:SwagSection = _song.notes[sec];
            if (s.changeBPM && s.bpm > 0) return s.bpm;
        }
        return _song.bpm > 0 ? _song.bpm : 150;
    }

    function sectionStart(sec:Int):Float {
        var total:Float = 0;
        for (i in 0...sec) {
            if (i >= _song.notes.length) break;
            final s:SwagSection = _song.notes[i];
            final beats:Float = s.sectionBeats > 0 ? s.sectionBeats : 4.0;
            total += (60000 / sectionBpm(i)) * beats;
        }
        return total;
    }

    function stepSize():Float {
        return 60000 / sectionBpm(curSec) / 4;
    }

    function updateHelp():Void {
        if (sectionMode) {
            helpText.text = "[SECTION] A mustHit  B gf  X altAnim  Y BPM";
        } else {
            helpText.text = "UP/DOWN time  LEFT/RIGHT lane  L/R section\nA add  B delete  X sustain  Y save  START playtest";
        }
    }

    function updateDisplay():Void {
        for (spr in noteSprites) {
            cam.members.remove(spr);
            spr.destroy();
        }
        noteSprites = [];

        final startX:Float = 100.0;
        if (curSec < _song.notes.length) {
            final sec:SwagSection = _song.notes[curSec];
            for (noteData in sec.sectionNotes) {
                final time:Float = noteData[0];
                final lane:Int = Std.int(noteData[1]);
                final color:Int = fnfColors[lane < 0 || lane > 3 ? 4 : lane];
                final spr = new CitroSprite(startX + ((lane < 0 ? 4 : lane) * 40), 180 - ((time - strumTime) / 10));
                spr.bottom = false;
                spr.makeGraphic(30, 10, color);
                cam.add(spr);
                noteSprites.push(spr);
            }
            for (ev in _song.events) {
                final time:Float = ev[0];
                final spr = new CitroSprite(startX + 160, 180 - ((time - strumTime) / 10));
                spr.bottom = false;
                spr.makeGraphic(30, 8, 0xFF00FF00);
                cam.add(spr);
                noteSprites.push(spr);
            }
        }

        cursorSprite.x = 100.0 + (curLane * 40);
        cursorSprite.y = 180;

        final sec:SwagSection = curSec < _song.notes.length ? _song.notes[curSec] : null;
        infoText.text = "Sec: " + curSec + "/" + (_song.notes.length - 1) +
            " | Time: " + Math.round(strumTime) + "ms" +
            " | Lane: " + (curLane < 4 ? ["L", "D", "U", "R"][curLane] : "EVT");
        if (sec != null) {
            sectionText.text = "mustHit: " + sec.mustHitSection + "  gf: " + sec.gfSection +
                "  alt: " + sec.altAnim + "  bpm: " + Math.round(sectionBpm(curSec)) +
                "  events: " + _song.events.length;
        }
        sectionButton.label.text = sectionMode ? "Section ON" : "Section";
    }

    function pushUndo():Void {
        undoStack.push({notes: copySections(_song.notes), events: copyEvents(_song.events)});
        if (undoStack.length > 16) undoStack.shift();
    }

    function undo():Void {
        if (undoStack.length == 0) return;
        final snap = undoStack.pop();
        _song.notes = snap.notes;
        _song.events = snap.events;
        if (curSec >= _song.notes.length) curSec = _song.notes.length - 1;
        updateDisplay();
    }

    function copySections(src:Array<SwagSection>):Array<SwagSection> {
        final out:Array<SwagSection> = [];
        for (s in src) {
            final notes:Array<Array<Dynamic>> = [];
            for (n in s.sectionNotes) notes.push(n.copy());
            out.push({
                sectionNotes: notes, mustHitSection: s.mustHitSection, typeOfSection: s.typeOfSection,
                sectionBeats: s.sectionBeats, gfSection: s.gfSection, changeBPM: s.changeBPM,
                bpm: s.bpm, altAnim: s.altAnim
            });
        }
        return out;
    }

    function copyEvents(src:Array<Dynamic>):Array<Dynamic> {
        final out:Array<Dynamic> = [];
        for (e in src) {
            final arr:Array<Dynamic> = cast e;
            out.push(arr.copy());
        }
        return out;
    }

    override public function update(delta:Int):Void {
        super.update(delta);

        if (pendingAction != null) {
            final action:String = pendingAction;
            pendingAction = null;
            switch (action) {
                case 'test': startPlaytest();
                case 'save': saveChart();
                case 'undo': undo();
                case 'section': sectionMode = !sectionMode; updateHelp(); updateDisplay();
                case 'back': CitroG.switchState(new EditorMenuState());
            }
            return;
        }
        if (skipFrames > 0) {
            skipFrames--;
            return;
        }
        if (CitroG.substate != null) return;

        if (HID.keyPressed(HIDKey.SELECT)) {
            CitroG.switchState(new EditorMenuState());
            return;
        }
        if (HID.keyPressed(HIDKey.START)) {
            startPlaytest();
            return;
        }

        if (sectionMode) {
            if (HID.keyPressed(HIDKey.A)) {
                pushUndo();
                _song.notes[curSec].mustHitSection = !_song.notes[curSec].mustHitSection;
            }
            if (HID.keyPressed(HIDKey.B)) {
                pushUndo();
                _song.notes[curSec].gfSection = !_song.notes[curSec].gfSection;
            }
            if (HID.keyPressed(HIDKey.X)) {
                pushUndo();
                _song.notes[curSec].altAnim = !_song.notes[curSec].altAnim;
            }
            if (HID.keyPressed(HIDKey.Y)) editBpm();
            if (HID.keyPressed(HIDKey.L)) {
                pushUndo();
                _song.notes.insert(curSec + 1, section());
                curSec++;
                strumTime = sectionStart(curSec);
            }
            if (HID.keyPressed(HIDKey.R)) {
                if (_song.notes.length > 1) {
                    pushUndo();
                    _song.notes.remove(_song.notes[curSec]);
                    if (curSec >= _song.notes.length) curSec = _song.notes.length - 1;
                    strumTime = sectionStart(curSec);
                }
            }
            updateDisplay();
            return;
        }

        if (HID.keyPressed(HIDKey.L)) {
            if (curSec > 0) curSec--;
            strumTime = sectionStart(curSec);
            updateDisplay();
        }
        if (HID.keyPressed(HIDKey.R)) {
            if (curSec < _song.notes.length - 1) curSec++;
            else {
                _song.notes.push(section());
                curSec = _song.notes.length - 1;
            }
            strumTime = sectionStart(curSec);
            updateDisplay();
        }

        final step:Float = stepSize();
        if (HID.keyPressed(HIDKey.UP)) {
            strumTime -= step;
            if (strumTime < 0) strumTime = 0;
            updateDisplay();
        }
        if (HID.keyPressed(HIDKey.DOWN)) {
            strumTime += step;
            updateDisplay();
        }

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

    function startPlaytest():Void {
        PlayState.editorMode = true;
        PlayState.SONG = _song;
        CitroG.switchState(new PlayState());
    }

    function addNote():Void {
        if (curSec >= _song.notes.length) return;
        strumTime = Math.round(strumTime / stepSize()) * stepSize();
        pushUndo();
        if (curLane < 4) {
            _song.notes[curSec].sectionNotes.push([strumTime, curLane, 0.0, ""]);
        } else {
            addEvent();
        }
        updateDisplay();
    }

    function addEvent():Void {
        final kb:SWKBDHandler = new SWKBDHandler(SWKBDType.QWERTY, 1, 32);
        kb.hintText = "Event name (Hey!, Change Character, ...)";
        kb.initialText = "Hey!";
        final name:String = kb.display();
        skipFrames = 6;
        if (name == null || name.length == 0) return;

        final kb2:SWKBDHandler = new SWKBDHandler(SWKBDType.QWERTY, 1, 64);
        kb2.hintText = "value1,value2";
        kb2.initialText = "";
        final values:String = kb2.display();
        skipFrames = 6;

        var v1:String = "";
        var v2:String = "";
        if (values != null) {
            final parts:Array<String> = values.split(',');
            if (parts.length > 0) v1 = parts[0];
            if (parts.length > 1) v2 = parts[1];
        }
        _song.events.push([strumTime, -1, name, v1, v2]);
    }

    function deleteNote():Void {
        if (curSec >= _song.notes.length) return;
        pushUndo();
        if (curLane < 4) {
            var i:Int = _song.notes[curSec].sectionNotes.length - 1;
            while (i >= 0) {
                final note:Array<Dynamic> = _song.notes[curSec].sectionNotes[i];
                final noteLane:Int = Std.int(note[1]);
                if (Math.abs(note[0] - strumTime) < stepSize() / 2 && (noteLane < 0 ? 4 : noteLane) == curLane) {
                    _song.notes[curSec].sectionNotes.remove(note);
                    break;
                }
                i--;
            }
        } else {
            var i:Int = _song.events.length - 1;
            while (i >= 0) {
                if (Math.abs(_song.events[i][0] - strumTime) < stepSize() / 2) {
                    _song.events.remove(_song.events[i]);
                    break;
                }
                i--;
            }
        }
        updateDisplay();
    }

    function toggleSustain():Void {
        if (curSec >= _song.notes.length || curLane >= 4) return;
        pushUndo();
        for (note in _song.notes[curSec].sectionNotes) {
            if (Math.abs(note[0] - strumTime) < stepSize() / 2 && note[1] == curLane) {
                note[2] = note[2] > 0 ? 0.0 : 500.0;
                break;
            }
        }
        updateDisplay();
    }

    function editBpm():Void {
        final kb:SWKBDHandler = new SWKBDHandler(SWKBDType.QWERTY, 1, 12);
        kb.hintText = "Section BPM";
        kb.initialText = Std.string(sectionBpm(curSec));
        final result:String = kb.display();
        skipFrames = 6;
        if (result == null) return;
        final value:Float = Std.parseFloat(result);
        if (Math.isNaN(value) || value <= 0) return;
        pushUndo();
        _song.notes[curSec].bpm = value;
        _song.notes[curSec].changeBPM = value != _song.bpm;
        updateDisplay();
    }

    function saveChart():Void {
        final kb:SWKBDHandler = new SWKBDHandler(SWKBDType.QWERTY, 1, 64);
        kb.hintText = "Enter chart name (without .json)";
        kb.initialText = _song.songNameLower != null ? _song.songNameLower : "chart";
        final filename:String = kb.display();
        skipFrames = 6;

        if (filename != null && filename.length > 0) {
            final path:String = "sdmc:/FNF/charts/" + filename + ".json";
            #if sys
            if (!FileSystem.isDirectory("sdmc:/FNF/charts/")) FileSystem.createDirectory("sdmc:/FNF/charts/");
            final eventsOut:Array<Dynamic> = [];
            for (ev in _song.events) eventsOut.push([ev[0], [[ev[2], ev[3], ev[4]]]]);
            final jsonOutput = {
                song: {
                    bpm: _song.bpm, needsVoices: _song.needsVoices, player1: _song.player1,
                    player2: _song.player2, gfVersion: _song.gfVersion, stage: _song.stage,
                    arrowSkin: _song.arrowSkin, notes: _song.notes, events: eventsOut
                }
            };
            File.saveContent(path, Json.stringify(jsonOutput, "\t"));
            #end
        }
    }
}
