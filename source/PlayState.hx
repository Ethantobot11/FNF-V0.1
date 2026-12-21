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
    var isSustainStart:Bool;
    var gfNote:Bool;
    var noteType:String;
}

class PlayState extends MusicBeatState {
    static inline var MAX_ACTIVE_NOTES:Int = 35;
    /** Each sustain piece is stretched to cover this many normal pieces, cutting draw calls. */
    static inline var HOLD_STRETCH:Float = 3.0;
    public static var instance:PlayState;
    public static var SONG:Song = null;
    /** Playtesting from the chart editor: exits go back to the editor instead of Freeplay. */
    public static var editorMode:Bool = false;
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

    
    public var charMaps:Array<Map<String, Character>> = [new Map(), new Map(), new Map()];
    
    public var iconMaps:Array<Map<String, HealthIcon>> = [new Map(), new Map(), new Map()];

    public var stageData:StageData.StageFile;
    public var cam:CitroCamera;
    
    public var camHUD:LuaCameraProxy = new LuaCameraProxy();
    public var camOther:LuaCameraProxy = new LuaCameraProxy();
    
    public var playerStrums:StrumGroup = new StrumGroup();
    public var opponentStrums:StrumGroup = new StrumGroup();
    
    public var camFollow:CamFollowPoint = new CamFollowPoint();
    /** Psych-compatible alias so modcharts can read/write the camera target. */
    public var camFollowPos:CamFollowPoint;
    public var camTargetX:Float = 0;
    public var camTargetY:Float = 0;
    public var camCurrentX:Float = 0;
    public var camCurrentY:Float = 0;
    public var cameraSpeed:Float = 1.0;
    public var defaultCamZoom:Float = 0.9;
    public var camZooming:Bool = false;
    public var isCameraOnForcedPos:Bool = false;
    public var isPixelStage:Bool = false;
    public var boyfriendCameraOffset:Array<Float> = [0, 0];
    public var opponentCameraOffset:Array<Float> = [0, 0];
    public var girlfriendCameraOffset:Array<Float> = [0, 0];
    public var currentSection:Int = 0;
    var lastBeat:Int = -100;
    var lastStep:Int = -100;
    public var songSpeed:Float = 1.0;
    public var playbackRate:Float = 1.0;

    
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
    var stageBgBottom:CitroSprite;

    function addBottomBackground(image:String, x:Float, y:Float, sx:Float, sy:Float):Void {
        stageBgBottom = new CitroSprite(x, y);
        stageBgBottom.loadGraphic(Paths.image(image));
        stageBgBottom.scale.set(sx, sy);
        stageBgBottom.bottom = true;
        add(stageBgBottom);
    }

    var phillySky:CitroSprite;
    var phillyCity:CitroSprite;
    var phillyWindow:CitroSprite;
    var phillyBehindTrain:CitroSprite;
    var phillyStreet:CitroSprite;
    var phillyTrain:CitroSprite;
    var phillyTrainMoving:Bool = false;
    var phillyLightIndex:Int = -1;
    static var phillyLightsColors:Array<Int> = [0xFF31A2FD, 0xFF31FD8C, 0xFFFB33F5, 0xFFFD4531, 0xFFFBA633];
    
    public var inCutscene:Bool = false;

    public var sectionBoundaries:Array<Float> = [];
    public var sectionStepStarts:Array<Int> = [];
    public var sectionBPMs:Array<Float> = [];
    public var sectionMustHit:Array<Bool> = [];

