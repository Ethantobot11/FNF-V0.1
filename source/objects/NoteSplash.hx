package objects;
import citro.object.CitroAnimate;
import citro.CitroG;

class NoteSplash extends CitroAnimate {
    public var noteData:Int;
    public var isAvailable:Bool = true;

    public function new(x:Float, y:Float, noteData:Int) {
        var skin:String = 'noteSplashes';
        super(Paths.cea(skin));
        this.x = x;
        this.y = y;
        this.scale.set(0.35, 0.35);
        this.bottom = false;
        this.noteData = noteData;
        this.visible = false;
        this.isAvailable = true;
        
        var animNum:Int = (noteData % 2 == 0) ? 0 : 4;
        var colorName:String = switch(noteData) {
            case 0: "purple"; case 1: "blue"; case 2: "green"; case 3: "red";
            default: "purple";
        }
        // Frame keys are "note splash <color> -N"; play() appends its own
        // "-0", so hand it an explicit frame list instead.
        var base:String = 'note splash ' + colorName + ' ';
        var frameNames:Array<String> = [];
        for (k in 0...4) {
            var key:String = base + '-' + (animNum + k);
            if (frames.exists(key)) frameNames.push(key);
        }
        if (frameNames.length > 0) {
            addAnimByName('splash', frameNames);
            this.play('splash', true);
        }
        this.looped = false;
    }
    
    override public function update():Bool {
        super.update();
        if (this.finished) {
            this.visible = false;
            this.isAvailable = true;
        }
        return true;
    }
}
