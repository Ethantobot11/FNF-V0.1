package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class TitleState extends MusicBeatState {
    var text:CitroText;
    var gf:Character;
    var danceTimer:Float = 0;
    var isDanceLeft:Bool = true;

    override public function create():Void {
        setMusic('romfs:/assets/music/freakyMenu.cwav', 1.0, true);
        
        super.create();

        var bg = new CitroSprite(0, 0);
        bg.loadGraphic('romfs:/assets/images/menuBG.t3x');
        bg.scale.set(0.5, 0.5);
        bg.screenCenter();
        CitroG.state.members.push(bg);

        var bgbottom = new CitroSprite(0, 0);
        bgbottom.loadGraphic('romfs:/assets/images/menuBG.t3x');
        bgbottom.scale.set(0.5, 0.5);
        bgbottom.bottom = true;
        bgbottom.screenCenter();
        CitroG.state.members.push(bgbottom);

        text = new CitroText(0, 40, "FNF 3DS Minimal Test\nPress [A] to Start");
        text.alignment = LEFT;
        text.screenCenter(X);
        text.scale.set(0.6, 0.6);
        text.loadFont("romfs:/assets/fonts/vcr.bcfnt");
        CitroG.state.members.push(text);

        gf = new Character(CitroG.WIDTH / 2 - 50, 40, "gf");
        gf.scale.set(3, 3);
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

        if (HID.keyPressed(HIDKey.A)) {
            MusicBeatState.switchState(new MainMenuState());
        }
        
        super.update(delta);
    }
}