    public var instSound:CitroSound;
    public var voicesSound:CitroSound;
    public var voicesSound2:CitroSound;
    public var musicStarted:Bool = false;
    var musicWasPlaying:Bool = false;
    public var paused:Bool = false;
    var resumeInstIn:Float = 0;
    var resumeVoicesIn:Float = 0;
    var hbX:Float = 40;
    var hbY:Float = 30;
    var hbW:Float = 320;
    static inline var ICON_W:Float = 45.0;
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
        var isGfDad:Bool = type == 1 && name != null && name.toLowerCase().startsWith('gf');
        var pos = switch (type) {
            case 0: stageData.boyfriend;
            case 1: isGfDad ? stageData.girlfriend : stageData.opponent;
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
        Conductor.mapBPMChanges(SONG);
        Conductor.changeBPM(SONG.bpm);

        
        var scrollType:String = Std.string(ClientPrefs.getGameplaySetting('scrolltype', 'multiplicative'));
        var scrollSpd:Float = settingFloat('scrollspeed');
        songSpeed = scrollType == 'constant' ? scrollSpd : 1.0 * scrollSpd;
        healthGain = settingFloat('healthgain');
        healthLoss = settingFloat('healthloss');
        instakill = ClientPrefs.getGameplaySetting('instakill', false) == true;
        practiceMode = ClientPrefs.getGameplaySetting('practice', false) == true;
        botplay = ClientPrefs.getGameplaySetting('botplay', false) == true;

        var accTime:Float = 0;
        var accSteps:Int = 0;
        var curBpm:Float = SONG.bpm;
        for (section in SONG.notes) {
            if (section != null && section.changeBPM && section.bpm > 0) curBpm = section.bpm;
            sectionBoundaries.push(accTime);
            sectionStepStarts.push(accSteps);
            sectionBPMs.push(curBpm);
            sectionMustHit.push(section.mustHitSection);
            var beats = section.sectionBeats > 0 ? section.sectionBeats : 4.0;
            accSteps += Math.round(beats * 4);
            accTime += (60 / curBpm) * 1000 * beats;
        }
        sectionBoundaries.push(accTime + 10000);
        
        var stageName:String = SONG.stage != null && SONG.stage.length > 0 ? SONG.stage : 'stage';
        // Week 3 / Pico uses the Philly stage even when the chart has no stage field.
        if (stageName == 'stage') {
            var p1:String = SONG.player1 != null ? SONG.player1.toLowerCase() : '';
            var p2:String = SONG.player2 != null ? SONG.player2.toLowerCase() : '';
            if (p1.startsWith('pico') || p2.startsWith('pico')) stageName = 'philly';
        }
        stageData = StageData.getStageFile(stageName);
        defaultCamZoom = stageData.defaultZoom;
        isPixelStage = stageData.isPixelStage;
        camFollowPos = camFollow;
        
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
            addBottomBackground('stageback', stageBg.x, stageBg.y, stageBg.scale.x, stageBg.scale.y);
        } else if (stageName == 'philly') {
            phillySky = new CitroSprite(-100 * StageData.SCALE, 0);
            phillySky.loadGraphic(Paths.image('philly/sky'));
            // Make sure the sky covers the whole screen on 3DS.
            var coverScale:Float = Math.max(CitroG.WIDTH / phillySky.sheetWidth, CitroG.HEIGHT / phillySky.sheetHeight);
            phillySky.scale.set(coverScale, coverScale);
            cam.add(phillySky);

            phillyCity = new CitroSprite(-10 * StageData.SCALE, 0);
            phillyCity.loadGraphic(Paths.image('philly/city'));
            phillyCity.scale.set(StageData.SCALE * 0.85, StageData.SCALE * 0.85);
            cam.add(phillyCity);

            phillyWindow = new CitroSprite(phillyCity.x, phillyCity.y);
            phillyWindow.loadGraphic(Paths.image('philly/window'));
            phillyWindow.scale.set(StageData.SCALE * 0.85, StageData.SCALE * 0.85);
            phillyWindow.alpha = 0;
            cam.add(phillyWindow);

            phillyBehindTrain = new CitroSprite(-40 * StageData.SCALE, 50 * StageData.SCALE);
            phillyBehindTrain.loadGraphic(Paths.image('philly/behindTrain'));
            phillyBehindTrain.scale.set(StageData.SCALE, StageData.SCALE);
            cam.add(phillyBehindTrain);

            phillyTrain = new CitroSprite(2000 * StageData.SCALE, 360 * StageData.SCALE);
            phillyTrain.loadGraphic(Paths.image('philly/train'));
            phillyTrain.scale.set(StageData.SCALE, StageData.SCALE);
            cam.add(phillyTrain);

            phillyStreet = new CitroSprite(-40 * StageData.SCALE, 50 * StageData.SCALE);
            phillyStreet.loadGraphic(Paths.image('philly/street'));
            phillyStreet.scale.set(StageData.SCALE, StageData.SCALE);
            cam.add(phillyStreet);
            addBottomBackground('philly/sky', phillySky.x, phillySky.y, phillySky.scale.x, phillySky.scale.y);
        }
        
        parseEvents();

        gf = makeCharacter(2, SONG.gfVersion);
        dad = makeCharacter(1, SONG.player2);
        boyfriend = makeCharacter(0, SONG.player1);
        charMaps[2].set(gf.characterName, gf);
        charMaps[1].set(dad.characterName, dad);
        charMaps[0].set(boyfriend.characterName, boyfriend);
        // In the tutorial (and other GF-as-opponent charts) the separate GF is
        // not needed because dad is the GF character.
        if (dad != null && gf != null && dad.characterName.toLowerCase().startsWith('gf')) gf.visible = false;
        preloadEventCharacters();
        
        
        addCharactersToCam(2, gf);
        addCharactersToCam(1, dad);
        addCharactersToCam(0, boyfriend);

