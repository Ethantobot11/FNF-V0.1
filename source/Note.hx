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
    public var player:Int;

    public function new(strumTime:Float, noteData:Int, mustPress:Bool, player:Int) {
        var skin:String = 'NOTE_assets';
        if (PlayState.SONG != null && PlayState.SONG.arrowSkin != null && PlayState.SONG.arrowSkin.length > 0) {
            skin = PlayState.SONG.arrowSkin;
        }
        
        super('romfs:/assets/images/' + skin + '.cea');
        this.strumTime = strumTime;
        this.noteData = noteData;
        this.mustPress = mustPress;
        this.player = player;
        this.scale.set(0.5, 0.5);
        
        var staticAnim = switch(noteData) {
            case 0: "arrowLEFT"; case 1: "arrowDOWN"; case 2: "arrowUP"; case 3: "arrowRIGHT";
            default: "arrowLEFT";
        }
        this.play(staticAnim);
        this.x = player == 1 ? 240.0 : 40.0;
    }

    override public function update():Bool {
        super.update();
        if (PlayState.instance != null) {
            var speed:Float = PlayState.instance.songSpeed;
            var scrollSpeed:Float = 0.35 * speed;
            this.distance = -scrollSpeed * (PlayState.instance.songPosition - strumTime);
            this.y = 20.0 + this.distance;
        }
        return true;
    }

    public function canBeHit(songPosition:Float):Bool {
        return Math.abs(strumTime - songPosition) < 150;
    }
}