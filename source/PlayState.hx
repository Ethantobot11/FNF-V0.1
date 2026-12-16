package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroCamera;
import citro.object.CitroSprite;
import citro.backend.CitroTimer;
import citro.backend.CitroTween;
import citro.backend.CitroSound;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import Controls;
import Song;

class PlayState extends CitroState {
    public static var instance:PlayState;
    public static var SONG:Song = null;
    public var splashPool:Array<NoteSplash> = [];
    public var splashCursor:Int = 0;
    public var unspawnIndex:Int = 0;
    public var debugFrameCount:Int = 0;  
    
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

    public var healthBarBg:CitroSprite;
    public var healthBarDad:CitroSprite;
    public var healthBarBf:CitroSprite;
    public var iconP1:HealthIcon;
    public var iconP2:HealthIcon;
    public var health:Float = 1.0;
    
    public var songPosition:Float = 0;
    public var startedCountdown:Bool = false;
    public var generatedMusic:Bool = false;
    public var bpm:Float = 150;
    public var crochet:Float;
    public var songLength:Float = 0;
    
    public var stageBg:CitroSprite;
    public var stageFront:CitroSprite;
    public var controls:Controls;
    public var inCutscene:Bool = false;

    public var sectionBoundaries:Array<Float> = [];
    public var sectionBPMs:Array<Float> = [];
    public var sectionMustHit:Array<Bool> = [];

    public var instSound:CitroSound;
    public var voicesSound:CitroSound;
    public var musicStarted:Bool = false;

    var hitThisFrame:Array<Bool> = [false, false, false, false];
    var hitDadThisFrame:Array<Bool> = [false, false, false, false];

