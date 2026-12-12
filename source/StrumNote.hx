package;
import citro.object.CitroAnimate;

class StrumNote extends CitroAnimate {
    public var noteData:Int;
    public var player:Int;
    public var resetAnim:Float = 0;

    public function new(x:Float, y:Float, noteData:Int, player:Int) {
        var skin:String = 'NOTE_assets';
        if (PlayState.SONG != null && PlayState.SONG.arrowSkin != null && PlayState.SONG.arrowSkin.length > 0) {
            skin = PlayState.SONG.arrowSkin;
        }
        
        super('romfs:/assets/images/' + skin + '.cea');
        this.x = x;
        this.y = y;
        this.noteData = noteData;
        this.player = player;
        this.scale.set(0.35, 0.35);
        
        playAnim('static');
    }

    public function playAnim(anim:String, ?force:Bool = false):Void {
        if (anim == 'static') {
            var staticAnim = switch(noteData) {
                case 0: "arrowLEFT";
                case 1: "arrowDOWN";
                case 2: "arrowUP";
                case 3: "arrowRIGHT";
                default: "arrowLEFT";
            }
            this.play(staticAnim, force);
        } else {
            this.play(anim, force);
        }
    }

    override public function update(delta:Int):Void {
        if (resetAnim > 0) {
            resetAnim -= delta / 1000.0;
            if (resetAnim <= 0) {
                playAnim('static');
                resetAnim = 0;
            }
        }
        super.update(delta);
    }
}