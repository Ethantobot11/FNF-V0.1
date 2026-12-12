package;
import citro.object.CitroAnimate;
import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class TitleState extends CitroState {
    var text:CitroText;
    override public function create():Void {
        text = new CitroText(0, 0, "FNF 3DS Minimal Test\nPress [A] to Start");
        text.alignment = CENTER;
        text.screenCenter();
        text.scale.set(0.5, 0.5);
        CitroG.state.members.push(text);
        super.create();
    }
    override public function update(delta:Int):Void {
        if (HID.keyPressed(HIDKey.A)) CitroG.switchState(new MainMenuState());
        super.update(delta);
    }
}