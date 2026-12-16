package editors;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroCamera;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.backend.CitroSound;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import Controls;
import Song;
import Character;
import Note;
import StrumNote;
import NoteSplash;
import StageData;

class EditorPlayState extends MusicBeatState {
    public static var instance:EditorPlayState;
    public static var SONG:Song = null;
    public static var startPos:Float = 0;

    public var boyfriend:Character;
    public var dad:Character;
    public var gf:Character;
    public var notes:Array<Note> = [];
    public var unspawnNotes:Array<Note> = [];
    public var strumLineNotes:Array<StrumNote> = [];
    public var noteSplashes:Array<NoteSplash> = [];
    public var eventNotes:Array<Dynamic> = [];
    public var notePool:Array<Note> = [];

    public var stageData:StageData.StageFile;
    public var cam:CitroCamera;
    public var camTargetX:Float = 0;
    public var camTargetY:Float = 0;
    public var camCurrentX:Float = 0;
    public var camCurrentY:Float = 0;
    public var currentSection:Int = 0;
    public var songSpeed:Float = 1.0;
    public var playbackRate:Float = 1.0;

    public var songPosition:Float = 0;
    public var startedCountdown:Bool = false;
    public var generatedMusic:Bool = false;
    public var bpm:Float = 150;
    public var crochet:Float;
    public var songLength:Float = 0;
    
    //public var controls:Controls;
    public var hitsText:CitroText;
    public var missesText:CitroText;
    public var sectionText:CitroText;
    public var songHits:Int = 0;
    public var songMisses:Int = 0;
    public var instSound:CitroSound;
    public var voicesSound:CitroSound;
    public var musicStarted:Bool = false;
    public var stageBg:CitroSprite;
    public var stageFront:CitroSprite;

    override public function create():Void {
        instance = this;
        controls = new Controls();
        if (SONG == null) SONG = Song.loadFromJson('tutorial', 'tutorial');
        bpm = SONG.bpm;
        crochet = 60000 / bpm; 
        
        var stageName:String = SONG.stage != null && SONG.stage.length > 0 ? SONG.stage : 'stage';
        stageData = StageData.getStageFile(stageName);
        
        cam = new CitroCamera(false);
        cam.lerp = 0.1;
        cam.zoom = stageData.defaultZoom;
        CitroG.state.members.push(cam);

        if (stageName == 'stage') {
            stageBg = new CitroSprite(0, 0);
            stageBg.loadGraphic('romfs:/assets/images/stageback.t3x');
            stageBg.scale.set(0.5, 0.5);
            cam.add(stageBg);
            
            stageFront = new CitroSprite(0, -140);
            stageFront.loadGraphic('romfs:/assets/images/stagefront.t3x');
            stageFront.scale.set(0.55, 0.55);
            cam.add(stageFront);
        }
        
        gf = new Character(stageData.girlfriend[0], stageData.girlfriend[1], SONG.gfVersion);
        dad = new Character(stageData.opponent[0], stageData.opponent[1], SONG.player2);
        boyfriend = new Character(stageData.boyfriend[0], stageData.boyfriend[1], SONG.player1);
        
        cam.add(gf);
        cam.add(dad);
        cam.add(boyfriend);
        
        camCurrentX = 0;
        camCurrentY = 0;
        moveCamera(false);
        
        parseEvents();
        generateSong();
        generateStaticArrows();
        
        startedCountdown = true;
        songPosition = startPos; 
        
        hitsText = new CitroText(10, 10, "Hits: 0");
        hitsText.bottom = false;
        hitsText.scale.set(0.5, 0.5);
        CitroG.state.members.push(hitsText);
        
        missesText = new CitroText(10, 35, "Misses: 0");
        missesText.bottom = false;
        missesText.scale.set(0.5, 0.5);
        CitroG.state.members.push(missesText);
        
        sectionText = new CitroText(10, 60, "Sec: 0 | Beat: 0 | Step: 0");
        sectionText.bottom = false;
        sectionText.scale.set(0.5, 0.5);
        CitroG.state.members.push(sectionText);
        
        var helpText = new CitroText(0, CitroG.HEIGHT - 25, "Press [B] to return to Chart Editor");
        helpText.bottom = false;
        helpText.alignment = LEFT;
        helpText.screenCenter(X);
        helpText.scale.set(0.4, 0.4);
        CitroG.state.members.push(helpText);
        
        super.create();
    }

    function parseEvents():Void {
        eventNotes = SONG.events.copy();
        eventNotes.sort(function(a, b) {
            var timeA:Float = a[0];
            var timeB:Float = b[0];
            return timeA < timeB ? -1 : (timeA > timeB ? 1 : 0);
        });
    }