    override public function create():Void {
        instance = this;
        controls = new Controls();
        if (SONG == null) SONG = Song.loadFromJson('tutorial', 'tutorial');
        bpm = SONG.bpm;
        crochet = 60000 / bpm;

        var accTime:Float = 0;
        for (section in SONG.notes) {
            sectionBoundaries.push(accTime);
            sectionBPMs.push(section.bpm > 0 ? section.bpm : SONG.bpm);
            sectionMustHit.push(section.mustHitSection);
            var beats = section.sectionBeats > 0 ? section.sectionBeats : 4.0;
            accTime += (60 / sectionBPMs[sectionBPMs.length-1]) * 1000 * beats;
        }
        sectionBoundaries.push(accTime + 10000);
        
        var stageName:String = SONG.stage != null && SONG.stage.length > 0 ? SONG.stage : 'stage';
        stageData = StageData.getStageFile(stageName);
        
        cam = new CitroCamera(false);
        cam.lerp = 0.1;
        cam.zoom = stageData.defaultZoom;
        add(cam);

        if (stageName == 'stage') {
            stageBg = new CitroSprite(0, 0);
            stageBg.loadGraphic('romfs:/assets/images/stageback.t3x');
            stageBg.scale.set(0.5, 0.5);
            cam.add(stageBg);
            
            stageFront = new CitroSprite(0, 30);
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

        var barWidth:Float = 320.0;
        var barHeight:Float = 15.0;
        var barX:Float = (CitroG.WIDTH - barWidth) / 2;
        var barY:Float = 30.0;

        healthBarBg = new CitroSprite(barX, barY);
        healthBarBg.makeGraphic(barWidth, barHeight, 0xFF464646);
        add(healthBarBg);

        var dadColor = (dad != null) ? dad.healthColor : 0xFFAF66CE; 
        var bfColor = (boyfriend != null) ? boyfriend.healthColor : 0xFF31B0D1;

        healthBarDad = new CitroSprite(barX, barY);
        healthBarDad.makeGraphic(barWidth, barHeight, dadColor);
        add(healthBarDad);

        healthBarBf = new CitroSprite(barX, barY);
        healthBarBf.makeGraphic(barWidth, barHeight, bfColor);
        add(healthBarBf);

        var p1Icon = (boyfriend != null && boyfriend.healthIcon != null && boyfriend.healthIcon != "") ? boyfriend.healthIcon : SONG.player1;
        var p2Icon = (dad != null && dad.healthIcon != null && dad.healthIcon != "") ? dad.healthIcon : SONG.player2;
        
        iconP1 = new HealthIcon(barX + (barWidth * 0.5) - 25, barY - 15, p1Icon, true);
        iconP2 = new HealthIcon(barX + (barWidth * 0.5) - 25, barY - 15, p2Icon, false);
        add(iconP1);
        add(iconP2);

        for (i in 0...8) {
            var splash = new NoteSplash(0, 0, 0);
            splash.visible = false;
            splashPool.push(splash);
            add(splash);
        }

        camCurrentX = 0;
        camCurrentY = 0;
        
        parseEvents();
        generateSong();
        generateStaticArrows();
        startCountdown();
        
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
        try { instSound = CitroG.sound.play(songFolder + 'Inst.cwav'); }
        catch (e:Dynamic) { trace("Inst load failed: " + e); instSound = null; }

        if (SONG.needsVoices) {
            var voicesPath = songFolder + 'Voices.cwav';
            #if sys
            if (sys.FileSystem.exists(voicesPath)) {
                try voicesSound = CitroG.sound.play(voicesPath) catch (e:Dynamic) voicesSound = null;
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
            add(strum);
        }

        for (i in 0...4) {
            var strum = new StrumNote(230.0 + (i * spacing), 20.0, i, 1);
            strum.scale.set(0.5, 0.5);
            strum.bottom = false;
            strumLineNotes.push(strum);
            add(strum);
        }
    }

    function getNote(strumTime:Float, noteData:Int, mustPress:Bool, player:Int, isSustain:Bool):Note {
        for (n in notePool) {
            if (!n.visible) {
                n.reset(strumTime, noteData, mustPress, player, isSustain);
                add(n);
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
                if (noteData < 0 || noteData > 3) continue;
                
                var mustPress:Bool = rawNoteData > 3 ? !section.mustHitSection : section.mustHitSection;
                var player:Int = mustPress ? 1 : 0;
                var susLength:Float = songNotes[2];
                
                var swagNote = getNote(strumTime, noteData, mustPress, player, false);
                swagNote.sustainLength = susLength;
                unspawnNotes.push(swagNote);
                
                if (susLength > 0) {
                    var firstSus = getNote(strumTime, noteData, mustPress, player, true);
                    firstSus.isSustainEnd = false;
                    swagNote.tail.push(firstSus);
                    unspawnNotes.push(firstSus);
                    var piecePx:Float = firstSus.height * 0.5;
                    if (piecePx <= 0) piecePx = 22;
                    var holdStep:Float = piecePx / (0.45 * songSpeed);
                    if (holdStep < 10) holdStep = 10;
                    var floorSus:Int = Math.floor(susLength / holdStep);
                    for (susNote in 1...floorSus + 1) {
                        var sustainTime = strumTime + (holdStep * susNote);
                        var isEnd = (susNote == floorSus);
                        var sustainNote = getNote(sustainTime, noteData, mustPress, player, true);
                        sustainNote.isSustainEnd = isEnd;
                        swagNote.tail.push(sustainNote);
                        unspawnNotes.push(sustainNote);
                    }
                }
            }
        }
        generatedMusic = true;
    }

    function startCountdown():Void {
        if (startedCountdown) return;
        
        inCutscene = false;
        startedCountdown = true;
        songPosition = -crochet * 5;
        
        var swagCounter:Int = 0;
        CitroTimer.start(crochet / 1000 / playbackRate, function() {
            if (gf != null && swagCounter % 2 == 0) gf.playAnim('idle');
            if (boyfriend != null && swagCounter % 2 == 0) boyfriend.playAnim('idle');
            if (dad != null && swagCounter % 2 == 0) dad.playAnim('idle');

            switch (swagCounter) {
                case 0:
                    CitroG.sound.play('romfs:/assets/sounds/intro3.cwav');
                case 1:
                    CitroG.sound.play('romfs:/assets/sounds/intro2.cwav');
                    var readySprite = new CitroSprite(0, 0);
                    readySprite.loadGraphic('romfs:/assets/images/ready.t3x');
                    readySprite.scale.set(0.3, 0.3);
                    readySprite.screenCenter();
                    add(readySprite);
                    CitroTween.tweenObject(readySprite, { alpha: 0.0 }, crochet / 1000, {
                        onComplete: function() {
                            remove(readySprite);
                            readySprite.destroy();
                        }
                    });
                case 2:
                    CitroG.sound.play('romfs:/assets/sounds/intro1.cwav');
                    var setSprite = new CitroSprite(0, 0);
                    setSprite.loadGraphic('romfs:/assets/images/set.t3x');
                    setSprite.scale.set(0.3, 0.3);
                    setSprite.screenCenter();
                    add(setSprite);
                    CitroTween.tweenObject(setSprite, { alpha: 0.0 }, crochet / 1000, {
                        onComplete: function() {
                            remove(setSprite);
                            setSprite.destroy();
                        }
                    });
                case 3:
                    CitroG.sound.play('romfs:/assets/sounds/introGo.cwav');
                    var goSprite = new CitroSprite(0, 0);
                    goSprite.loadGraphic('romfs:/assets/images/go.t3x');
                    goSprite.scale.set(0.3, 0.3);
                    goSprite.screenCenter();
                    add(goSprite);
                    CitroTween.tweenObject(goSprite, { alpha: 0.0 }, crochet / 1000, {
                        onComplete: function() {
                            remove(goSprite);
                            goSprite.destroy();
                        }
                    });
                case 4:
            }
            swagCounter += 1;
        }, 5);
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;

        debugFrameCount++;
        if (debugFrameCount % 60 == 0) {
            trace("Active notes: " + notes.length + " | Pool size: " + notePool.length + " | Splashes: " + noteSplashes.length);
        }
        
        if (startedCountdown) songPosition += elapsed * 1000 * playbackRate;

        if (startedCountdown && songPosition >= 0 && !musicStarted) {
            musicStarted = true;
            startMusic();
        }

        var accumulatedTime:Float = 0;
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
                    if (SONG.notes[i].gfSection) {
                        camTargetX = gf.x + (gf.width * gf.scale.x / 2) + stageData.camera_girlfriend[0];
                        camTargetY = gf.y + (gf.height * gf.scale.y / 2) + stageData.camera_girlfriend[1];
                    } else {
                        moveCamera(!SONG.notes[i].mustHitSection);
                    }
                }
                break;
            }
            accumulatedTime += secTime;
        }

