package;
import citro.object.CitroAnimate;
import citro.CitroG;

class StrumNote extends CitroAnimate {
    public var noteData:Int;
    public var player:Int;
    public var resetAnim:Float = 0;
    public var staticX:Float;
    public var staticY:Float;
    public var nominalW:Float = 0;
    public var nominalH:Float = 0;

    public function new(x:Float, y:Float, noteData:Int, player:Int) {
        this.x = x;
        this.y = y;
        this.staticX = x;
        this.staticY = y;
        this.noteData = noteData;
        this.player = player;
        super('romfs:/assets/images/NOTE_assets.cea');
        this.scale.set(0.5, 0.5);
        this.bottom = false;
        playAnim('static');
        nominalW = this.width;
        nominalH = this.height;
    }

    public function playAnim(anim:String, ?force:Bool = false):Void {
        var target:String = switch(anim) {
            case 'static': switch(noteData) {
                case 0: "arrowLEFT"; case 1: "arrowDOWN"; case 2: "arrowUP"; case 3: "arrowRIGHT"; default: "arrowLEFT";
            }
            case 'pressed': switch(noteData) {
                case 0: "left press"; case 1: "down press"; case 2: "up press"; case 3: "right press"; default: "left press";
            }
            case 'confirm': switch(noteData) {
                case 0: "left confirm"; case 1: "down confirm"; case 2: "up confirm"; case 3: "right confirm"; default: "left confirm";
            }
            default: anim;
        }
        this.play(target);
        reCenter();
    }

    inline function reCenter():Void {
        if (nominalW <= 0) return;
        this.x = staticX + (nominalW - this.width) * 0.5;
        this.y = staticY + (nominalH - this.height) * 0.5;
    }

    override public function update():Bool {
        var r = super.update();
        reCenter();
        if (resetAnim > 0) {
            resetAnim -= CitroG.deltaTime / 1000.0;
            if (resetAnim <= 0) { playAnim('static'); resetAnim = 0; }
        }
        return r;
    }
}