    function startMusic():Void {
        var songFolder = 'romfs:/assets/songs/' + SONG.songNameLower + '/';
        instSound = CitroG.sound.play(songFolder + 'Inst.cwav');
        
        if (SONG.needsVoices) {
            var voicesPath = songFolder + 'Voices.cwav';
            #if sys
            if (sys.FileSystem.exists(voicesPath)) {
                voicesSound = CitroG.sound.play(voicesPath);
            } else {
                trace("Voices.cwav not found at " + voicesPath);
            }
            #end
        }

        var lastNoteTime:Float = 0;
        for (section in SONG.notes) {
            for (songNotes in section.sectionNotes) {
                if (songNotes[0] > lastNoteTime) {
                    lastNoteTime = songNotes[0];
                }
            }
        }
        songLength = lastNoteTime > 0 ? lastNoteTime + 5000 : 60000;
    }

    function generateStaticArrows():Void {
        var spacing:Float = 40.0;
        for (i in 0...4) {
            var strum = new StrumNote(10.0 + (i * spacing), 20.0, i, 0);
            strum.scale.set(0.5, 0.5);
            strum.bottom = false;
            strumLineNotes.push(strum);
            CitroG.state.members.push(strum);
        }

        for (i in 0...4) {
            var strum = new StrumNote(230.0 + (i * spacing), 20.0, i, 1);
            strum.scale.set(0.5, 0.5);
            strum.bottom = false;
            strumLineNotes.push(strum);
            CitroG.state.members.push(strum);
        }
    }

    function getNote(strumTime:Float, noteData:Int, mustPress:Bool, player:Int, isSustain:Bool):Note {
        for (n in notePool) {
            if (!n.visible) {
                n.reset(strumTime, noteData, mustPress, player, isSustain);
                return n;
            }
        }
        var newNote = new Note(strumTime, noteData, mustPress, player, isSustain);
        newNote.bottom = false;
        notePool.push(newNote);
        CitroG.state.members.push(newNote); 
        return newNote;
    }

    function generateSong():Void {
        notes = [];
        unspawnNotes = [];
        var stepCrochet:Float = crochet / 4;
        
        for (section in SONG.notes) {
            for (songNotes in section.sectionNotes) {
                var strumTime:Float = songNotes[0];
                var rawNoteData:Float = songNotes[1];
                if (rawNoteData < 0) continue;
                
                var noteData:Int = Std.int(rawNoteData % 4);
                var mustPress:Bool = rawNoteData > 3 ? !section.mustHitSection : section.mustHitSection;
                var player:Int = mustPress ? 1 : 0;
                var susLength:Float = songNotes[2];
                
                var swagNote = getNote(strumTime, noteData, mustPress, player, false);
                swagNote.sustainLength = susLength;
                unspawnNotes.push(swagNote);
                
                if (susLength > 0) {
                    var floorSus:Int = Math.floor(susLength / stepCrochet);
                    if (floorSus > 0) {
                        for (susNote in 0...floorSus + 1) {
                            var sustainTime = strumTime + (stepCrochet * susNote);
                            var isEnd = (susNote == floorSus);
                            
                            var sustainNote = getNote(sustainTime, noteData, mustPress, player, true);
                            sustainNote.isSustainEnd = isEnd;
                            
                            swagNote.tail.push(sustainNote);
                            unspawnNotes.push(sustainNote);
                        }
                    }
                }
            }
        }
        generatedMusic = true;
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        if (startedCountdown) songPosition += elapsed * 1000 * playbackRate;

        if (startedCountdown && songPosition >= 0 && !musicStarted) {
            musicStarted = true;
            startMusic();
        }
        
        var accumulatedTime:Float = 0;
        var curBeat:Int = 0;
        var curStep:Int = 0;
        for (i in 0...SONG.notes.length) {
            var beats = SONG.notes[i].sectionBeats > 0 ? SONG.notes[i].sectionBeats : 4.0;
            var secBpm = (SONG.notes[i].changeBPM && SONG.notes[i].bpm > 0) ? SONG.notes[i].bpm : SONG.bpm;
            var secTime = (60 / secBpm) * 1000 * beats;
            
            if (songPosition < accumulatedTime + secTime) {
                if (currentSection != i) {
                    currentSection = i;
                    if (SONG.notes[i].changeBPM && SONG.notes[i].bpm > 0) {
                        bpm = SONG.notes[i].bpm;
                        crochet = 60000 / bpm;
                    }
                    moveCamera(!SONG.notes[i].mustHitSection);
                }
                
                var timeInSection = songPosition - accumulatedTime;
                curBeat = Math.floor(timeInSection / ((60 / secBpm) * 1000));
                curStep = Math.floor(timeInSection / ((60 / secBpm) * 1000 / 4));
                break;
            }
            accumulatedTime += secTime;
        }

        var lerpSpeed:Float = 3.5 * stageData.camera_speed * elapsed;
        camCurrentX = camCurrentX + (camTargetX - camCurrentX) * lerpSpeed;
        camCurrentY = camCurrentY + (camTargetY - camCurrentY) * lerpSpeed;
        cam.x = camCurrentX;
        cam.y = camCurrentY;

        while (eventNotes.length > 0 && eventNotes[0][0] <= songPosition) {
            eventNotes.shift();
        }

        var spawnWindow:Float = 1000;
        var maxActive:Int = 40;
        if (unspawnNotes.length > 0 && notes.length < maxActive) {
            while (unspawnNotes.length > 0
                && unspawnNotes[0].strumTime - songPosition < spawnWindow
                && notes.length < maxActive) {
                var note = unspawnNotes.shift();
                notes.push(note);
                note.visible = true;
            }
        }

        if (generatedMusic) {
            var hitThisFrame:Array<Bool> = [false, false, false, false];
            var i = notes.length - 1;
            while (i >= 0) {
                var note = notes[i];
                if (!note.visible) {
                    notes[i] = notes[notes.length - 1];
                    notes.pop();
                    continue;
                }

                note.update();
                if (note.mustPress && checkNotePress(note.noteData) && note.canBeHit(songPosition)) {
                    note.wasGoodHit = true;
                    if (note.noteData >= 0 && note.noteData < 4) hitThisFrame[note.noteData] = true;
                    
                    spawnNoteSplash(note);
                    songHits++;
                    
                    if (boyfriend != null) {
                        var animToPlay = switch(note.noteData) {
                            case 0: "singLEFT"; case 1: "singDOWN"; case 2: "singUP"; case 3: "singRIGHT"; default: "idle";
                        }
                        boyfriend.playAnim(animToPlay, true);
                        boyfriend.heyTimer = 0.6; 
                    }
                    
                    note.visible = false;
                }
                else if (!note.mustPress && note.canBeHit(songPosition)) {
                    note.wasGoodHit = true;
                    
                    if (dad != null) {
                        var animToPlay = switch(note.noteData) {
                            case 0: "singLEFT"; case 1: "singDOWN"; case 2: "singUP"; case 3: "singRIGHT"; default: "idle";
                        }
                        dad.playAnim(animToPlay, true);
                        dad.heyTimer = 0.6;
                    }
                    
                    note.visible = false;
                }
                
                if (note.visible && songPosition > note.strumTime + 350) {
                    if (note.mustPress) songMisses++;
                    note.visible = false;
                }
                i--;
            }

            for (lane in 0...4) {
                var strum = strumLineNotes[lane + 4];
                if (strum == null) continue;
                var held = switch(lane) {
                    case 0: controls.NOTE_LEFT;
                    case 1: controls.NOTE_DOWN;
                    case 2: controls.NOTE_UP;
                    default: controls.NOTE_RIGHT;
                };
                strum.updateStrum(held, hitThisFrame[lane], elapsed);
            }
        }
        
        var j = noteSplashes.length - 1;
        while (j >= 0) {
            if (noteSplashes[j].isDestroyed) {
                CitroG.state.members.remove(noteSplashes[j]);
                noteSplashes.remove(noteSplashes[j]);
            }
            j--;
        }

        hitsText.text = "Hits: " + songHits;
        missesText.text = "Misses: " + songMisses;
        sectionText.text = "Sec: " + currentSection + " | Beat: " + curBeat + " | Step: " + curStep;
        
        if (startedCountdown && songPosition >= songLength) {
            endSong();
            return;
        }

        if (HID.keyPressed(HIDKey.SELECT)) {
            endSong();
            return;
        }

        super.update(delta);
    }