        var percent = health / 2.0;
        if (percent < 0) percent = 0;
        if (percent > 1) percent = 1;
        
        var barWidth:Float = 300.0;
        var barX:Float = (CitroG.WIDTH - barWidth) / 2;
        var barY:Float = 40.0;
        
        healthBarDad.scale.x = 1.0 - percent;
        healthBarBf.x = barX + (barWidth * (1.0 - percent));
        healthBarBf.scale.x = percent;
        
        var iconX = barX + (barWidth * percent) - 20; 
        iconP1.x = iconX; 
        iconP1.y = barY - 15; 
        iconP1.updateHealth(health);
        
        iconP2.x = iconX; 
        iconP2.y = barY - 15; 
        iconP2.updateHealth(health);
        
        var lerpSpeed:Float = 3.5 * stageData.camera_speed * elapsed;
        camCurrentX = camCurrentX + (camTargetX - camCurrentX) * lerpSpeed;
        camCurrentY = camCurrentY + (camTargetY - camCurrentY) * lerpSpeed;
        cam.x = camCurrentX;
        cam.y = camCurrentY;
        
        while (eventNotes.length > 0 && eventNotes[0][0] <= songPosition) {
            var ev = eventNotes.shift();
            triggerEvent(Std.string(ev[2]), ev.length > 3 ? Std.string(ev[3]) : "", ev.length > 4 ? Std.string(ev[4]) : "");
        }

        var spawnWindow:Float = 800;
        var maxActive:Int = 35;
        
        if (unspawnNotes.length > 0 && notes.length < maxActive) {
            while (unspawnIndex < unspawnNotes.length && unspawnNotes[unspawnIndex].strumTime - songPosition < spawnWindow && notes.length < maxActive) {
                var note = unspawnNotes[unspawnIndex++];
                notes.push(note);
                note.visible = true;
            }
        }

