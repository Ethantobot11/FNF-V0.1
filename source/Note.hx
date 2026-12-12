package;
import citro.object.CitroAnimate;
import citro.CitroG;
import PlayState;

class Note extends CitroAnimate {
    public var strumTime:Float;
    public var noteData:Int;
    public var mustPress:Bool;
    public var wasGoodHit:Bool = false;
    public var isSustainNote:Bool = false;
    public var distance:Float = 0;

    public function new(strumTime:Float, noteData:Int, mustPress:Bool, isSustain:Bool = false) {
        var skin:String = 'NOTE_assets';
        super('romfs:/assets/images/' + skin + '.cea');
        this.strumTime = strumTime;
        this.noteData = noteData;
        this.mustPress = mustPress;
        this.isSustainNote = isSustain;
        this.scale.set(0.35, 0.35);
        
        var staticAnim = switch(noteData) {
            case 0: "arrowLEFT"; case 1: "arrowDOWN"; case 2: "arrowUP"; case 3: "arrowRIGHT";
            default: "arrowLEFT";
        }
        this.play(staticAnim);
    }

    override public function update():Bool {
        super.update();
        var speed:Float = 1.0;
        if (PlayState.instance != null) speed = PlayState.instance.songSpeed;
        
        var scrollSpeed:Float = 0.25 * speed;
        this.distance = -scrollSpeed * (PlayState.instance.songPosition - strumTime);
        this.y = 16.0 + this.distance;
        return true;
    }

    public function canBeHit(songPosition:Float):Bool {
        return Math.abs(strumTime - songPosition) < 150;
    }
}