    function checkNotePress(noteData:Int):Bool {
        return switch(noteData) {
            case 0: controls.NOTE_LEFT_P;
            case 1: controls.NOTE_DOWN_P;
            case 2: controls.NOTE_UP_P;
            case 3: controls.NOTE_RIGHT_P;
            default: false;
        }
    }

    function endSong():Void {
        if (instSound != null) instSound.stop();
        if (voicesSound != null) voicesSound.stop();
        CitroG.switchState(new ChartingState());
    }

    public function getStrumIndex(note:Note):Int {
        return note.mustPress ? (note.noteData + 4) : note.noteData;
    }

    public function moveCamera(isDad:Bool):Void {
        if (isDad) {
            var camOff = (dad != null) ? dad.cameraPosition : [0.0, 0.0];
            camTargetX = dad.x + (dad.width * dad.scale.x / 2) + stageData.camera_opponent[0] + camOff[0];
            camTargetY = dad.y + (dad.height * dad.scale.y / 2) + stageData.camera_opponent[1] + camOff[1];
        } else {
            var camOff = (boyfriend != null) ? boyfriend.cameraPosition : [0.0, 0.0];
            camTargetX = boyfriend.x + (boyfriend.width * boyfriend.scale.x / 2) + stageData.camera_boyfriend[0] + camOff[0];
            camTargetY = boyfriend.y + (boyfriend.height * boyfriend.scale.y / 2) + stageData.camera_boyfriend[1] + camOff[1];
        }
    }

    public function spawnNoteSplash(note:Note):Void {
        var strum = strumLineNotes[getStrumIndex(note)];
        if (strum != null) {
            var splash = new NoteSplash(strum.x, strum.y, note.noteData);
            splash.bottom = false;
            noteSplashes.push(splash);
            CitroG.state.members.push(splash);
        }
    }
}