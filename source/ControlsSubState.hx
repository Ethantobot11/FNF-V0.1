package options;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import Controls;

class ControlsSubState extends CitroState {
    var controls:Controls;
    var bg:CitroSprite;
    var menuItems:Array<CitroText> = [];
    var curSelected:Int = 0;
    var binding:Bool = false;
    var bindingIndex:Int = -1;

    var keybinds:Array<Array<String>> = [
        ['Left', 'LEFT'],
        ['Down', 'DOWN'],
        ['Up', 'UP'],
        ['Right', 'RIGHT'],
        ['Accept', 'A'],
        ['Back', 'B']
    ];

    override public function create():Void {
        controls = new Controls();
        
        bg = new CitroSprite(0, 0);
        bg.loadGraphic('romfs:/assets/images/menuDesat.t3x');
        bg.scale.set(0.5, 0.5);
        //bg.bottom = false;
        bg.screenCenter();
        CitroG.state.members.push(bg);

        var titleText = new CitroText(0, 20, 'CONTROLS');
        titleText.scale.set(0.6, 0.6);
        titleText.bottom = false;
        titleText.screenCenter(X);
        CitroG.state.members.push(titleText);

        for (i in 0...keybinds.length) {
            var item = new CitroText(20, 60 + (i * 30), keybinds[i][0] + ': ' + keybinds[i][1]);
            item.scale.set(0.4, 0.4);
            item.bottom = false;
            CitroG.state.members.push(item);
            menuItems.push(item);
        }

        changeSelection(0);
        super.create();
    }

    override public function update(delta:Int):Void {
        if (!binding) {
            if (controls.UI_UP_P) changeSelection(-1);
            if (controls.UI_DOWN_P) changeSelection(1);
            
            if (controls.BACK) {
                CitroG.switchState(new OptionsState());
            }

            if (controls.ACCEPT) {
                binding = true;
                bindingIndex = curSelected;
                menuItems[curSelected].text = keybinds[curSelected][0] + ': PRESS KEY...';
            }
        } else {
            if (HID.keyPressed(HIDKey.A)) {
                keybinds[bindingIndex][1] = 'A';
                binding = false;
            } else if (HID.keyPressed(HIDKey.B)) {
                keybinds[bindingIndex][1] = 'B';
                binding = false;
            } else if (HID.keyPressed(HIDKey.LEFT)) {
                keybinds[bindingIndex][1] = 'LEFT';
                binding = false;
            } else if (HID.keyPressed(HIDKey.RIGHT)) {
                keybinds[bindingIndex][1] = 'RIGHT';
                binding = false;
            } else if (HID.keyPressed(HIDKey.UP)) {
                keybinds[bindingIndex][1] = 'UP';
                binding = false;
            } else if (HID.keyPressed(HIDKey.DOWN)) {
                keybinds[bindingIndex][1] = 'DOWN';
                binding = false;
            }
            
            if (binding) {
                menuItems[bindingIndex].text = keybinds[bindingIndex][0] + ': ' + keybinds[bindingIndex][1];
            }
        }

        super.update(delta);
    }

    function changeSelection(change:Int = 0):Void {
        curSelected += change;
        if (curSelected < 0) curSelected = keybinds.length - 1;
        if (curSelected >= keybinds.length) curSelected = 0;

        for (i in 0...menuItems.length) {
            menuItems[i].alpha = (i == curSelected) ? 1.0 : 0.6;
        }
    }
}