        generateStaticArrows();
        loadLuaScripts(stageName);
        callOnLuas('onCreate');

        var barWidth:Float = CitroG.BOTTOM_WIDTH - 40;
        var barHeight:Float = 15.0;
        var barX:Float = 20;
        var barY:Float = 200.0;
        hbX = barX; hbY = barY; hbW = barWidth;

        healthBarBg = new CitroSprite(barX, barY);
        healthBarBg.makeGraphic(barWidth, barHeight, 0xFF464646);
        healthBarBg.bottom = true;
        add(healthBarBg);

        var dadColor = (dad != null) ? dad.healthColor : 0xFFAF66CE; 
        var bfColor = (boyfriend != null) ? boyfriend.healthColor : 0xFF31B0D1;

        healthBarDad = new CitroSprite(barX, barY);
        healthBarDad.makeGraphic(barWidth, barHeight, dadColor);
        healthBarDad.bottom = true;
        add(healthBarDad);

        healthBarBf = new CitroSprite(barX, barY);
        healthBarBf.makeGraphic(barWidth, barHeight, bfColor);
        healthBarBf.bottom = true;
        add(healthBarBf);

        var p1Icon = (boyfriend != null && boyfriend.healthIcon != null && boyfriend.healthIcon != "") ? boyfriend.healthIcon : SONG.player1;
        var p2Icon = (dad != null && dad.healthIcon != null && dad.healthIcon != "") ? dad.healthIcon : SONG.player2;
        
