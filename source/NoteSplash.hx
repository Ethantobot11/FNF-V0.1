package;
import citro.object.CitroAnimate;

class NoteSplash extends CitroAnimate {
    public function new(x:Float, y:Float, noteData:Int) {
        var skin:String = 'noteSplashes';
        //if (PlayState.SONG.splashSkin != null) skin = PlayState.SONG.splashSkin;
        
        super('romfs:/assets/images/' + skin + '.cea');
        this.x = x;
        this.y = y;
        this.scale.set(0.35, 0.35);
        
        var animNum:Int = 1 + (noteData % 2); 
        var colorName:String = switch(noteData) {
            case 0: "purple";
            case 1: "blue";
            case 2: "green";
            case 3: "red";
            default: "purple";
        }
        
        var animToPlay:String = 'note splash ' + colorName + ' ' + animNum;
        this.play(animToPlay);
        this.looped = false;
    }
    
    override public function update(delta:Int):Void {
        super.update(delta);
        if (this.finished) {
            this.destroy();
        }
    }
}