package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

/** First-launch flashing-lights warning. */
class FlashingState extends CitroState {
    var text:CitroText;
    var done:Bool = false;

    override public function create():Void {
        var bg:CitroSprite = new CitroSprite(0, 0);
        bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF000000);
        members.push(bg);

        text = new CitroText(10, 50,
            "WARNING\n\nThis mod has flashing lights.\n\nA: disable flashing lights\nB: keep them enabled");
        text.scale.set(0.65, 0.65);
        text.loadFont(Paths.font('vcr.bcfnt'));
        members.push(text);
    }

    override public function update(delta:Int):Void {
        if (done) return;
        if (HID.keyPressed(HIDKey.A)) {
            ClientPrefs.data.flashing = false;
            ClientPrefs.saveSettings();
            finish();
        } else if (HID.keyPressed(HIDKey.B)) {
            finish();
        }
    }

    function finish():Void {
        done = true;
        Reflect.setField(CitroG.save.data, 'seenFlashingWarning', true);
        CitroG.save.flush();
        CitroG.switchState(new TitleState());
    }
}
