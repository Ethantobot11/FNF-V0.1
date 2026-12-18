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

typedef ChartNote = {
    var strumTime:Float;
    var noteData:Int;
    var mustPress:Bool;
    var isSustain:Bool;
    var isSustainEnd:Bool;
}

class PlayState extends MusicBeatState {
    static inline var MAX_ACTIVE_NOTES:Int = 35;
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
    public var unspawnNotes:Array<ChartNote> = [];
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
    var lastBeat:Int = -100;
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
    //public var controls:Controls;
    public var inCutscene:Bool = false;

    public var sectionBoundaries:Array<Float> = [];
    public var sectionBPMs:Array<Float> = [];
    public var sectionMustHit:Array<Bool> = [];

    public var instSound:CitroSound;
    public var voicesSound:CitroSound;
    public var musicStarted:Bool = false;
    public var paused:Bool = false;
    var resumeInstIn:Float = 0;
    var resumeVoicesIn:Float = 0;
    var hbX:Float = 40;
    var hbY:Float = 30;
    var hbW:Float = 320;
    static inline var ICON_W:Float = 52.5;
    static inline var ICON_GAP:Float = 6;

    var hitThisFrame:Array<Bool> = [false, false, false, false];
    var hitDadThisFrame:Array<Bool> = [false, false, false, false];