        if (generatedMusic) {
            hitThisFrame[0] = false; 
            hitThisFrame[1] = false; 
            hitThisFrame[2] = false; 
            hitThisFrame[3] = false;
            hitDadThisFrame[0] = false; 
            hitDadThisFrame[1] = false; 
            hitDadThisFrame[2] = false; 
            hitDadThisFrame[3] = false;
            
            var i = notes.length - 1;
            while (i >= 0) {
                var note = notes[i];
                if (note == null || !note.visible) {
                    notes[i] = notes[notes.length - 1];
                    notes.pop();
                    i--;
                    continue;
                }

                note.update();
                if (note.mustPress && checkNotePress(note.noteData) && note.canBeHit(songPosition)) {
                    note.wasGoodHit = true;
                    hitThisFrame[note.noteData] = true;
                    spawnNoteSplash(note);
                    health += 0.023;
                    if (boyfriend != null && boyfriend.animMap != null) {
                        var animToPlay = switch(note.noteData) {
                            case 0: "singLEFT"; 
                            case 1: "singDOWN"; 
                            case 2: "singUP"; 
                            case 3: "singRIGHT"; 
                            default: "idle";
                        }

                        if (!boyfriend.animMap.exists(animToPlay) && animToPlay == "idle") {
                            animToPlay = (Std.random(2) == 0) ? "danceLeft" : "danceRight";
                        }
                        
                        boyfriend.playAnim(animToPlay, true);
                        boyfriend.heyTimer = 0.6;
                    }
                    note.visible = false;
                    remove(note);
                }
                if (!note.mustPress && note.canBeHit(songPosition)) {
                    note.wasGoodHit = true;
                    if (note.noteData >= 0 && note.noteData < 4) {
                        hitDadThisFrame[note.noteData] = true;
                    }
                    
                    if (dad != null) {
                        var animToPlay = switch(note.noteData) {
                            case 0: "singLEFT"; 
                            case 1: "singDOWN"; 
                            case 2: "singUP"; 
                            case 3: "singRIGHT"; 
                            default: "idle";
                        }

                        if (!dad.animMap.exists(animToPlay) && animToPlay == "idle") {
                            animToPlay = (Std.random(2) == 0) ? "danceLeft" : "danceRight";
                        }
                        
                        dad.playAnim(animToPlay, true);
                        dad.heyTimer = 0.6;
                    }
                    note.visible = false;
                    remove(note);
                }

                if (note.visible && songPosition > note.strumTime + 350) {
                    if (note.mustPress) health -= 0.0475;
                    note.visible = false;
                    remove(note);
                }
                i--;
            }
            
            for (lane in 0...8) {
                var strum = strumLineNotes[lane];
                if (strum == null) continue;
                if (lane >= 4) {
                    var idx = lane - 4;
                    var held = switch(idx) {
                        case 0: controls.NOTE_LEFT;
                        case 1: controls.NOTE_DOWN;
                        case 2: controls.NOTE_UP;
                        default: controls.NOTE_RIGHT;
                    }
                    strum.updateStrum(held, hitThisFrame[idx], elapsed);
                } else {
                    strum.updateStrum(false, hitDadThisFrame[lane], elapsed);
                }
            }
        }
        
        var j = noteSplashes.length - 1;
        while (j >= 0) {
            if (noteSplashes[j].isDestroyed) {
                remove(noteSplashes[j]);
                noteSplashes.remove(noteSplashes[j]);
            }
            j--;
        }

        if (startedCountdown && songPosition >= songLength) { endSong(); return; }
        if (HID.keyPressed(HIDKey.SELECT)) CitroG.switchState(new FreeplayState());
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

    function getColorName(noteData:Int):String {
        return switch(noteData) {
            case 0: "purple";
            case 1: "blue";
            case 2: "green";
            case 3: "red";
            default: "purple";
        }
    }

    function triggerEvent(eventName:String, value1:String, value2:String):Void {
        switch (eventName) {
            case "Hey!":
                var target = value1.toLowerCase();
                var duration = Std.parseFloat(value2);
                if (Math.isNaN(duration)) duration = 0.6;
                if (target == "gf" || target == "1") {
                    if (gf.animMap.exists("cheer")) { gf.playAnim("cheer", true); gf.heyTimer = duration; }
                } else {
                    if (boyfriend.animMap.exists("hey")) { boyfriend.playAnim("hey", true); boyfriend.heyTimer = duration; }
                }
        }
    }

    function endSong():Void {
        if (instSound != null) instSound.stop();
        if (voicesSound != null) voicesSound.stop();
        CitroG.switchState(new FreeplayState());
    }

    public function getStrumIndex(note:Note):Int { return note.mustPress ? (note.noteData + 4) : note.noteData; }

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
        if (strum == null) return;
        var splash = splashPool[splashCursor];
        splashCursor = (splashCursor + 1) % splashPool.length;
        splash.x = strum.x;
        splash.y = strum.y;
        splash.noteData = note.noteData;
        splash.visible = true;
        splash.isAvailable = false;
        splash.play('note splash ' + getColorName(note.noteData) + ' -' + (note.noteData % 2 == 0 ? 0 : 4));
    }
}
