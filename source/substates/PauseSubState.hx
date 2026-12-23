package substates;

import citro.CitroG;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class PauseSubState extends CitroSubState {
    var items:Array<String> = ['Resume', 'Resync vocals', 'Restart song', 'Exit to menu'];
    var texts:Array<CitroText> = [];
    var curSelected:Int = 0;
    
    var ready:Bool = false;

    public function new() {
        super(0xAA000000);
    }

    override function create():Void {
        super.create();
        var title = new CitroText(0, 30, 'PAUSED');
        title.alignment = CENTER;
        title.scale.set(0.8, 0.8);
        title.bottom = false;
        title.loadFont(Paths.font('vcr.bcfnt'));
        add(title);

        for (i in 0...items.length) {
            var t = new CitroText(0, 80 + i * 28, items[i]);
            t.alignment = CENTER;
            t.scale.set(0.6, 0.6);
            t.bottom = false;
            t.loadFont(Paths.font('vcr.bcfnt'));
            add(t);
            texts.push(t);
        }
        refresh();
    }

    function refresh():Void {
        for (i in 0...texts.length) texts[i].alpha = (i == curSelected) ? 1.0 : 0.5;
    }

    override function update(delta:Int):Void {
        if (!ready) {
            ready = true;
            super.update(delta);
            return;
        }

        if (HID.keyPressed(HIDKey.UP)) { curSelected = (curSelected + items.length - 1) % items.length; refresh(); }
        if (HID.keyPressed(HIDKey.DOWN)) { curSelected = (curSelected + 1) % items.length; refresh(); }

        if (HID.keyPressed(HIDKey.START) || HID.keyPressed(HIDKey.B)) {
            choose(0);
            return;
        }
        if (HID.keyPressed(HIDKey.A)) {
            choose(curSelected);
            return;
        }
        super.update(delta);
    }

    function choose(index:Int):Void {
        var play = PlayState.instance;
        close();
        switch (index) {
            case 0: play.closePause(false);
            case 1: play.closePause(true);
            // Do the state switch outside the substate update: doing heavy
            // teardown here could crash on songs with lots of Lua.
            case 2:
                play.closePause(false);
                play.pendingLuaAction = 'restart';
            default:
                play.closePause(false);
                play.pendingLuaAction = 'exit';
        }
    }
}
