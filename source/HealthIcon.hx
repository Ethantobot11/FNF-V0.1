package;
import citro.object.CitroSprite;

class HealthIcon extends CitroSprite {
    public var isPlayer:Bool;
    public var char:String;

    public function new(x:Float, y:Float, char:String, isPlayer:Bool) {
        super(x, y);
        this.isPlayer = isPlayer;
        this.char = char;
        this.scale.set(0.35, 0.35);
        this.loadGraphic('romfs:/assets/images/icons/icon-' + char + '.t3x', 150.0, 150.0);
        this.frame = 0;
    }

    public function updateHealth(health:Float):Void {
        this.frame = health < 1.0 ? 1 : 0;
    }
}