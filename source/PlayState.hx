package;
import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroCamera;
import citro.object.CitroSprite;
import citro.backend.CitroTimer;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import Controls;
import Song.SwagSong;

class PlayState extends CitroState {
    public static var SONG:SwagSong = null;
    public var boyfriend:Character;
    public var dad:Character;
    public var gf:Character;
    public var notes:Array<Note> = [];
    public var unspawnNotes:Array<Note> = [];
    public var strumLineNotes:Array<StrumNote> = [];
    public var noteSplashes:Array<NoteSplash> = [];

    public var stageData:StageFile;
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
    public var crochet:Float = 60000 / bpm;
    
    public var stageBg:CitroSprite;
    public var stageFront:CitroSprite;
    public var controls:Controls;

    override public function create():Void {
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
        
        camCurrentX = CitroG.WIDTH / 2;
        camCurrentY = CitroG.HEIGHT / 2;
        moveCamera(false);
        
        generateSong();
        generateStaticArrows();
        startCountdown();
        super.create();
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
        startedCountdown = true;
        songPosition = -crochet * 5;
        CitroTimer.start(crochet / 1000, function() {}, 5);
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        if (startedCountdown) songPosition += elapsed * 1000 * playbackRate;
        var lerpSpeed:Float = 3.5 * stageData.camera_speed * elapsed;
        camCurrentX = camCurrentX + (camTargetX - camCurrentX) * lerpSpeed;
        camCurrentY = camCurrentY + (camTargetY - camCurrentY) * lerpSpeed;
  
        cam.x = camCurrentX;
        cam.y = camCurrentY;

        var timePerSection:Float = (60 / SONG.bpm) * 1000 * 4;
        var newSection:Int = Math.floor(Math.max(0, songPosition) / timePerSection);
        if (newSection != currentSection && newSection < SONG.notes.length) {
            currentSection = newSection;
            moveCamera(!SONG.notes[currentSection].mustHitSection);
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
                
                if (HID.keyPressed(getKeyForNote(note.noteData)) && note.canBeHit(songPosition)) {
                    note.wasGoodHit = true;
                    spawnNoteSplash(note);
                    
                    cam.members.remove(note);
                    notes.remove(note);
                    note.destroy();
                }
                
                if (songPosition > note.strumTime + 350) {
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

        if (HID.keyPressed(HIDKey.B)) CitroG.state.switchState(new FreeplayState());
        super.update(delta);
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

    function getKeyForNote(noteData:Int):HIDKey {
        return switch(noteData) {
            case 0: controls.NOTE_LEFT;
            case 1: controls.NOTE_DOWN;
            case 2: controls.NOTE_UP;
            case 3: controls.NOTE_RIGHT;
            default: HIDKey.A;
        }
    }
}