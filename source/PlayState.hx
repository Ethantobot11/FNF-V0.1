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

using StringTools;

typedef ChartNote = {
    var strumTime:Float;
    var noteData:Int;
    var mustPress:Bool;
    var isSustain:Bool;
    var isSustainEnd:Bool;
    var gfNote:Bool;
    var noteType:String;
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

    /** Every character that can appear in the song, per slot (0 = boyfriend, 1 = dad, 2 = gf). Preloaded for Change Character. */
    public var charMaps:Array<Map<String, Character>> = [new Map(), new Map(), new Map()];
    /** Matching health icons, per slot and icon name (0 = player side, 1 = opponent side). */
    public var iconMaps:Array<Map<String, HealthIcon>> = [new Map(), new Map(), new Map()];

    public var stageData:StageData.StageFile;
    public var cam:CitroCamera;
    /** Psych-compatible camera stand-ins for Lua scripts (single camera on 3DS). */
    public var camHUD:LuaCameraProxy = new LuaCameraProxy();
    public var camOther:LuaCameraProxy = new LuaCameraProxy();
    /** Psych-compatible strum groups for Lua scripts. */
    public var playerStrums:StrumGroup = new StrumGroup();
    public var opponentStrums:StrumGroup = new StrumGroup();
    /** Psych-compatible camera focus point. Scripts can set camFollow.x/y (or tween it) to move the camera. */
    public var camFollow:CamFollowPoint = new CamFollowPoint();
    public var camTargetX:Float = 0;
    public var camTargetY:Float = 0;
    public var camCurrentX:Float = 0;
    public var camCurrentY:Float = 0;
    public var currentSection:Int = 0;
    var lastBeat:Int = -100;
    var lastStep:Int = -100;
    public var songSpeed:Float = 1.0;
    public var playbackRate:Float = 1.0;

    // Gameplay changers (Freeplay -> Y), read from ClientPrefs.gameplaySettings.
    public var botplay:Bool = false;
    public var practiceMode:Bool = false;
    public var instakill:Bool = false;
    public var healthGain:Float = 1.0;
    public var healthLoss:Float = 1.0;

    public var healthBarBg:CitroSprite;
    public var healthBarDad:CitroSprite;
    public var healthBarBf:CitroSprite;
    public var iconP1:HealthIcon;
    public var iconP2:HealthIcon;
    public var health:Float = 1.0;

    public var isDead:Bool = false;
    public var songScore:Int = 0;
    public var songMisses:Int = 0;
    public var songHits:Int = 0;
    public var combo:Int = 0;
    public var ratingName:String = '';
    public var ratingFC:String = '';
    public var ratingPercent:Float = 1.0;
    public var pendingLuaAction:String = null;
    public var pendingLuaSong:String = null;
    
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
    static inline var ICON_GAP:Float = 4;

    var hitThisFrame:Array<Bool> = [false, false, false, false];
    var hitDadThisFrame:Array<Bool> = [false, false, false, false];
    var leaving:Bool = false;

    #if LUA_ALLOWED
    public var luaArray:Array<FunkinLua> = [];
    public var variables:Map<String, Dynamic> = new Map();
    #end

    public static inline var FUNCTION_STOP:String = '##PSYCHLUA_FUNCTIONSTOP';

    static function settingFloat(name:String):Float {
        var v:Float = Std.parseFloat(Std.string(ClientPrefs.getGameplaySetting(name, 1.0)));
        return Math.isNaN(v) ? 1.0 : v;
    }

    function makeCharacter(type:Int, name:String):Character {
        var pos = switch (type) {
            case 0: stageData.boyfriend;
            case 1: stageData.opponent;
            default: stageData.girlfriend;
        }
        return new Character(pos[0], pos[1], name, type == 0);
    }

    override public function create():Void {
        CitroG.sound.stopMusic();

        instance = this;
        controls = new Controls();
        if (SONG == null) SONG = Song.loadFromJson('tutorial', 'tutorial');
        bpm = SONG.bpm;
        crochet = 60000 / bpm;

        // Gameplay changers
        var scrollType:String = Std.string(ClientPrefs.getGameplaySetting('scrolltype', 'multiplicative'));
        var scrollSpd:Float = settingFloat('scrollspeed');
        songSpeed = scrollType == 'constant' ? scrollSpd : 1.0 * scrollSpd;
        healthGain = settingFloat('healthgain');
        healthLoss = settingFloat('healthloss');
        instakill = ClientPrefs.getGameplaySetting('instakill', false) == true;
        practiceMode = ClientPrefs.getGameplaySetting('practice', false) == true;
        botplay = ClientPrefs.getGameplaySetting('botplay', false) == true;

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
            stageBg.loadGraphic(Paths.image('stageback'));
            var bgScale:Float = StageData.SCALE * 2560 / stageBg.sheetWidth;
            stageBg.scale.set(bgScale, bgScale);
            cam.add(stageBg);
            
            stageFront = new CitroSprite(-650 * StageData.SCALE, 600 * StageData.SCALE);
            stageFront.loadGraphic(Paths.image('stagefront'));
            var frontScale:Float = StageData.SCALE * 1.1 * 2560 / stageFront.sheetWidth;
            stageFront.scale.set(frontScale, frontScale);
            cam.add(stageFront);
        }
        
        parseEvents();

        gf = makeCharacter(2, SONG.gfVersion);
        dad = makeCharacter(1, SONG.player2);
        boyfriend = makeCharacter(0, SONG.player1);
        charMaps[2].set(gf.characterName, gf);
        charMaps[1].set(dad.characterName, dad);
        charMaps[0].set(boyfriend.characterName, boyfriend);
        preloadEventCharacters();
        
        // Hidden preloaded characters go in the same layer as the character they replace.
        addCharactersToCam(2, gf);
        addCharactersToCam(1, dad);
        addCharactersToCam(0, boyfriend);

        loadLuaScripts(stageName);
        callOnLuas('onCreate');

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
        iconMaps[0].set(p1Icon, iconP1);
        iconMaps[1].set(p2Icon, iconP2);

        // Preload the icons of every character a Change Character event can bring in.
        for (type in 0...2) {
            for (name => c in charMaps[type]) {
                var iconName = c.healthIcon;
                if (iconMaps[type].exists(iconName)) continue;
                var icon = new HealthIcon(barX + (barWidth * 0.5) - 25, barY - 15, iconName, type == 0);
                icon.setShown(false);
                iconMaps[type].set(iconName, icon);
                add(icon);
            }
        }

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
        camFollow.sync(camTargetX + CitroG.WIDTH / 2, camTargetY + CitroG.HEIGHT / 2);
        
        generateSong();
        generateStaticArrows();
        startCountdown();
        callOnLuas('onCreatePost');
        
        super.create();
    }

    // ------------------------------------------------------------------ Lua

    function loadLuaScripts(stageName:String):Void {
        #if LUA_ALLOWED
        var files:Array<String> = [];
        var seen:Map<String, Bool> = new Map();
        function addFile(p:String):Void {
            if (p != null && !seen.exists(p)) { seen.set(p, true); files.push(p); }
        }
        for (f in Paths.listFiles('scripts', '.lua')) addFile(f);
        for (f in Paths.listFiles('data/' + SONG.songNameLower, '.lua')) addFile(f);
        addFile(Paths.resolve('stages/' + stageName + '.lua'));
        for (ev in eventNotes) addFile(Paths.resolve('custom_events/' + Std.string(ev[2]) + '.lua'));
        // Custom note types are scripts too: load one per note type used by the chart.
        var noteTypes:Map<String, Bool> = new Map();
        for (section in SONG.notes) {
            for (songNotes in section.sectionNotes) {
                if (songNotes.length > 3 && songNotes[3] != null) {
                    var noteType:String = Std.string(songNotes[3]).trim();
                    if (noteType.length > 0) noteTypes.set(noteType, true);
                }
            }
        }
        for (noteType in noteTypes.keys()) addFile(Paths.resolve('custom_notetypes/' + noteType + '.lua'));
        for (f in files) {
            var script = new FunkinLua(f);
            if (!script.closed) luaArray.push(script);
        }
        #end
    }

    /** Calls `func` in every script. Returns FUNCTION_STOP if one of them returned Function_Stop. */
    public function callOnLuas(func:String, ?args:Array<Dynamic>):Dynamic {
        var ret:Dynamic = null;
        #if LUA_ALLOWED
        for (script in luaArray) {
            var r:Dynamic = script.call(func, args);
            if (r == FUNCTION_STOP) ret = FUNCTION_STOP;
        }
        #end
        return ret;
    }

    function closeLuas():Void {
        #if LUA_ALLOWED
        callOnLuas('onDestroy');
        for (script in luaArray) script.close();
        luaArray = [];
        #end
    }

    // ------------------------------------------------------------------ characters

    public static function charTypeFromString(v:String):Int {
        return switch (v.toLowerCase().trim()) {
            case 'gf', 'girlfriend', '2': 2;
            case 'dad', 'opponent', '1': 1;
            default: 0;
        }
    }

    /** Builds (hidden) every character named by a Change Character event, so the swap during the song is instant. */
    function preloadEventCharacters():Void {
        for (ev in eventNotes) {
            if (Std.string(ev[2]) != 'Change Character') continue;
            var type = charTypeFromString(ev.length > 3 ? Std.string(ev[3]) : '0');
            var name = ev.length > 4 ? Std.string(ev[4]).trim() : '';
            if (name == '' || charMaps[type].exists(name)) continue;
            var c = makeCharacter(type, name);
            c.visible = false;
            charMaps[type].set(name, c);
        }
    }

    function addCharactersToCam(type:Int, main:Character):Void {
        for (name => c in charMaps[type]) {
            if (c != main) cam.add(c);
        }
        cam.add(main);
    }

    /** Change Character event: value1 = bf/0, dad/1, gf/2 ; value2 = character name. Loads the new json, cea and icon (all preloaded). */
    public function changeCharacter(type:Int, name:String):Void {
        var next:Character = charMaps[type].get(name);
        if (next == null) {
            // Not preloaded (event added while testing): build it now.
            next = makeCharacter(type, name);
            charMaps[type].set(name, next);
            cam.add(next);
        }

        switch (type) {
            case 0:
                if (boyfriend == next) return;
                boyfriend.visible = false;
                boyfriend = next;
                boyfriend.visible = true;
                boyfriend.dance();
                iconP1 = swapIcon(0, iconP1, boyfriend.healthIcon, true);
                healthBarBf.color = boyfriend.healthColor;
            case 1:
                if (dad == next) return;
                dad.visible = false;
                dad = next;
                dad.visible = true;
                dad.dance();
                iconP2 = swapIcon(1, iconP2, dad.healthIcon, false);
                healthBarDad.color = dad.healthColor;
            default:
                if (gf == next) return;
                gf.visible = false;
                gf = next;
                gf.visible = true;
                gf.dance();
        }
    }

    function swapIcon(type:Int, old:HealthIcon, iconName:String, isPlayer:Bool):HealthIcon {
        var icon = iconMaps[type].get(iconName);
        if (icon == null) {
            icon = new HealthIcon(old.x, old.y, iconName, isPlayer);
            iconMaps[type].set(iconName, icon);
            add(icon);
        }
        old.setShown(false);
        icon.setShown(true);
        return icon;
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
        // Load everything first, so both tracks start in the same frame.
        try { instSound = CitroG.sound.load(Paths.inst(SONG.songNameLower)); instSound.load(); }
        catch (e:Dynamic) { trace("Inst load failed: " + e); instSound = null; }

        if (SONG.needsVoices) {
            var voicesPath = Paths.voices(SONG.songNameLower);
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
        callOnLuas('onSongStart');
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
        opponentStrums.members = strumLineNotes.slice(0, 4);
        playerStrums.members = strumLineNotes.slice(4);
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
                // Psych 0.6.3: in a gfSection the notes of lanes 0-3 are sung by girlfriend (not dad / boyfriend).
                var gfNote:Bool = section.gfSection && rawNoteData < 4;
                var susLength:Float = songNotes[2];
                var noteType:String = songNotes.length > 3 && songNotes[3] != null ? Std.string(songNotes[3]).trim() : '';

                addChartNote(strumTime, noteData, mustPress, false, false, gfNote, noteType);

                if (susLength > 0) {
                    addChartNote(strumTime, noteData, mustPress, true, false, gfNote, noteType);
                    var floorSus:Int = Math.floor(susLength / holdStep);
                    for (susNote in 1...floorSus + 1) {
                        addChartNote(strumTime + (holdStep * susNote), noteData, mustPress, true, susNote == floorSus, gfNote, noteType);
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

    function addChartNote(strumTime:Float, noteData:Int, mustPress:Bool, isSustain:Bool, isSustainEnd:Bool, gfNote:Bool, noteType:String = ''):Void {
        unspawnNotes.push({strumTime: strumTime, noteData: noteData, mustPress: mustPress, isSustain: isSustain, isSustainEnd: isSustainEnd, gfNote: gfNote, noteType: noteType});
    }

    function spawnNote(data:ChartNote):Void {
        var note = notePool.pop();
        note.reset(data.strumTime, data.noteData, data.mustPress, data.mustPress ? 1 : 0, data.isSustain);
        note.gfNote = data.gfNote;
        note.noteType = data.noteType;
        if (data.isSustainEnd) note.setSustainEnd();
        notes.push(note);
        callOnLuas('onSpawnNote', [notes.length - 1, data.noteData, data.noteType, data.isSustain]);
    }

    public function startCountdown():Void {
        if (startedCountdown) return;
        
        callOnLuas('onStartCountdown');
        inCutscene = false;
        startedCountdown = true;
        songPosition = -crochet * 5;
        setOnLuas('startedCountdown', true);
        callOnLuas('onCountdownStarted');
        
        var swagCounter:Int = 0;
        CitroTimer.start(crochet / 1000 / playbackRate, function() {
            if (gf != null && swagCounter % 2 == 0) gf.dance();
            if (boyfriend != null && swagCounter % 2 == 0) boyfriend.dance();
            if (dad != null && swagCounter % 2 == 0) dad.dance();

            switch (swagCounter) {
                case 0:
                    CitroG.sound.play(Paths.sound('intro3'));
                case 1:
                    CitroG.sound.play(Paths.sound('intro2'));
                    var readySprite = new CitroSprite(0, 0);
                    readySprite.loadGraphic(Paths.image('ready'));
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
                    CitroG.sound.play(Paths.sound('intro1'));
                    var setSprite = new CitroSprite(0, 0);
                    setSprite.loadGraphic(Paths.image('set'));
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
                    CitroG.sound.play(Paths.sound('introGo'));
                    var goSprite = new CitroSprite(0, 0);
                    goSprite.loadGraphic(Paths.image('go'));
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
        if (leaving) { super.update(delta); return; }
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

        callOnLuas('onUpdate', [elapsed]);

        if (pendingLuaAction != null) {
            var action:String = pendingLuaAction;
            pendingLuaAction = null;
            switch (action) {
                case 'restart':
                    quitSong(true);
                    return;
                case 'exit':
                    quitSong(false);
                    return;
                case 'loadsong':
                    var songName:String = pendingLuaSong;
                    pendingLuaSong = null;
                    try {
                        PlayState.SONG = Song.loadFromJson(songName, songName);
                    } catch (e:Dynamic) {
                        trace('loadSong failed: ' + e);
                        return;
                    }
                    quitSong(true);
                    return;
            }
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
            setOnLuas('mustHitSection', section.mustHitSection);
            setOnLuas('gfSection', section.gfSection);
            setOnLuas('altAnim', section.altAnim);
            callOnLuas('onSectionHit', [currentSection]);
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
            callOnLuas('onBeatHit', [beat]);
        }
        var step:Int = Math.floor(songPosition / (crochet / 4));
        if (startedCountdown && step != lastStep) {
            lastStep = step;
            callOnLuas('onStepHit', [step]);
        }
        setOnLuas('curBeat', beat);
        setOnLuas('curDecBeat', songPosition / crochet);
        setOnLuas('curStep', step);
        setOnLuas('curDecStep', songPosition / (crochet / 4));
        setOnLuas('health', health);

        if (practiceMode && health < 0) health = 0;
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
        
        if (camFollow.dirty) {
            camTargetX = camFollow.x - CitroG.WIDTH / 2;
            camTargetY = camFollow.y - CitroG.HEIGHT / 2;
            camFollow.dirty = false;
        } else {
            camFollow.sync(camTargetX + CitroG.WIDTH / 2, camTargetY + CitroG.HEIGHT / 2);
        }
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
                if (note.mustPress && !botplay) {
                    // Hold pieces count while the button is held down.
                    hit = note.isSustainNote
                        ? songPosition >= note.strumTime && checkNoteHeld(note.noteData)
                        : checkNotePress(note.noteData) && note.canBeHit(songPosition);
                } else {
                    // Opponent notes, and the player's notes in botplay, are hit on time.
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
                    // gf note: girlfriend sings it, the character of that side does not.
                    var singer:Character = note.gfNote ? gf : (note.mustPress ? boyfriend : dad);
                    if (note.mustPress) {
                        hitThisFrame[note.noteData] = true;
                        if (!note.isSustainNote) spawnNoteSplash(note);
                        health = Math.min(2.0, health + (note.isSustainNote ? 0.004 : 0.023) * healthGain);
                        if (singer != null) singer.sing(anim, !note.isSustainNote);
                        songHits++;
                        combo++;
                        addScore(note.isSustainNote ? 10 : 350);
                        updateRating();
                        callOnLuas('goodNoteHit', [i, note.noteData, '', note.isSustainNote]);
                    } else {
                        hitDadThisFrame[note.noteData] = true;
                        if (singer != null) singer.sing(anim, !note.isSustainNote);
                        callOnLuas('opponentNoteHit', [i, note.noteData, '', note.isSustainNote]);
                    }
                    note.visible = false;
                }

                if (note.visible && songPosition > note.strumTime + 350) {
                    if (note.mustPress) {
                        health -= (note.isSustainNote ? 0.008 : 0.0475) * healthLoss;
                        if (instakill) health = -1;
                        songMisses++;
                        combo = 0;
                        updateRating();
                        callOnLuas('noteMiss', [i, note.noteData, '', note.isSustainNote]);
                    }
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
                    var held = botplay ? hitThisFrame[idx] : switch(idx) {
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

        if (health <= 0 && !practiceMode && !botplay) { failSong(); return; }
        if (startedCountdown && songPosition >= songLength) { endSong(); return; }
        if (HID.keyPressed(HIDKey.SELECT)) { leaveSong(); return; }
        if (HID.keyPressed(HIDKey.START)) openPause();
        super.update(delta);
        callOnLuas('onUpdatePost', [elapsed]);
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

    public function triggerEvent(eventName:String, value1:String, value2:String):Void {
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
            case "Change Character":
                changeCharacter(charTypeFromString(value1), value2.trim());
        }
        callOnLuas('onEvent', [eventName, value1, value2]);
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
        leaving = true;
        stopSongAudio();
        closeLuas();
        if (restart) CitroG.switchState(new PlayState());
        else CitroG.switchState(new FreeplayState());
    }

    function stopSongAudio():Void {
        if (instSound != null) instSound.stop();
        if (voicesSound != null) voicesSound.stop();
    }

    public function endSong():Void {
        leaving = true;
        callOnLuas('onEndSong');
        stopSongAudio();
        closeLuas();
        CitroG.switchState(new FreeplayState());
    }

    function leaveSong():Void {
        leaving = true;
        stopSongAudio();
        closeLuas();
        CitroG.switchState(new FreeplayState());
    }

    /** Health ran out: show the game over screen (Psych's GameOverSubstate). */
    function failSong():Void {
        if (isDead) return;
        isDead = true;
        leaving = true;
        callOnLuas('onGameOver');
        stopSongAudio();
        openSubstate(new GameOverSubstate());
    }

    override public function destroy():Void {
        #if LUA_ALLOWED
        if (luaArray != null && luaArray.length > 0) closeLuas();
        #end
        stopSongAudio();
        super.destroy();
    }

    public function addScore(value:Int):Void {
        songScore += value;
        setOnLuas('score', songScore);
    }

    public function updateRating():Void {
        var total:Int = songHits + songMisses;
        ratingPercent = total <= 0 ? 1.0 : songHits / total;
        ratingName = ratingPercent >= 1 ? 'Perfect!!' : (ratingPercent >= 0.9 ? 'Sick!' : (ratingPercent >= 0.8 ? 'Good' : (ratingPercent >= 0.7 ? 'Bad' : 'Shit')));
        ratingFC = songMisses == 0 ? (songHits > 0 ? 'FC' : '') : '';
        setOnLuas('misses', songMisses);
        setOnLuas('hits', songHits);
        setOnLuas('combo', combo);
        setOnLuas('rating', ratingPercent);
        setOnLuas('ratingName', ratingName);
        setOnLuas('ratingFC', ratingFC);
    }

    public function setOnLuas(variable:String, value:Dynamic):Void {
        #if LUA_ALLOWED
        if (luaArray == null) return;
        for (script in luaArray) {
            if (script != null && !script.closed) script.set(variable, value);
        }
        #end
    }

    /** Loads a character and its health icon (hidden) so Change Character / addCharacterToList can swap instantly. */
    public function addCharacterToList(name:String, type:Int):Void {
        if (name == null || name.length == 0 || charMaps[type].exists(name)) return;
        var c:Character = makeCharacter(type, name);
        c.visible = false;
        charMaps[type].set(name, c);
        cam.add(c);

        var iconName:String = c.healthIcon;
        if (!iconMaps[type].exists(iconName)) {
            var icon:HealthIcon = new HealthIcon(iconP1.x, iconP1.y, iconName, type == 0);
            icon.setShown(false);
            iconMaps[type].set(iconName, icon);
            add(icon);
        }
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
        callOnLuas('onMoveCamera', [isDad ? 'dad' : 'bf']);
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

/** Focus point of the camera, compatible with Psych's camFollow object used by Lua scripts. */
class CamFollowPoint {
    public var dirty:Bool = false;
    public var x(default, set):Float = 0;
    public var y(default, set):Float = 0;

    function set_x(value:Float):Float {
        x = value;
        dirty = true;
        return value;
    }

    function set_y(value:Float):Float {
        y = value;
        dirty = true;
        return value;
    }

    public function new() {}

    /** Updates the point without marking it dirty (the camera moved on its own). */
    public function sync(px:Float, py:Float):Void {
        x = px;
        y = py;
        dirty = false;
    }
}
