package;
import citro.object.CitroAnimate;
import citro.CitroG;
import PlayState;
import editors.EditorPlayState;

class Note extends CitroAnimate {
    public var strumTime:Float;
    public var noteData:Int;
    public var mustPress:Bool;
    public var wasGoodHit:Bool = false;
    public var isSustainNote:Bool = false;
    public var isSustainEnd:Bool = false;
    public var distance:Float = 0;
    public var player:Int;
    public var sustainLength:Float = 0;
    public var tail:Array<Note> = [];

    public function new(strumTime:Float, noteData:Int, mustPress:Bool, player:Int, isSustain:Bool = false) {
        var skin:String = 'NOTE_assets';
        if (PlayState.SONG != null && PlayState.SONG.arrowSkin != null && PlayState.SONG.arrowSkin.length > 0) {
            skin = PlayState.SONG.arrowSkin;
        } else if (EditorPlayState.SONG != null && EditorPlayState.SONG.arrowSkin != null && EditorPlayState.SONG.arrowSkin.length > 0) {
            skin = EditorPlayState.SONG.arrowSkin;
        }
        
        super('romfs:/assets/images/' + skin + '.cea');
        this.strumTime = strumTime;
        this.noteData = noteData;
        this.mustPress = mustPress;
        this.player = player;
        this.isSustainNote = isSustain;
        this.scale.set(0.5, 0.5);
        this.bottom = false;
        
        var spacing:Float = 40.0;
        var baseX:Float = player == 1 ? 200.0 : 40.0;
        this.x = baseX + (noteData * spacing);
        
        updateAnimation();
    }

    function updateAnimation():Void {
        if (isSustainEnd) {
            var endAnim = switch(noteData) {
                case 0: "pruple end hold";
                case 1: "blue hold end";
                case 2: "green hold end";
                case 3: "red hold end";
                default: "pruple end hold";
            }
            this.play(endAnim);
        } else if (isSustainNote) {
            var sustainAnim = switch(noteData) {
                case 0: "purple hold piece";
                case 1: "blue hold piece";
                case 2: "green hold piece";
                case 3: "red hold piece";
                default: "purple hold piece";
            }
            this.play(sustainAnim);
        } else {
            var colorAnim = switch(noteData) {
                case 0: "purple";
                case 1: "blue";
                case 2: "green";
                case 3: "red";
                default: "purple";
            }
            this.play(colorAnim);
        }
    }

    override public function update():Bool {
        super.update();
        
        var currentSongPos:Float = 0;
        var currentSpeed:Float = 1.0;
        if (PlayState.instance != null) {
            currentSongPos = PlayState.instance.songPosition;
            currentSpeed = PlayState.instance.songSpeed;
        } else if (EditorPlayState.instance != null) {
            currentSongPos = EditorPlayState.instance.songPosition;
            currentSpeed = EditorPlayState.instance.songSpeed;
        }
        
        var scrollSpeed:Float = 0.35 * currentSpeed; 
        this.distance = -scrollSpeed * (currentSongPos - strumTime);
        
        var baseY:Float = 20.0;
        this.y = baseY + this.distance;
        
        return true;
    }

    public function canBeHit(songPosition:Float):Bool {
        return Math.abs(strumTime - songPosition) < 150;
    }
}