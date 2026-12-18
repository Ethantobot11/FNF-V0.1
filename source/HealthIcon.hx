package;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;

class HealthIcon extends CitroSprite {
    public var isPlayer:Bool;
    public var char:String;
    public var frameW:Float = 150;
    public var frameH:Float = 150;
    public var framesPerRow:Int = 2;
    public var useCEA:Bool = false;
    public var ceaAnim:CitroAnimate = null;
    var lastLosing:Bool = false;

    public function new(x:Float, y:Float, char:String, isPlayer:Bool) {
        super(x, y);
        this.isPlayer = isPlayer;
        this.char = char;
        this.scale.set(0.35, 0.35);
        this.bottom = false;
        
        var ceaPath = 'romfs:/assets/images/icons/icon-' + char + '.cea';
        var t3xPath = 'romfs:/assets/images/icons/icon-' + char + '.t3x';
        
        #if sys
        if (sys.FileSystem.exists(ceaPath)) {
            useCEA = true;
            ceaAnim = new CitroAnimate(ceaPath);
            ceaAnim.scale.set(0.35, 0.35);
            ceaAnim.bottom = false;
            ceaAnim.play('idle');
            // BF's icon is mirrored.
            if (ceaAnim.atlasSprite != null) ceaAnim.atlasSprite.flipX = isPlayer;
            this.visible = false;
        } else if (sys.FileSystem.exists(t3xPath)) {
            useCEA = false;
            this.loadGraphic(t3xPath);
            this.flipX = isPlayer;
            if (sheetWidth > 0 && frameW > 0) {
                framesPerRow = Std.int(sheetWidth / frameW);
                if (framesPerRow < 1) framesPerRow = 1;
            }
            setFrameIndex(0);
        } else {
            this.makeGraphic(30, 30, 0xFFFFFFFF);
        }
        #end
    }

    public function setFrameIndex(index:Int):Void {
        if (index < 0) index = 0;
        if (index >= framesPerRow) index = framesPerRow - 1;
        var col = index % framesPerRow;
        var row = Std.int(index / framesPerRow);
        setSourceRect(col * frameW, row * frameH, frameW, frameH);
    }

    public function setLosing(losing:Bool):Void {
        if (useCEA && ceaAnim != null) {
            if (losing != lastLosing) {
                lastLosing = losing;
                ceaAnim.play(losing ? 'lose' : 'idle');
            }
        } else {
            setFrameIndex(losing ? 1 : 0);
        }
    }

    public function updateHealth(health:Float):Void {
        if (useCEA && ceaAnim != null) {
            var losing = health < 1.0;
            if (losing != lastLosing) {
                lastLosing = losing;
                ceaAnim.play(losing ? 'lose' : 'idle');
            }
        } else {
            setFrameIndex(health < 1.0 ? 1 : 0);
        }
    }

    override public function update():Bool {
        if (useCEA && ceaAnim != null) {
            ceaAnim.x = this.x;
            ceaAnim.y = this.y;
            ceaAnim.update();
        }
        return super.update();
    }
}
