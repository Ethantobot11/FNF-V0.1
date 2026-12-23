package objects;
import citro.object.CitroAnimate;
import citro.CitroG;
import states.PlayState;

class Note extends CitroAnimate {
    public var strumTime:Float;
    public var noteData:Int;
    public var mustPress:Bool;
    public var wasGoodHit:Bool = false;
    public var isSustainNote:Bool = false;
    public var isSustainEnd:Bool = false;
    
    public var gfNote:Bool = false;
    public var distance:Float = 0;
    public var player:Int;
    public var sustainLength:Float = 0;
    public var tail:Array<Note> = [];
    public var strumY:Float = 20.0;
    public var laneX:Float = 0;
    public var nominalW:Float = 0;
    public var nominalH:Float = 0;
    public var curOffX:Float = 0;
    public var spawnedToState:Bool = false;
    public var noteType:String = '';
    public var noAnimation:Bool = false;
    public var noteSkin:String = 'NOTE_assets';
    public var laneWidth:Float = 38.5;

    public function new(strumTime:Float, noteData:Int, mustPress:Bool, player:Int, isSustain:Bool = false) {
        this.strumTime = strumTime;
        this.noteData = noteData;
        this.mustPress = mustPress;
        this.player = player;
        super(Paths.cea('NOTE_assets'));
        this.scale.set(StrumNote.ARROW_SCALE, StrumNote.ARROW_SCALE);
        this.bottom = false;
        reset(strumTime, noteData, mustPress, player, isSustain);
    }

    public function reset(strumTime:Float, noteData:Int, mustPress:Bool, player:Int, isSustain:Bool):Void {
        this.strumTime = strumTime;
        this.noteData = noteData;
        this.mustPress = mustPress;
        this.player = player;
        this.isSustainNote = isSustain;
        this.isSustainEnd = false;
        this.wasGoodHit = false;
        this.gfNote = false;
        this.visible = true;
        this.exists = true;
        this.scale.set(StrumNote.ARROW_SCALE, StrumNote.ARROW_SCALE);
        this.sliceCount = 0;
        this.sliceInvert = false;
        GlitchEffect.reset(this);
        var spacing:Float = StrumNote.ARROW_SPACING;
        var baseX:Float = player == 1 ? StrumNote.PLAYER_X : StrumNote.OPPONENT_X;
        this.laneX = baseX + (noteData * spacing);
        this.laneWidth = 38.5;
        this.y = strumY;
        this.x = laneX;
        updateAnimation();
        nominalW = this.width;
        nominalH = this.height;
        syncLane();
        reCenter();
    }

    function updateAnimation():Void {
        var anim:String = if (isSustainEnd) switch(noteData) {
            case 0: "pruple end hold"; case 1: "blue hold end"; case 2: "green hold end"; case 3: "red hold end"; default: "pruple end hold";
        } else if (isSustainNote) switch(noteData) {
            case 0: "purple hold piece"; case 1: "blue hold piece"; case 2: "green hold piece"; case 3: "red hold piece"; default: "purple hold piece";
        } else switch(noteData) {
            case 0: "purple"; case 1: "blue"; case 2: "green"; case 3: "red"; default: "purple";
        }
        this.play(anim, true);

        var key = anim + '-0';
        if (frames != null && frames.exists(key)) {
            curOffX = frames.get(key).offsetX;
        } else {
            curOffX = 0;
        }
    }

    public function setSustainEnd():Void {
        isSustainEnd = true;
        updateAnimation();
        nominalW = this.width;
        nominalH = this.height;
        reCenter();
    }

    /** Swaps the note skin (NOTE_assets, CorruptedNotes, ...). */
    public function setNoteSkin(skin:String):Void {
        if (skin == null || skin == noteSkin) return;
        var previous:String = noteSkin;
        noteSkin = skin;
        reloadCEA(Paths.cea(skin), '');
        if (atlasSprite == null) {
            noteSkin = previous;
            return;
        }
        updateAnimation();
        nominalW = this.width;
        nominalH = this.height;
        reCenter();
    }

    inline function reCenter():Void {
        this.x = laneX + (laneWidth - this.width * scale.x) * 0.5;
    }

    /** Keeps a note on its strum lane, even when the strums are moved/swapped. */
    function syncLane():Void {
        if (PlayState.instance == null) return;
        var strums:Array<StrumNote> = PlayState.instance.strumLineNotes;
        var idx:Int = noteData + (mustPress ? 4 : 0);
        if (idx < 0 || idx >= strums.length) return;
        var strum:StrumNote = strums[idx];
        if (strum == null) return;
        laneX = strum.staticX;
        laneWidth = strum.nominalW * strum.scale.x;
        strumY = strum.staticY;
    }

    override public function update():Bool {
        if (!visible) return false;
        syncLane();
        reCenter();

        var currentSongPos:Float = 0;
        var currentSpeed:Float = 1.0;
        if (PlayState.instance != null) {
            currentSongPos = PlayState.instance.songPosition;
            currentSpeed = PlayState.instance.songSpeed;
        }
        var scrollSpeed:Float = 0.45 * currentSpeed;
        this.y = strumY - scrollSpeed * (currentSongPos - strumTime);

        if (noteType != null && noteType.toLowerCase().indexOf('glitch') != -1) {
            GlitchEffect.apply(this, currentSongPos);
            this.scale.x = StrumNote.ARROW_SCALE + Math.sin(currentSongPos * 0.03) * 0.08;
            // Slice the note into offset bands for the Pibby-style glitch look.
            sliceCount = 3;
            sliceHeight = 18;
            sliceJitter = 4;
            sliceInvert = true;
        }

        // Notes spawn up to 800 ms early; skip drawing the ones still offscreen.
        if (!isOnScreen()) return false;
        return super.update();
    }

    public function canBeHit(songPosition:Float):Bool {
        return Math.abs(strumTime - songPosition) < 150;
    }
}