    override public function create():Void {
        CitroG.sound.stopMusic();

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
            stageBg = new CitroSprite(-600 * StageData.SCALE, -200 * StageData.SCALE);
            stageBg.loadGraphic('romfs:/assets/images/stageback.t3x');
            var bgScale:Float = StageData.SCALE * 2560 / stageBg.sheetWidth;
            stageBg.scale.set(bgScale, bgScale);
            cam.add(stageBg);
            
            stageFront = new CitroSprite(-650 * StageData.SCALE, 600 * StageData.SCALE);
            stageFront.loadGraphic('romfs:/assets/images/stagefront.t3x');
            var frontScale:Float = StageData.SCALE * 1.1 * 2560 / stageFront.sheetWidth;
            stageFront.scale.set(frontScale, frontScale);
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
        hbX = barX; hbY = barY; hbW = barWidth;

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

        moveCamera(SONG.notes.length > 0 && !SONG.notes[0].mustHitSection);
        camCurrentX = camTargetX;
        camCurrentY = camTargetY;
        cam.x = camCurrentX;
        cam.y = camCurrentY;
        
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
        // Load everything first, so both tracks start in the same frame.
        try { instSound = CitroG.sound.load(songFolder + 'Inst.cwav'); instSound.load(); }
        catch (e:Dynamic) { trace("Inst load failed: " + e); instSound = null; }

        if (SONG.needsVoices) {
            var voicesPath = songFolder + 'Voices.cwav';
            #if sys
            if (sys.FileSystem.exists(voicesPath)) {
                try { voicesSound = CitroG.sound.load(voicesPath); voicesSound.load(); }
                catch (e:Dynamic) voicesSound = null;
            }
            #end
        }

        if (instSound != null) instSound.play();
        if (voicesSound != null) voicesSound.play();
        // Audio time zero is chart time zero.
        songPosition = 0;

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

        function generateSong():Void {
        notes = [];
        unspawnNotes = [];
        notePool = [];
        unspawnIndex = 0;

        // Only these sprites ever exist; they are reused for the whole song.
        for (i in 0...MAX_ACTIVE_NOTES) {
            var note = new Note(0, 0, false, 0, false);
            note.visible = false;
            notePool.push(note);
            add(note);
        }

        // Same hold piece spacing as before, measured once.
        var probe = notePool[0];
        probe.reset(0, 0, false, 0, true);
        var piecePx:Float = probe.height * 0.5;
        probe.visible = false;
        if (piecePx <= 0) piecePx = 22;
        var holdStep:Float = piecePx / (0.45 * songSpeed);
        if (holdStep < 10) holdStep = 10;

        for (section in SONG.notes) {
            for (songNotes in section.sectionNotes) {
                var strumTime:Float = songNotes[0];
                var rawNoteData:Float = songNotes[1];
                if (rawNoteData < 0) continue;

                var noteData:Int = Std.int(rawNoteData % 4);
                if (noteData < 0 || noteData > 3) continue;

                var mustPress:Bool = rawNoteData > 3 ? !section.mustHitSection : section.mustHitSection;
                var susLength:Float = songNotes[2];

                addChartNote(strumTime, noteData, mustPress, false, false);

                if (susLength > 0) {
                    addChartNote(strumTime, noteData, mustPress, true, false);
                    var floorSus:Int = Math.floor(susLength / holdStep);
                    for (susNote in 1...floorSus + 1) {
                        addChartNote(strumTime + (holdStep * susNote), noteData, mustPress, true, susNote == floorSus);
                    }
                }
            }
        }
        // The spawn loop needs time order.
        unspawnNotes.sort(function(a, b) {
            return a.strumTime < b.strumTime ? -1 : (a.strumTime > b.strumTime ? 1 : 0);
        });
        generatedMusic = true;
    }

    function addChartNote(strumTime:Float, noteData:Int, mustPress:Bool, isSustain:Bool, isSustainEnd:Bool):Void {
        unspawnNotes.push({strumTime: strumTime, noteData: noteData, mustPress: mustPress, isSustain: isSustain, isSustainEnd: isSustainEnd});
    }

    function spawnNote(data:ChartNote):Void {
        var note = notePool.pop();
        note.reset(data.strumTime, data.noteData, data.mustPress, data.mustPress ? 1 : 0, data.isSustain);
        if (data.isSustainEnd) note.setSustainEnd();
        notes.push(note);
    }

    function startCountdown():Void {
        if (startedCountdown) return;
        
        inCutscene = false;
        startedCountdown = true;
        songPosition = -crochet * 5;
        
        var swagCounter:Int = 0;
        CitroTimer.start(crochet / 1000 / playbackRate, function() {
            if (gf != null && swagCounter % 2 == 0) gf.dance();
            if (boyfriend != null && swagCounter % 2 == 0) boyfriend.dance();
            if (dad != null && swagCounter % 2 == 0) dad.dance();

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
        if (debugFrameCount % 300 == 0) {
            trace("Active notes: " + notes.length + " | Pool size: " + notePool.length);
        }
        
        if (paused) return;

        if (resumeInstIn > 0) {
            resumeInstIn -= delta;
            if (resumeInstIn <= 0 && instSound != null) instSound.resume();
        }
        if (resumeVoicesIn > 0) {
            resumeVoicesIn -= delta;
            if (resumeVoicesIn <= 0 && voicesSound != null) voicesSound.resume();
        }

        if (startedCountdown && resumeInstIn <= 0) songPosition += elapsed * 1000 * playbackRate;

        if (startedCountdown && songPosition >= 0 && !musicStarted) {
            musicStarted = true;
            startMusic();
        }

        // Frame time is capped, so lag makes the chart fall behind the music. Follow the audio.
        if (musicStarted && instSound != null && resumeInstIn <= 0) {
            var audioTime:Float = instSound.getTime();
            if (Math.abs(songPosition - audioTime) > 40) songPosition = audioTime;
        }

        while (currentSection < sectionBoundaries.length - 1 && songPosition >= sectionBoundaries[currentSection + 1]) {
            currentSection++;
            var section = SONG.notes[currentSection];
            if (section.changeBPM && section.bpm > 0) {
                bpm = section.bpm;
                crochet = 60000 / bpm;
            }
            if (section.gfSection) {
                camTargetX = gf.x + gf.midWidth / 2 + gf.cameraPosition[0] * StageData.SCALE + stageData.camera_girlfriend[0] - 200;
                camTargetY = gf.y + gf.midHeight / 2 + gf.cameraPosition[1] * StageData.SCALE + stageData.camera_girlfriend[1] - 120;
            } else {
                moveCamera(!section.mustHitSection);
            }
        }

        var beat:Int = Math.floor(songPosition / crochet);
        if (startedCountdown && beat != lastBeat) {
            lastBeat = beat;
            if (gf != null) gf.onBeat(beat);
            if (dad != null) dad.onBeat(beat);
            if (boyfriend != null) boyfriend.onBeat(beat);
        }

        var percent = health / 2.0;
        if (percent < 0) percent = 0;
        if (percent > 1) percent = 1;
        
        var boundary:Float = hbX + (hbW * (1.0 - percent));
        healthBarDad.scale.x = 1.0 - percent;
        healthBarBf.x = boundary;
        healthBarBf.scale.x = percent;
        
        // The icons ride the edge between the two bars: BF on the right, Dad on the left.
        iconP1.x = Math.min(boundary + ICON_GAP, CitroG.WIDTH - ICON_W);
        iconP1.y = hbY - 15;
        iconP1.setLosing(percent <= 0.2);
        
        iconP2.x = Math.max(boundary - ICON_W - ICON_GAP, 0);
        iconP2.y = hbY - 15;
        iconP2.setLosing(percent >= 0.8);
        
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

        while (unspawnIndex < unspawnNotes.length && notePool.length > 0 && unspawnNotes[unspawnIndex].strumTime - songPosition < spawnWindow) {
            spawnNote(unspawnNotes[unspawnIndex++]);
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
                var hit:Bool = false;
                if (note.mustPress) {
                    // Hold pieces count while the button is held down.
                    hit = note.isSustainNote
                        ? songPosition >= note.strumTime && checkNoteHeld(note.noteData)
                        : checkNotePress(note.noteData) && note.canBeHit(songPosition);
                } else {
                    hit = songPosition >= note.strumTime;
                }

                if (hit) {
                    note.wasGoodHit = true;
                    var anim:String = switch(note.noteData) {
                        case 0: "singLEFT";
                        case 1: "singDOWN";
                        case 2: "singUP";
                        default: "singRIGHT";
                    }
                    if (note.mustPress) {
                        hitThisFrame[note.noteData] = true;
                        if (!note.isSustainNote) spawnNoteSplash(note);
                        health = Math.min(2.0, health + (note.isSustainNote ? 0.004 : 0.023));
                        if (boyfriend != null) boyfriend.sing(anim, !note.isSustainNote);
                    } else {
                        hitDadThisFrame[note.noteData] = true;
                        if (dad != null) dad.sing(anim, !note.isSustainNote);
                    }
                    note.visible = false;
                }

                if (note.visible && songPosition > note.strumTime + 350) {
                    if (note.mustPress) health -= note.isSustainNote ? 0.008 : 0.0475;
                    note.visible = false;
                }
                // Give finished notes back to the pool right away.
                if (!note.visible) {
                    notes[i] = notes[notes.length - 1];
                    notes.pop();
                    notePool.push(note);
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
        if (HID.keyPressed(HIDKey.START)) openPause();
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

    function checkNoteHeld(noteData:Int):Bool {
        return switch(noteData) {
            case 0: controls.NOTE_LEFT;
            case 1: controls.NOTE_DOWN;
            case 2: controls.NOTE_UP;
            case 3: controls.NOTE_RIGHT;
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

    function openPause():Void {
        if (paused || CitroG.substate != null || !startedCountdown) return;
        paused = true;
        if (instSound != null) instSound.pause();
        if (voicesSound != null) voicesSound.pause();
        openSubstate(new PauseSubState());
    }

    // resync lines the chart up with the music, then lines the vocals up with the music.
    public function closePause(resync:Bool):Void {
        paused = false;
        resumeInstIn = 0;
        resumeVoicesIn = 0;
        if (resync && instSound != null) {
            var audioTime:Float = instSound.getTime();
            songPosition = audioTime;
            if (voicesSound != null) {
                var diff:Float = audioTime - voicesSound.getTime();
                if (diff > 15) resumeInstIn = diff;
                else if (diff < -15) resumeVoicesIn = -diff;
            }
        }
        if (voicesSound != null && resumeVoicesIn <= 0) voicesSound.resume();
        if (instSound != null && resumeInstIn <= 0) instSound.resume();
    }

    public function quitSong(restart:Bool):Void {
        paused = false;
        if (instSound != null) instSound.stop();
        if (voicesSound != null) voicesSound.stop();
        if (restart) CitroG.switchState(new PlayState());
        else CitroG.switchState(new FreeplayState());
    }

    function endSong():Void {
        if (instSound != null) instSound.stop();
        if (voicesSound != null) voicesSound.stop();
        CitroG.switchState(new FreeplayState());
    }

    public function getStrumIndex(note:Note):Int { return note.mustPress ? (note.noteData + 4) : note.noteData; }

    // Same framing rules as Psych Engine, scaled to the top screen (400x240).
    public function moveCamera(isDad:Bool):Void {
        var c = isDad ? dad : boyfriend;
        if (c == null) return;
        var off = isDad ? stageData.camera_opponent : stageData.camera_boyfriend;
        var shiftX:Float = isDad ? 150 + c.cameraPosition[0] : -100 - c.cameraPosition[0];
        var shiftY:Float = -100 + c.cameraPosition[1];
        camTargetX = c.x + c.midWidth / 2 + shiftX * StageData.SCALE + off[0] - 200;
        camTargetY = c.y + c.midHeight / 2 + shiftY * StageData.SCALE + off[1] - 120;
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
        
        var animName = switch(note.noteData) {
            case 0: "note splash purple -0";
            case 1: "note splash blue -4";
            case 2: "note splash green -0";
            case 3: "note splash red -4";
            default: "note splash purple -0";
        }
        splash.play(animName);
    }
}
