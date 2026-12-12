package;
import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroCamera;
import citro.object.CitroSprite;
import citro.backend.CitroTimer;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import Controls;
//import Song.SwagSong;

class PlayState extends CitroState {
    public static var instance:PlayState;
    public static var SONG:Song = null;
    public var boyfriend:Character;
    public var dad:Character;
    public var gf:Character;
    public var notes:Array<Note> = [];
    public var unspawnNotes:Array<Note> = [];
    public var strumLineNotes:Array<StrumNote> = [];
    public var noteSplashes:Array<NoteSplash> = [];
    public var eventNotes:Array<Dynamic> = [];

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
    public var crochet:Float = 60000 / bpm;
    public var songLength:Float = 0;
    
    public var stageBg:CitroSprite;
    public var stageFront:CitroSprite;
    public var controls:Controls;

    override public function create():Void {
        instance = this;
        controls = new Controls();
        if (SONG == null) SONG = Song.loadFromJson('tutorial', 'tutorial');
        
        var stageName:String = SONG.stage != null && SONG.stage.length > 0 ? SONG.stage : 'stage';
        stageData = StageData.getStageFile(stageName);
        
        cam = new CitroCamera(false);
        cam.lerp = 0.1;
        cam.zoom = stageData.defaultZoom;
        CitroG.state.members.push(cam);

        if (stageName == 'stage') {
            stageBg = new CitroSprite(0, 0);
            stageBg.loadGraphic('romfs:/assets/images/stages/stageback.t3x');
            cam.add(stageBg);
            
            stageFront = new CitroSprite(0, 0);
            stageFront.loadGraphic('romfs:/assets/images/stages/stagefront.t3x');
            cam.add(stageFront);
        }
        
        gf = new Character(stageData.girlfriend[0], stageData.girlfriend[1], SONG.gfVersion);
        dad = new Character(stageData.opponent[0], stageData.opponent[1], SONG.player2);
        boyfriend = new Character(stageData.boyfriend[0], stageData.boyfriend[1], SONG.player1);
        
        cam.add(gf);
        cam.add(dad);
        cam.add(boyfriend);

        var barWidth:Float = 300.0;
        var barHeight:Float = 15.0;
        var barX:Float = (CitroG.WIDTH - barWidth) / 2;
        var barY:Float = 40.0;

        healthBarBg = new CitroSprite(barX, barY);
        healthBarBg.makeGraphic(barWidth, barHeight, 0xFF464646);
        cam.add(healthBarBg);

        healthBarDad = new CitroSprite(barX, barY);
        healthBarDad.makeGraphic(barWidth, barHeight, dad.healthColor);
        cam.add(healthBarDad);

        healthBarBf = new CitroSprite(barX, barY);
        healthBarBf.makeGraphic(barWidth, barHeight, boyfriend.healthColor);
        cam.add(healthBarBf);

        iconP1 = new HealthIcon(barX + (barWidth * 0.5) - 20, barY - 25, SONG.player1, true);
        iconP2 = new HealthIcon(barX + (barWidth * 0.5) - 20, barY - 25, SONG.player2, false);
        cam.add(iconP1);
        cam.add(iconP2);
        
        camCurrentX = CitroG.WIDTH / 2;
        camCurrentY = CitroG.HEIGHT / 2;
        moveCamera(false);
        
        parseEvents();
        generateSong();
        generateStaticArrows();
        startCountdown();
        startMusic();
        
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
        
        SoundPlayer.playSound(songFolder + 'Inst.ogg');
        if (SONG.needsVoices) {
            SoundPlayer.playSound(songFolder + 'Voices.ogg');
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

    function generateSong():Void {
        notes = [];
        unspawnNotes = [];
        for (section in SONG.notes) {
            for (songNotes in section.sectionNotes) {
                var strumTime:Float = songNotes[0];
                var noteData:Int = Std.int(songNotes[1] % 4);
                var mustPress:Bool = songNotes[1] > 3 ? !section.mustHitSection : section.mustHitSection;
                unspawnNotes.push(new Note(strumTime, noteData, mustPress));
            }
        }
        generatedMusic = true;
    }

    function generateStaticArrows():Void {
        for (i in 0...4) {
            var strum = new StrumNote(15, 16, i, 1);
            strum.scale.set(0.35, 0.35);
            strumLineNotes.push(strum);
            cam.add(strum);
        }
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
                    SoundPlayer.playSound('romfs:/assets/sounds/intro3.cwav');
                    
                case 1:
                    SoundPlayer.playSound('romfs:/assets/sounds/intro2.cwav');
                    var readySprite = new CitroSprite(0, 0);
                    readySprite.loadGraphic('romfs:/assets/images/ready.t3x');
                    readySprite.scale.set(0.5, 0.5);
                    readySprite.screenCenter();
                    cam.add(readySprite);
                    
                    var props = new Map<String, Float>();
                    props.set("alpha", 0);
                    CitroTween.tweenObject(readySprite, props, crochet / 1000, {
                        onComplete: function() {
                            cam.members.remove(readySprite);
                            readySprite.destroy();
                        }
                    });
                    
                case 2:
                    SoundPlayer.playSound('romfs:/assets/sounds/intro1.cwav');
                    var setSprite = new CitroSprite(0, 0);
                    setSprite.loadGraphic('romfs:/assets/images/set.t3x');
                    setSprite.scale.set(0.5, 0.5);
                    setSprite.screenCenter();
                    cam.add(setSprite);
                    
                    var props2 = new Map<String, Float>();
                    props2.set("alpha", 0);
                    CitroTween.tweenObject(setSprite, props2, crochet / 1000, {
                        onComplete: function() {
                            cam.members.remove(setSprite);
                            setSprite.destroy();
                        }
                    });
                    
                case 3:
                    SoundPlayer.playSound('romfs:/assets/sounds/introGo.cwav');
                    var goSprite = new CitroSprite(0, 0);
                    goSprite.loadGraphic('romfs:/assets/images/go.t3x');
                    goSprite.scale.set(0.5, 0.5);
                    goSprite.screenCenter();
                    cam.add(goSprite);
                    
                    var props3 = new Map<String, Float>();
                    props3.set("alpha", 0);
                    CitroTween.tweenObject(goSprite, props3, crochet / 1000, {
                        onComplete: function() {
                            cam.members.remove(goSprite);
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
        if (startedCountdown) songPosition += elapsed * 1000 * playbackRate;

        var accumulatedTime:Float = 0;
        for (i in 0...SONG.notes.length) {
            var beats = SONG.notes[i].sectionBeats != null ? SONG.notes[i].sectionBeats : 4.0;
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
        iconP1.y = barY - 25;
        iconP1.updateHealth(health);

        iconP2.x = iconX;
        iconP2.y = barY - 25;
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

        if (unspawnNotes.length > 0) {
            while (unspawnNotes.length > 0 && unspawnNotes[0].strumTime - songPosition < 2000) {
                var note = unspawnNotes.shift();
                notes.push(note);
                cam.add(note);
            }
        }

        if (generatedMusic) {
            var i = notes.length - 1;
            while (i >= 0) {
                var note = notes[i];
                note.update(songPosition);
                if (checkNotePress(note.noteData) && note.canBeHit(songPosition)) {
                    note.wasGoodHit = true;
                    spawnNoteSplash(note);
                    health += 0.023;
                    
                    cam.members.remove(note);
                    notes.remove(note);
                    note.destroy();
                }
                
                if (songPosition > note.strumTime + 350) {
                    if (note.mustPress) health -= 0.0475;
                    
                    cam.members.remove(note);
                    notes.remove(note);
                    note.destroy();
                }
                i--;
            }
        }
        
        var j = noteSplashes.length - 1;
        while (j >= 0) {
            if (noteSplashes[j].isDestroyed) {
                noteSplashes.remove(noteSplashes[j]);
            }
            j--;
        }

        if (startedCountdown && songPosition >= songLength) {
            endSong();
            return;
        }

        if (controls.BACK) CitroG.switchState(new FreeplayState());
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

    function triggerEvent(eventName:String, value1:String, value2:String):Void {
        switch (eventName) {
            case "Hey!":
                var target = value1.toLowerCase();
                var duration = Std.parseFloat(value2);
                if (Math.isNaN(duration)) duration = 0.6;
                
                if (target == "gf" || target == "1") {
                    if (gf.animMap.exists("cheer")) {
                        gf.playAnim("cheer", true);
                        gf.heyTimer = duration;
                    }
                } else {
                    if (boyfriend.animMap.exists("hey")) {
                        boyfriend.playAnim("hey", true);
                        boyfriend.heyTimer = duration;
                    }
                }
        }
    }

    function endSong():Void {
        var songFolder = 'romfs:/assets/songs/' + SONG.songNameLower + '/';
        SoundPlayer.stopSound(songFolder + 'Inst.ogg');
        if (SONG.needsVoices) {
            SoundPlayer.stopSound(songFolder + 'Voices.ogg');
        }
        CitroG.switchState(new FreeplayState());
    }

    public function spawnNoteSplash(note:Note):Void {
        var strum = strumLineNotes[note.noteData];
        if (strum != null) {
            var splash = new NoteSplash(strum.x, strum.y, note.noteData);
            noteSplashes.push(splash);
            cam.add(splash);
        }
    }

    public function moveCamera(isDad:Bool):Void {
        if (isDad) {
            camTargetX = dad.x + (dad.width * dad.scale.x / 2) + stageData.camera_opponent[0];
            camTargetY = dad.y + (dad.height * dad.scale.y / 2) + stageData.camera_opponent[1];
        } else {
            camTargetX = boyfriend.x + (boyfriend.width * boyfriend.scale.x / 2) + stageData.camera_boyfriend[0];
            camTargetY = boyfriend.y + (boyfriend.height * boyfriend.scale.y / 2) + stageData.camera_boyfriend[1];
        }
    }
}