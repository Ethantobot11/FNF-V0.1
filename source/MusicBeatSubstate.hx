package;

import citro.CitroG;
import citro.state.CitroSubState;
import Controls;

class MusicBeatSubstate extends CitroSubState {
    private var curStep:Int = 0;
    private var curBeat:Int = 0;
    private var curDecStep:Float = 0;
    private var curDecBeat:Float = 0;
    private var controls:Controls;
    
    public function new(?color:Int = 0x0) {
        super(color);
        controls = new Controls();
    }
    
    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        var oldStep:Int = curStep;
        
        updateCurStep(elapsed);
        updateBeat();
        
        if (oldStep != curStep && curStep > 0) {
            stepHit();
        }
        
        super.update(delta);
    }
    
    private function updateBeat():Void {
        curBeat = Math.floor(curStep / 4);
        curDecBeat = curDecStep / 4;
    }
    
    private function updateCurStep(elapsed:Float):Void {
        if (PlayState.SONG != null) {
            var bpm:Float = PlayState.SONG.bpm;
            var stepCrochet:Float = (60000 / bpm) / 4;
            curDecStep += (elapsed * 1000) / stepCrochet;
            curStep = Math.floor(curDecStep);
        }
    }
    
    public function stepHit():Void {
        if (curStep % 4 == 0) beatHit();
    }
    
    public function beatHit():Void {
    }
}