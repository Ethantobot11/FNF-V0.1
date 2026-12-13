package;
import citro.object.CitroAnimate;
import citro.CitroG;

class NoteSplash extends CitroAnimate {
    public function new(x:Float, y:Float, noteData:Int) {
        var skin:String = 'noteSplashes';
        super('romfs:/assets/images/' + skin + '.cea');
        this.x = x;
        this.y = y;
        this.scale.set(0.35, 0.35);
        this.bottom = false;
        var animNum:Int = (noteData % 2 == 0) ? 0 : 4;
        var colorName:String = switch(noteData) {
            case 0: "purple"; case 1: "blue"; case 2: "green"; case 3: "red";
            default: "purple";
        }
        this.play('note splash ' + colorName + ' -' + animNum);
        this.looped = false;
    }
    
    override public function update():Bool {
        super.update();
        if (this.finished) this.destroy();
        return true;
    }
}