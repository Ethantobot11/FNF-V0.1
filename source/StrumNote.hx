package;
import citro.object.CitroAnimate;
import citro.CitroG;

class StrumNote extends CitroAnimate {
    public var noteData:Int;
    public var player:Int;
    public var resetAnim:Float = 0;

    public function new(x:Float, y:Float, noteData:Int, player:Int) {
        var skin:String = 'NOTE_assets';
        super('romfs:/assets/images/' + skin + '.cea');
        this.x = x;
        this.y = y;
        this.noteData = noteData;
        this.player = player;
        this.scale.set(0.5, 0.5);
        this.bottom = false;
        playAnim('static');
    }

    public function playAnim(anim:String, ?force:Bool = false):Void {
        if (anim == 'static') {
            var staticAnim = switch(noteData) {
                case 0: "arrowLEFT"; case 1: "arrowDOWN"; case 2: "arrowUP"; case 3: "arrowRIGHT";
                default: "arrowLEFT";
            }
            this.play(staticAnim);
        } else {
            this.play(anim);
        }
    }

    override public function update():Bool {
        super.update();
        if (resetAnim > 0) {
            resetAnim -= CitroG.deltaTime / 1000.0;
            if (resetAnim <= 0) {
                playAnim('static');
                resetAnim = 0;
            }
        }
        return true;
    }
}