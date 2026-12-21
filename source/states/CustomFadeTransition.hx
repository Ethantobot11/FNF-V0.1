package states;

import citro.CitroG;
import citro.state.CitroSubState;
import citro.object.CitroSprite;
import citro.backend.CitroTween;

class CustomFadeTransition extends CitroSubState {
    public static var finishCallback:Void->Void;
    public static var nextCamera:Dynamic = null;

    private var isTransIn:Bool = false;
    private var topFade:CitroSprite;
    private var bottomFade:CitroSprite;
    private var nextState:CitroState;
    private var duration:Float;

    public function new(duration:Float, isTransIn:Bool, ?nextState:CitroState = null) {
        super(0x0);

        this.duration = duration;
        this.isTransIn = isTransIn;
        this.nextState = nextState;

        topFade = new CitroSprite(0, 0);
        topFade.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF000000);
        topFade.bottom = false;
        topFade.alpha = isTransIn ? 1.0 : 0.0;
        add(topFade);

        bottomFade = new CitroSprite(0, 0);
        bottomFade.makeGraphic(CitroG.BOTTOM_WIDTH, CitroG.HEIGHT, 0xFF000000);
        bottomFade.bottom = true;
        bottomFade.alpha = isTransIn ? 1.0 : 0.0;
        add(bottomFade);
    }

    override public function create():Void {
        super.create();
        var half:Float = Math.max(0.05, duration * 0.55);
        var target:Float = isTransIn ? 0.0 : 1.0;

        // Fade the top screen first, then the bottom one, for a smooth wipe.
        CitroTween.tweenObject(topFade, {alpha: target}, half, {
            onComplete: function() {
                CitroTween.tweenObject(bottomFade, {alpha: target}, half, {
                    onComplete: function() {
                        if (isTransIn) {
                            close();
                        } else {
                            var next = nextState;
                            close();
                            if (finishCallback != null) finishCallback();
                            if (next != null) CitroG.switchState(next);
                        }
                    }
                });
            }
        });
    }

    override public function update(delta:Int):Void {
        super.update(delta);
    }

    override public function destroy():Void {
        super.destroy();
    }
}
