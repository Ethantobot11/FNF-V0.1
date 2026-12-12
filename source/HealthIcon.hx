package;
import citro.object.CitroAnimate;

class HealthIcon extends CitroAnimate {
    public var isPlayer:Bool;
    public var char:String;

    public function new(x:Float, y:Float, char:String, isPlayer:Bool) {
        super('romfs:/assets/images/icons/icon-' + char + '.cea');
        this.x = x;
        this.y = y;
        this.isPlayer = isPlayer;
        this.char = char;
        this.scale.set(0.35, 0.35);
        this.frame = 0;
    }

    public function updateHealth(health:Float):Void {
        this.frame = health < 1.0 ? 1 : 0;
    }
}