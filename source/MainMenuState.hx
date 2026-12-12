package;
import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class MainMenuState extends CitroState {
    var text:CitroText;
    override public function create():Void {
        text = new CitroText(0, 0, "Freeplay\n(Press [A])\n\nExit\n(Press [B])");
        text.alignment = CENTER;
        text.screenCenter();
        text.scale.set(0.5, 0.5);
        CitroG.state.members.push(text);
        super.create();
    }
    override public function update(delta:Int):Void {
        if (HID.keyPressed(HIDKey.A)) CitroG.state.switchState(new FreeplayState());
        else if (HID.keyPressed(HIDKey.B)) CitroG.state.switchState(new TitleState());
        super.update(delta);
    }
}