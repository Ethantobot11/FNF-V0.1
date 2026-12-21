package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.state.CitroSubState;
import citro.object.CitroCamera;
import citro.object.CitroSprite;
import citro.backend.CitroTween;
import backend.Controls;

class MusicBeatState extends CitroState {
    public static var camBeat:CitroCamera;
    
    private var curSection:Int = 0;
    private var stepsToDo:Int = 0;
    private var curStep:Int = 0;
    private var curBeat:Int = 0;
    private var curDecStep:Float = 0;
    private var curDecBeat:Float = 0;
    public var controls:Controls;
    private var musicPath:String = '';
    private var musicVolume:Float = 1.0;
    private var musicLoop:Bool = true;
    private var shouldPlayMusic:Bool = true;
    private var stopMusicOnExit:Bool = false;
    
    public function new() {
        super();
        controls = new Controls();
    }
    
    override public function create():Void {
        super.create();
        
        if (shouldPlayMusic && musicPath != '') {
            CitroG.sound.playMusic(musicPath, musicVolume, musicLoop);
        }
        
        if (stopMusicOnExit) {
            CitroG.sound.stopMusic();
        }
    }
    
    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        var oldStep:Int = curStep;
        
        updateCurStep(elapsed);
        updateBeat();
        
        if (oldStep != curStep) {
            if (curStep > 0) stepHit();
        }
        
        super.update(delta);
    }
    
    private function updateBeat():Void {
        curBeat = Math.floor(curStep / 4);
        curDecBeat = curDecStep / 4;
    }
    
    private function updateCurStep(elapsed:Float):Void {
        if (PlayState.instance != null) {
            // Follow the Conductor's BPM-change-aware step clock.
            Conductor.songPosition = PlayState.instance.songPosition;
            curDecStep = Conductor.getStep(Conductor.songPosition);
            curStep = Math.floor(curDecStep);
        } else if (PlayState.SONG != null) {
            var bpm:Float = PlayState.SONG.bpm;
            var stepCrochet:Float = (60000 / bpm) / 4;
            curDecStep += (elapsed * 1000) / stepCrochet;
            curStep = Math.floor(curDecStep);
        }
    }
    
    public function stepHit():Void {
        if (curStep % 4 == 0) beatHit();
    }
    
    public function beatHit():Void {}
    public function sectionHit():Void {}
    
    public function setMusic(path:String, volume:Float = 1.0, loop:Bool = true):Void {
        musicPath = path;
        musicVolume = volume;
        musicLoop = loop;
        shouldPlayMusic = true;
        stopMusicOnExit = false;
    }
    
    public function stopMusicOnStateExit():Void {
        stopMusicOnExit = true;
        shouldPlayMusic = false;
    }
    
    public static function switchState(nextState:CitroState, ?fadeDuration:Float = 0.6) {
        var curState = CitroG.state;
        if (curState != null && Std.isOfType(curState, MusicBeatState)) {
            var mbs:MusicBeatState = cast curState;
            
            mbs.openSubstate(new CustomFadeTransition(fadeDuration, false, nextState));
        } else {
            CitroG.switchState(nextState);
        }
    }
    
    public static function resetState() {
        MusicBeatState.switchState(CitroG.state);
    }
}