        iconP1 = new HealthIcon(barX + (barWidth * 0.5) - 25, barY - 15, p1Icon, true);
        iconP2 = new HealthIcon(barX + (barWidth * 0.5) - 25, barY - 15, p2Icon, false);
        iconP1.bottom = true;
        iconP2.bottom = true;
        add(iconP1);
        add(iconP2);
        iconMaps[0].set(p1Icon, iconP1);
        iconMaps[1].set(p2Icon, iconP2);

        
        for (type in 0...2) {
            for (name => c in charMaps[type]) {
                var iconName = c.healthIcon;
                if (iconMaps[type].exists(iconName)) continue;
                var icon = new HealthIcon(barX + (barWidth * 0.5) - 25, barY - 15, iconName, type == 0);
                icon.bottom = true;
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
        startCountdown();
        callOnLuas('onCreatePost');
        
        super.create();
    }

    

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

    

    public static function charTypeFromString(v:String):Int {
        return switch (v.toLowerCase().trim()) {
            case 'gf', 'girlfriend', '2': 2;
            case 'dad', 'opponent', '1': 1;
            default: 0;
        }
    }

    
    function preloadEventCharacters():Void {
        for (ev in eventNotes) {
            if (Std.string(ev[2]) != 'Change Character') continue;
            var type = charTypeFromString(ev.length > 3 ? Std.string(ev[3]) : '0');
            var name = ev.length > 4 ? Std.string(ev[4]).trim() : '';
            if (name == '' || findInMap(charMaps[type], name) != null) continue;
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

    
    static function findInMap<T>(map:Map<String, T>, name:String):T {
        if (name == null) return null;
        var found:T = map.get(name);
        if (found != null) return found;
        var lower:String = name.toLowerCase();
        for (key in map.keys()) {
            if (key.toLowerCase() == lower) return map.get(key);
        }
        return null;
    }

    public function changeCharacter(type:Int, name:String):Void {
        if (name == null) return;
        name = name.trim();
        var next:Character = findInMap(charMaps[type], name);
        if (next == null) {
            next = makeCharacter(type, name);
            charMaps[type].set(name, next);
            cam.add(next);
            trace('[Change Character] ' + name + ' : created');
        }

        // If the atlas failed to load (for example because the 3DS ran out of
        // texture memory) do not hide the character we already have.
        if (next.atlasSprite == null) {
            trace('[Change Character] ' + name + ' : atlas failed, keeping current');
            return;
        }

        var cur:Character = switch (type) {
            case 1: dad;
            case 2: gf;
            default: boyfriend;
        };
        if (cur == next) {
            trace('[Change Character] ' + name + ' : already active');
            return;
        }

        switch (type) {
            case 0:
                var bfAlpha:Float = boyfriend.alpha;
                boyfriend.visible = false;
                boyfriend = next;
                boyfriend.alpha = bfAlpha;
                boyfriend.visible = true;
                boyfriend.dance();
                iconP1 = swapIcon(0, iconP1, boyfriend.healthIcon, true);
                healthBarBf.color = boyfriend.healthColor;
                setOnLuas('boyfriendName', boyfriend.characterName);
            case 1:
                var wasGf:Bool = dad.characterName.toLowerCase().startsWith('gf');
                var dadAlpha:Float = dad.alpha;
                dad.visible = false;
                dad = next;
                dad.alpha = dadAlpha;
                dad.visible = true;
                dad.dance();
                iconP2 = swapIcon(1, iconP2, dad.healthIcon, false);
                healthBarDad.color = dad.healthColor;
                if (gf != null) {
                    if (dad.characterName.toLowerCase().startsWith('gf')) gf.visible = false;
                    else if (wasGf) gf.visible = true;
                }
                setOnLuas('dadName', dad.characterName);
            default:
                var gfAlpha:Float = gf.alpha;
                gf.visible = false;
                gf = next;
                gf.alpha = gfAlpha;
                gf.visible = true;
                gf.dance();
                setOnLuas('gfName', gf.characterName);
        }
        trace('[Change Character] ' + name + ' : switched');
    }

    function swapIcon(type:Int, old:HealthIcon, iconName:String, isPlayer:Bool):HealthIcon {
        var icon = findInMap(iconMaps[type], iconName);
        if (icon == null) {
            icon = new HealthIcon(old.x, old.y, iconName, isPlayer);
            iconMaps[type].set(iconName, icon);
            add(icon);
        }
        icon.bottom = true;
        if (old != icon) old.setShown(false);
        icon.setShown(true);
        icon.visible = true;
        return icon;
    }

    function loadEventsFallback():Void {
        var eventsKey:String = Paths.chartKey(SONG.songNameLower, 'events');
        if (!Paths.exists(eventsKey)) return;
        var data:Dynamic = JsonUtil.loadJson(Paths.getPath(eventsKey));
        if (data == null) return;
        var songData:Dynamic = JsonUtil.getFieldTrimmed(data, 'song');
        if (songData == null) return;

        var seen:Map<String, Bool> = new Map();
        for (ev in eventNotes) seen.set(Std.string(ev[0]) + '|' + Std.string(ev[2]) + '|' + Std.string(ev[3]) + '|' + Std.string(ev[4]), true);

        function pushEv(time:Float, name:Dynamic, v1:Dynamic, v2:Dynamic):Void {
            var key:String = time + '|' + Std.string(name) + '|' + Std.string(v1) + '|' + Std.string(v2);
            if (seen.exists(key)) return;
            seen.set(key, true);
            eventNotes.push([time, -1, Std.string(name), Std.string(v1), Std.string(v2)]);
        }

        var sections:Dynamic = JsonUtil.getFieldTrimmed(songData, 'notes');
        if (sections != null) {
            for (sec in (cast sections:Array<Dynamic>)) {
                var secNotes:Dynamic = JsonUtil.getFieldTrimmed(sec, 'sectionNotes');
                if (secNotes == null) continue;
                for (n in (cast secNotes:Array<Dynamic>)) {
                    if (n != null && n.length >= 3 && n[1] == -1) pushEv(Std.parseFloat(Std.string(n[0])), n[2], n.length > 3 ? n[3] : null, n.length > 4 ? n[4] : null);
                }
            }
        }

        var events:Dynamic = JsonUtil.getFieldTrimmed(songData, 'events');
        if (events != null) {
            for (ev in (cast events:Array<Dynamic>)) {
                if (ev == null || ev.length < 2 || !Std.isOfType(ev[1], Array)) continue;
                var time:Float = Std.parseFloat(Std.string(ev[0]));
                for (sub in (cast ev[1]:Array<Dynamic>)) {
                    if (sub != null && sub.length >= 1) pushEv(time, sub[0], sub.length > 1 ? sub[1] : null, sub.length > 2 ? sub[2] : null);
                }
            }
        }
    }

    function parseEvents():Void {
        eventNotes = SONG.events.copy();
        loadEventsFallback();
        eventNotes.sort(function(a, b) {
            var timeA:Float = a[0];
            var timeB:Float = b[0];
            return timeA < timeB ? -1 : (timeA > timeB ? 1 : 0);
        });
        trace('[PlayState] Loaded ' + eventNotes.length + ' events for ' + SONG.songNameLower);
    }

    function loadSoundSafe(path:Null<String>):CitroSound {
        if (path == null) return null;
        #if sys
        if (!sys.FileSystem.exists(path)) return null;
        #end
        try {
            var s:CitroSound = CitroG.sound.load(path);
            s.load();
            return s;
        } catch (e:Dynamic) {
            trace("Sound load failed: " + path + " (" + e + ")");
            return null;
        }
    }

    function eachVoice(fn:CitroSound->Void):Void {
        if (voicesSound != null) fn(voicesSound);
        if (voicesSound2 != null) fn(voicesSound2);
    }

    function startMusic():Void {
        instSound = loadSoundSafe(Paths.inst(SONG.songNameLower));

        voicesSound = null;
        voicesSound2 = null;
        voicesSound = loadSoundSafe(Paths.voices(SONG.songNameLower));
        if (voicesSound == null) {
            // Some mods ship split voice tracks instead of a single Voices.cwav.
            voicesSound = loadSoundSafe(Paths.resolve('songs/' + SONG.songNameLower + '/Voices-Player.cwav'));
            if (voicesSound == null) voicesSound = loadSoundSafe(Paths.resolve('songs/' + SONG.songNameLower + '/Voices-bf.cwav'));
            voicesSound2 = loadSoundSafe(Paths.resolve('songs/' + SONG.songNameLower + '/Voices-Opponent.cwav'));
        }

        if (instSound != null) instSound.play();
        eachVoice(function(v) v.play());
        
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

        
        for (i in 0...MAX_ACTIVE_NOTES) {
            var note = new Note(0, 0, false, 0, false);
            note.visible = false;
            notePool.push(note);
            add(note);
        }

        
        var probe = notePool[0];
        probe.reset(0, 0, false, 0, true);
        var piecePx:Float = probe.height * 0.5;
        probe.visible = false;
        if (piecePx <= 0) piecePx = 22;
        var holdStep:Float = piecePx * HOLD_STRETCH / (0.45 * songSpeed);
        if (holdStep < 10) holdStep = 10;

        for (section in SONG.notes) {
            for (songNotes in section.sectionNotes) {
                var strumTime:Float = songNotes[0];
                var rawNoteData:Float = songNotes[1];
                if (rawNoteData < 0) continue;

                var noteData:Int = Std.int(rawNoteData % 4);
                if (noteData < 0 || noteData > 3) continue;

                var mustPress:Bool = rawNoteData > 3 ? !section.mustHitSection : section.mustHitSection;
                
                var gfNote:Bool = section.gfSection && rawNoteData < 4;
                var susLength:Float = songNotes[2];
                var noteType:String = songNotes.length > 3 && songNotes[3] != null ? Std.string(songNotes[3]).trim() : '';

                addChartNote(strumTime, noteData, mustPress, false, false, gfNote, noteType, false);

                if (susLength > 0) {
                    addChartNote(strumTime, noteData, mustPress, true, false, gfNote, noteType, true);
                    var floorSus:Int = Math.floor(susLength / holdStep);
                    for (susNote in 1...floorSus + 1) {
                        addChartNote(strumTime + (holdStep * susNote), noteData, mustPress, true, susNote == floorSus, gfNote, noteType, false);
                    }
                    if (floorSus < 1) addChartNote(strumTime + susLength, noteData, mustPress, true, true, gfNote, noteType, false);
                }
            }
        }
        
        unspawnNotes.sort(function(a, b) {
            return a.strumTime < b.strumTime ? -1 : (a.strumTime > b.strumTime ? 1 : 0);
        });
        generatedMusic = true;
    }

    function addChartNote(strumTime:Float, noteData:Int, mustPress:Bool, isSustain:Bool, isSustainEnd:Bool, gfNote:Bool, noteType:String = '', isSustainStart:Bool = false):Void {
        unspawnNotes.push({strumTime: strumTime, noteData: noteData, mustPress: mustPress, isSustain: isSustain, isSustainEnd: isSustainEnd, isSustainStart: isSustainStart, gfNote: gfNote, noteType: noteType});
    }

    function spawnNote(data:ChartNote):Void {
        var note = notePool.pop();
        note.reset(data.strumTime, data.noteData, data.mustPress, data.mustPress ? 1 : 0, data.isSustain);
        note.gfNote = data.gfNote;
        note.noteType = data.noteType;
        if (data.isSustainEnd) note.setSustainEnd();
        if (data.isSustain && !data.isSustainStart) note.scale.y = 0.5 * HOLD_STRETCH;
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
            if (resumeVoicesIn <= 0) eachVoice(function(v) v.resume());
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

        
        // Only resync against audio that is actually playing. A failed/empty
        // CWAV reports time 0, which used to freeze the chart at the start.
        if (musicStarted && instSound != null && instSound.isPlaying && resumeInstIn <= 0) {
            var audioTime:Float = instSound.getTime();
            if (Math.abs(songPosition - audioTime) > 40) songPosition = audioTime;
        }

        // End the song when the instrumental actually finishes playing.
        if (musicStarted && instSound != null) {
            if (instSound.isActuallyPlaying()) {
                musicWasPlaying = true;
            } else if (musicWasPlaying) {
                endSong();
                return;
            }
        }

        while (currentSection + 1 < SONG.notes.length
            && currentSection + 1 < sectionBoundaries.length
            && songPosition >= sectionBoundaries[currentSection + 1]) {
            currentSection++;
            var section = SONG.notes[currentSection];
            if (section == null) break;
            if (section.changeBPM && section.bpm > 0) {
                bpm = section.bpm;
                crochet = 60000 / bpm;
                Conductor.changeBPM(section.bpm);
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

        Conductor.songPosition = songPosition;
        var stepF:Float = Conductor.getStep(songPosition);
        var beat:Int = Math.floor(stepF / 4);
        if (startedCountdown && beat != lastBeat) {
            lastBeat = beat;
            if (phillyTrain != null) phillyBeat(beat);
            if (gf != null) gf.onBeat(beat);
            if (dad != null) dad.onBeat(beat);
            if (boyfriend != null) boyfriend.onBeat(beat);
            callOnLuas('onBeatHit', [beat]);
            setOnLuas('curBeat', beat);
            setOnLuas('curDecBeat', stepF / 4);
        }
        var step:Int = Math.floor(stepF);
        if (startedCountdown && step != lastStep) {
            lastStep = step;
            callOnLuas('onStepHit', [step]);
            setOnLuas('curStep', step);
            setOnLuas('curDecStep', stepF);
        }

        if (practiceMode && health < 0) health = 0;
        var percent = health / 2.0;
        if (percent < 0) percent = 0;
        if (percent > 1) percent = 1;
        
        var boundary:Float = hbX + (hbW * (1.0 - percent));
        healthBarDad.scale.x = 1.0 - percent;
        healthBarBf.x = boundary;
        healthBarBf.scale.x = percent;
        
        
        var iconP1X:Float = Math.min(boundary + ICON_GAP, CitroG.BOTTOM_WIDTH - ICON_W);
        var iconP2X:Float = Math.max(boundary - ICON_W - ICON_GAP, 0);
        // Never let the icons pass through each other at full health.
        var maxP2X:Float = iconP1X - ICON_W - ICON_GAP;
        if (iconP2X > maxP2X) iconP2X = Math.max(0, maxP2X);
        iconP1.x = iconP1X;
        iconP1.y = hbY - 15;
        iconP1.setLosing(percent <= 0.2);
        
        iconP2.x = iconP2X;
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
        cam.x = camCurrentX + (cam.targetOffset != null ? cam.targetOffset.x : 0);
        cam.y = camCurrentY + (cam.targetOffset != null ? cam.targetOffset.y : 0);
        updatePhilly(elapsed);
        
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
                    
                    hit = note.isSustainNote
                        ? songPosition >= note.strumTime && checkNoteHeld(note.noteData)
                        : checkNotePress(note.noteData) && note.canBeHit(songPosition);
                } else {
                    // Glitch Miss notes are meant to be missed by the opponent.
                    hit = songPosition >= note.strumTime && note.noteType != 'Glitch Miss Note';
                }

                if (hit) {
                    note.wasGoodHit = true;
                    var anim:String = switch(note.noteData) {
                        case 0: "singLEFT";
                        case 1: "singDOWN";
                        case 2: "singUP";
                        default: "singRIGHT";
                    }
                    
                    var singer:Character = note.gfNote ? gf : (note.mustPress ? boyfriend : dad);
                    if (note.mustPress) {
                        hitThisFrame[note.noteData] = true;
                        health = Math.min(2.0, health + (note.isSustainNote ? 0.004 : 0.023) * healthGain);
                        songHits++;
                        if (note.isSustainNote) {
                            // Sustain ticks are frequent: keep them out of the rating/Lua update path.
                            if (singer != null && singer.heyTimer <= 0) singer.sing(anim, false);
                            songScore += 10;
                        } else {
                            spawnNoteSplash(note);
                            if (singer != null && singer.heyTimer <= 0) singer.sing(anim, true);
                            combo++;
                            addScore(350);
                            updateRating();
                        }
                        if (singer != null && note.noteType != null && note.noteType.indexOf('Glitch') != -1) singer.startGlitch(0.6);
                        callOnLuas('goodNoteHit', [i, note.noteData, '', note.isSustainNote]);
                    } else {
                        hitDadThisFrame[note.noteData] = true;
                        if (singer != null && singer.heyTimer <= 0) singer.sing(anim, !note.isSustainNote);
                        if (singer != null && note.noteType != null && note.noteType.indexOf('Glitch') != -1) singer.startGlitch(0.6);
                        callOnLuas('opponentNoteHit', [i, note.noteData, '', note.isSustainNote]);
                    }
                    note.visible = false;
                }

                if (note.visible && songPosition > note.strumTime + 350) {
                    if (note.mustPress) {
                        health -= (note.isSustainNote ? 0.008 : 0.0475) * healthLoss;
                        if (instakill) health = -1;
                        if (!note.isSustainNote) {
                            songMisses++;
                            combo = 0;
                            updateRating();
                            playMissAnimation(note);
                        }
                        callOnLuas('noteMiss', [i, note.noteData, '', note.isSustainNote]);
                    } else if (note.noteType == 'Glitch Miss Note') {
                        if (dad != null) {
                            dad.startGlitch(0.6);
                            var missDir:String = switch (note.noteData) {
                                case 0: "LEFT";
                                case 1: "DOWN";
                                case 2: "UP";
                                default: "RIGHT";
                            };
                            var missAnim:String = "sing" + missDir + "miss";
                            if (dad.canPlayAnim(missAnim)) dad.playAnim(missAnim, true);
                        }
                    }
                    note.visible = false;
                }
                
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

    function playMissAnimation(note:Note):Void {
        var c:Character = note.gfNote ? gf : boyfriend;
        if (c == null) return;
        var dir:String = switch(note.noteData) {
            case 0: "LEFT";
            case 1: "DOWN";
            case 2: "UP";
            default: "RIGHT";
        };
        var anim:String = "sing" + dir + "miss";
        if (c.canPlayAnim(anim)) {
            c.playAnim(anim, true);
            c.holdTimer = crochet / 4 * 1.1 * c.singDuration;
        }
    }

    public function triggerEvent(eventName:String, value1:String, value2:String):Void {
        var evName:String = eventName == null ? '' : eventName.trim();
        switch (evName) {
            case "Hey!":
                var target:String = value1 == null ? '' : value1.toLowerCase().trim();
                var duration:Float = Std.parseFloat(value2);
                if (Math.isNaN(duration)) duration = 0.6;
                // Psych's Hey! convention: 0 = BF, 1 = GF, 2 = Dad.
                var c:Character = switch (target) {
                    case 'gf', 'girlfriend', '1': gf;
                    case 'dad', 'opponent', '2': dad;
                    default: boyfriend;
                };
                if (c != null) {
                    var anim:String = c.canPlayAnim('hey') ? 'hey' : (c.canPlayAnim('cheer') ? 'cheer' : 'idle');
                    if (c.canPlayAnim(anim)) {
                        c.playAnim(anim, true);
                        c.heyTimer = duration;
                    }
                    trace('[Hey!] ' + target + ' -> ' + c.characterName + ' anim=' + anim);
                }
            case "Change Character":
                changeCharacter(charTypeFromString(value1), value2.trim());
            case "Camera Follow Pos":
                var hasPos:Bool = value1 != null && value1.trim().length > 0 && value2 != null && value2.trim().length > 0;
                if (hasPos) {
                    var camX:Float = Std.parseFloat(value1);
                    var camY:Float = Std.parseFloat(value2);
                    if (Math.isNaN(camX) || Math.isNaN(camY)) hasPos = false;
                    else {
                        camFollow.x = camX * StageData.SCALE;
                        camFollow.y = camY * StageData.SCALE;
                    }
                }
                if (!hasPos) camFollow.sync(camTargetX + CitroG.WIDTH / 2, camTargetY + CitroG.HEIGHT / 2);
            case "Play Animation":
                var target:Character = switch (charTypeFromString(value2)) {
                    case 1: dad;
                    case 2: gf;
                    default: boyfriend;
                };
                if (target != null && value1 != null && value1.trim().length > 0) target.playAnim(value1.trim(), true);
        }
        callOnLuas('onEvent', [evName, value1, value2]);
    }

    function openPause():Void {
        if (paused || CitroG.substate != null || !startedCountdown) return;
        paused = true;
        if (instSound != null) instSound.pause();
        eachVoice(function(v) v.pause());
        openSubstate(new PauseSubState());
    }

    
    public function closePause(resync:Bool):Void {
        paused = false;
        resumeInstIn = 0;
        resumeVoicesIn = 0;
        if (resync && instSound != null && instSound.isPlaying) {
            var audioTime:Float = instSound.getTime();
            songPosition = audioTime;
            var vRef:CitroSound = voicesSound != null ? voicesSound : voicesSound2;
            if (vRef != null && vRef.isPlaying) {
                var diff:Float = audioTime - vRef.getTime();
                if (diff > 5) resumeInstIn = diff;
                else if (diff < -5) resumeVoicesIn = -diff;
            }
        }
        if (resumeVoicesIn <= 0) eachVoice(function(v) v.resume());
        if (instSound != null && resumeInstIn <= 0) instSound.resume();
    }

    public function quitSong(restart:Bool):Void {
        paused = false;
        leaving = true;
        stopSongAudio();
        closeLuas();
        if (editorMode) {
            editorMode = false;
            CitroG.switchState(new editors.ChartingState());
            return;
        }
        if (restart) CitroG.switchState(new PlayState());
        else CitroG.switchState(new FreeplayState());
    }

    function stopSongAudio():Void {
        if (instSound != null) instSound.stop();
        eachVoice(function(v) v.stop());
    }

    public function endSong():Void {
        leaving = true;
        callOnLuas('onEndSong');
        stopSongAudio();
        closeLuas();
        if (editorMode) {
            editorMode = false;
            CitroG.switchState(new editors.ChartingState());
            return;
        }
        CitroG.switchState(new FreeplayState());
    }

    function leaveSong():Void {
        leaving = true;
        stopSongAudio();
        closeLuas();
        if (editorMode) {
            editorMode = false;
            CitroG.switchState(new editors.ChartingState());
            return;
        }
        CitroG.switchState(new FreeplayState());
    }

    
    function failSong():Void {
        if (isDead) return;
        if (editorMode) {
            quitSong(false);
            return;
        }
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
        setOnLuas('health', health);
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

    
    public function addCharacterToList(name:String, type:Int):Void {
        if (name == null || name.length == 0 || charMaps[type].exists(name)) return;
        var c:Character = makeCharacter(type, name);
        c.visible = false;
        charMaps[type].set(name, c);
        cam.add(c);

        var iconName:String = c.healthIcon;
        if (!iconMaps[type].exists(iconName)) {
            var icon:HealthIcon = new HealthIcon(iconP1.x, iconP1.y, iconName, type == 0);
            icon.bottom = true;
            icon.setShown(false);
            iconMaps[type].set(iconName, icon);
            add(icon);
        }
    }

    public function getStrumIndex(note:Note):Int { return note.mustPress ? (note.noteData + 4) : note.noteData; }

    
    public function getStepAt(pos:Float):Float {
        return Conductor.getStep(pos);
    }

    function phillyBeat(beat:Int):Void {
        if (phillyWindow != null && beat % 4 == 0) {
            phillyLightIndex = (phillyLightIndex + 1 + CitroG.random.integer(0, phillyLightsColors.length - 2)) % phillyLightsColors.length;
            phillyWindow.color = cast phillyLightsColors[phillyLightIndex];
            phillyWindow.alpha = 1;
        }
        if (beat % 8 == 4 && !phillyTrainMoving && CitroG.random.boolean(30)) {
            phillyTrainMoving = true;
            CitroG.sound.play(Paths.sound('train_passes'), 0.7);
        }
    }

    function updatePhilly(elapsed:Float):Void {
        if (phillyTrain == null || !phillyTrainMoving) return;
        phillyTrain.x -= 400 * StageData.SCALE * elapsed * 60;
        if (phillyTrain.x < -2000 * StageData.SCALE) {
            phillyTrain.x = 2000 * StageData.SCALE;
            phillyTrainMoving = false;
        }
    }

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


class CamFollowPoint {
    public var dirty:Bool = false;
    public var x(default, set):Float = 0;
    public var y(default, set):Float = 0;

    function set_x(value:Float):Float {
        if (x != value) dirty = true;
        x = value;
        return value;
    }

    function set_y(value:Float):Float {
        if (y != value) dirty = true;
        y = value;
        return value;
    }

    public function new() {}

    
    public function sync(px:Float, py:Float):Void {
        x = px;
        y = py;
        dirty = false;
    }
}
