package;
import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class TitleState extends CitroState {
    var text:CitroText;
    var gf:Character;
    var danceTimer:Float = 0;
    var isDanceLeft:Bool = true;

    override public function create():Void {
        text = new CitroText(0, 0, "FNF 3DS Minimal Test\nPress [A] to Start");
        text.alignment = CENTER;
        text.screenCenter();
        text.scale.set(0.5, 0.5);
        CitroG.state.members.push(text);

        gf = new Character(CitroG.WIDTH / 2, CitroG.HEIGHT / 2 + 50, "gf");
        gf.scale.set(0.5, 0.5);
        CitroG.state.members.push(gf);

        super.create();
    }

    override public function update(delta:Int):Void {
        danceTimer += delta / 1000.0;
        if (danceTimer > 1.0) {
            danceTimer = 0;
            isDanceLeft = !isDanceLeft;
            gf.playAnim(isDanceLeft ? "danceLeft" : "danceRight");
        }

        if (HID.keyPressed(HIDKey.A)) CitroG.switchState(new MainMenuState());
        super.update(delta);
    }
}