package;
import citro.object.CitroSprite;

class HealthIcon extends CitroSprite {
    public var isPlayer:Bool;
    public var char:String;
    public var frameW:Float = 150;
    public var frameH:Float = 150;
    public var framesPerRow:Int = 2;

    public function new(x:Float, y:Float, char:String, isPlayer:Bool) {
        super(x, y);
        this.isPlayer = isPlayer;
        this.char = char;
        this.bottom = false;
        this.scale.set(0.35, 0.35);
        this.loadGraphic('romfs:/assets/images/icons/icon-' + char + '.t3x');
        if (sheetWidth > 0 && frameW > 0) {
            framesPerRow = Std.int(sheetWidth / frameW);
            if (framesPerRow < 1) framesPerRow = 1;
        }
        setFrameIndex(0);
    }

    public function setFrameIndex(index:Int):Void {
        if (index < 0) index = 0;
        if (index >= framesPerRow) index = framesPerRow - 1;
        var col = index % framesPerRow;
        var row = Std.int(index / framesPerRow);
        setSourceRect(col * frameW, row * frameH, frameW, frameH);
    }

    public function updateHealth(health:Float):Void {
        setFrameIndex(health < 1.0 ? 1 : 0);
    }
}