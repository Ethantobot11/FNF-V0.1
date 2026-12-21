package objects;
import citro.object.CitroAnimate;
import citro.CitroG;

class StrumNote extends CitroAnimate {
    /** Shared arrow sizing so strums and falling notes stay aligned. */
    public static inline var ARROW_SCALE:Float = 0.5;
    public static inline var ARROW_SPACING:Float = 40.0;
    public static inline var OPPONENT_X:Float = 10.0;
    public static inline var PLAYER_X:Float = 230.0;

    public var noteData:Int;
    public var player:Int;
    public var staticX:Float;
    public var staticY:Float;
    public var nominalW:Float = 0;
    public var nominalH:Float = 0;
    public var curOffX:Float = 0;
    public var curOffY:Float = 0;
    public var animState:String = 'static';
    public var confirmTimer:Float = 0;
    public var noteSkin:String = 'NOTE_assets';
    public function new(x:Float, y:Float, noteData:Int, player:Int) {
        this.x = x; this.y = y;
        this.staticX = x; this.staticY = y;
        this.noteData = noteData; this.player = player;
        super(Paths.cea('NOTE_assets'));
        this.scale.set(ARROW_SCALE, ARROW_SCALE);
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
        this.play(target, force);
        animState = anim;
        reCenter();
    }

    /** Swaps the arrow skin (NOTE_assets, CorruptedNotes, ...). */
    public function setNoteSkin(skin:String):Void {
        if (skin == null || skin == noteSkin) return;
        var previous:String = noteSkin;
        noteSkin = skin;
        reloadCEA(Paths.cea(skin), '');
        if (atlasSprite == null) {
            noteSkin = previous;
            return;
        }
        playAnim('static', true);
        nominalW = width;
        nominalH = height;
        playAnim(animState, true);
    }

    public function updateStrum(held:Bool, hit:Bool, elapsed:Float):Void {
        if (hit) {
            if (animState != 'confirm' || finished) playAnim('confirm', true);
            confirmTimer = 0.3;
        } else if (confirmTimer > 0) {
            confirmTimer -= elapsed;
            if (confirmTimer <= 0) {
                playAnim(held ? 'pressed' : 'static');
            }
        } else if (held) {
            if (animState != 'pressed') playAnim('pressed');
        } else {
            if (animState != 'static') playAnim('static');
        }
    }

    inline function reCenter():Void {
        if (nominalW <= 0) return;
        this.x = staticX + (nominalW - this.width) * scale.x * 0.5;
        this.y = staticY + (nominalH - this.height) * scale.y * 0.5;
    }

    override public function update():Bool {
        reCenter();
        return super.update();
    }
}
