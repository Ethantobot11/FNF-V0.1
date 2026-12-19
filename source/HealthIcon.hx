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
    /** False while the icon is preloaded but not the current one (Change Character event). */
    public var shown:Bool = true;
    var lastLosing:Bool = false;

    public function new(x:Float, y:Float, char:String, isPlayer:Bool) {
        super(x, y);
        this.isPlayer = isPlayer;
        this.char = char;
        this.scale.set(0.35, 0.35);
        this.bottom = false;
        
        if (!isPlayer) {
            this.scale.x = -0.35;
        }

        // Mods first, then the base game; unknown icons fall back to "face" like Psych.
        var ceaPath:String = null;
        var t3xPath:String = null;
        #if sys
        for (name in [char, 'face']) {
            ceaPath = Paths.resolve('images/icons/icon-' + name + '.cea');
            t3xPath = Paths.resolve('images/icons/icon-' + name + '.t3x');
            if (ceaPath != null || t3xPath != null) break;
        }

        if (ceaPath != null) {
            useCEA = true;
            ceaAnim = new CitroAnimate(ceaPath);
            ceaAnim.scale.set(0.35, 0.35);
            if (!isPlayer) ceaAnim.scale.x = -0.35;
            ceaAnim.bottom = false;
            ceaAnim.play('idle');
            this.visible = false;
        } else if (t3xPath != null) {
            useCEA = false;
            this.loadGraphic(t3xPath);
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

    /** Shows or hides the icon (works for both the CEA and the plain image kind). */
    public function setShown(value:Bool):Void {
        shown = value;
        if (!useCEA) this.visible = value;
        else if (ceaAnim != null) ceaAnim.visible = value;
    }

    public function setFrameIndex(index:Int):Void {
        if (index < 0) index = 0;
        if (index >= framesPerRow) index = framesPerRow - 1;
        var col = index % framesPerRow;
        var row = Std.int(index / framesPerRow);
        setSourceRect(col * frameW, row * frameH, frameW, frameH);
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
        if (!shown) return false;
        if (useCEA && ceaAnim != null) {
            ceaAnim.x = this.x;
            ceaAnim.y = this.y;
            if (!this.isPlayer) {
                ceaAnim.scale.x = -0.35;
            } else {
                ceaAnim.scale.x = 0.35;
            }
            ceaAnim.update();
        }
        return super.update();
    }

    override function destroy() {
        if (ceaAnim != null) {
            ceaAnim.destroy();
            ceaAnim = null;
        }
        super.destroy();
    }
}
