package;

import citro.CitroG;
import citro.state.CitroSubState;
import citro.object.CitroSprite;
import citro.backend.CitroTween;

class CustomFadeTransition extends CitroSubState {
    public static var finishCallback:Void->Void;
    public static var nextCamera:Dynamic = null;
    
    private var leTween:Dynamic = null;
    private var isTransIn:Bool = false;
    private var transBlack:CitroSprite;
    private var transGradient:CitroSprite;
    private var nextState:CitroState;
    private var duration:Float;
    
    public function new(duration:Float, isTransIn:Bool, ?nextState:CitroState = null) {
        super(0x0);
        
        this.duration = duration;
        this.isTransIn = isTransIn;
        this.nextState = nextState;
        
        var width:Int = CitroG.WIDTH;
        var height:Int = CitroG.HEIGHT;
        
        transGradient = new CitroSprite(0, 0);
        transGradient.makeGraphic(width, height, isTransIn ? 0xFF000000 : 0x00000000);
        transGradient.bottom = false;
        add(transGradient);
        
        transBlack = new CitroSprite(0, 0);
        transBlack.makeGraphic(width, height, 0xFF000000);
        transBlack.bottom = false;
        transBlack.alpha = isTransIn ? 1.0 : 0.0;
        add(transBlack);
        
    }

    // Tweens created before the substate is open never run, so start it here.
    override public function create():Void {
        super.create();
        if (isTransIn) {
            CitroTween.tweenObject(transBlack, {alpha: 0.0}, duration, {
                onComplete: function() {
                    close();
                }
            });
        } else {
            CitroTween.tweenObject(transBlack, {alpha: 1.0}, duration, {
                onComplete: function() {
                    var next = nextState;
                    close();
                    if (finishCallback != null) finishCallback();
                    if (next != null) CitroG.switchState(next);
                }
            });
        }
    }
    
    override public function update(delta:Int):Void {
        super.update(delta);
    }
    
    override public function destroy():Void {
        if (leTween != null && finishCallback != null) {
            finishCallback();
        }
        super.destroy();
    }
}