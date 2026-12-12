package;
import citro.object.CitroAnimate;

class Note extends CitroAnimate {
    public var strumTime:Float;
    public var noteData:Int;
    public var mustPress:Bool;
    public var wasGoodHit:Bool = false;
    public var isSustainNote:Bool = false;
    public var distance:Float = 0;

    public function new(strumTime:Float, noteData:Int, mustPress:Bool, isSustain:Bool = false) {
        var skin:String = 'NOTE_assets';
        if (PlayState.SONG != null && PlayState.SONG.arrowSkin != null && PlayState.SONG.arrowSkin.length > 0) {
            skin = PlayState.SONG.arrowSkin;
        }
        
        super('romfs:/assets/images/' + skin + '.cea');
        this.strumTime = strumTime;
        this.noteData = noteData;
        this.mustPress = mustPress;
        this.isSustainNote = isSustain;
        this.scale.set(0.35, 0.35);
        
        var staticAnim = switch(noteData) {
            case 0: "arrowLEFT";
            case 1: "arrowDOWN";
            case 2: "arrowUP";
            case 3: "arrowRIGHT";
            default: "arrowLEFT";
        }
        this.play(staticAnim);
    }

    public function update(songPosition:Float):Void {
        var scrollSpeed:Float = 0.25 * PlayState.instance.songSpeed;
        this.distance = -scrollSpeed * (songPosition - strumTime);
        var strumY:Float = 16.0;
        this.y = strumY + this.distance;
    }

    public function canBeHit(songPosition:Float):Bool {
        return Math.abs(strumTime - songPosition) < 150;
    }
}