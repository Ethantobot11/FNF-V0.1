package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backend.Controls;

class OptionsState extends MusicBeatState {
    var options:Array<String> = ['Graphics', 'Gameplay', 'Controls', 'Credits'];
    var menuItems:Array<Alphabet> = [];
    var curSelected:Int = 0;
    
    var bg:CitroSprite;

    override public function create():Void {
        setMusic(Paths.music('freakyMenu'), 1.0, true);
        controls = new Controls();
        
        bg = new CitroSprite(0, 0);
        bg.loadGraphic(Paths.image('menuDesat'));
        bg.scale.set(0.5, 0.5);
        bg.color = 0xFFFFCC00;
        
        bg.screenCenter();
        CitroG.state.members.push(bg);

        var titleText = new Alphabet(0, 30, 'OPTIONS', true, 0.6);
        titleText.autoCenter = true;
        titleText.setTint(0xFF000000);
        CitroG.state.members.push(titleText);

        for (i in 0...options.length) {
            var item = new Alphabet(0, 80 + (i * 35), options[i], true, 0.5);
            item.autoCenter = true;
            item.setTint(0xFF000000);
            CitroG.state.members.push(item);
            menuItems.push(item);
        }

        changeSelection(0);
        super.create();
    }

    override public function update(delta:Int):Void {
        if (controls.UI_UP_P) changeSelection(-1);
        if (controls.UI_DOWN_P) changeSelection(1);
        
        if (controls.BACK) {
            CitroG.switchState(new MainMenuState());
        }

        if (controls.ACCEPT) {
            switch (options[curSelected]) {
                case 'Graphics':
                    CitroG.switchState(new options.GraphicsSettingsSubState());
                case 'Gameplay':
                    CitroG.switchState(new options.GameplaySettingsSubState());
                case 'Controls':
                    CitroG.switchState(new options.ControlsSubState());
                case 'Credits':
                    CitroG.switchState(new CreditsState());
            }
        }

        super.update(delta);
    }

    function changeSelection(change:Int = 0):Void {
        curSelected += change;
        if (curSelected < 0) curSelected = options.length - 1;
        if (curSelected >= options.length) curSelected = 0;

        for (i in 0...menuItems.length) {
            menuItems[i].setAlpha((i == curSelected) ? 1.0 : 0.6);
        }
    }
}
