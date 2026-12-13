package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import Controls;

class MainMenuState extends CitroState {
    public static var curSelected:Int = 0;
    var optionShit:Array<String> = ['freeplay', 'editors', 'options'];
    var menuItems:Array<CitroText> = [];
    var controls:Controls;

    override public function create():Void {
        controls = new Controls();
        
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

        for (i in 0...optionShit.length) {
            var item = new CitroText(0, 90 + (i * 35), optionShit[i].toUpperCase());
            item.alignment = LEFT;
            item.screenCenter(X);
            item.scale.set(0.6, 0.6);
            menuItems.push(item);
            CitroG.state.members.push(item);
        }
        
        changeItem(0);
        super.create();
    }

    override public function update(delta:Int):Void {
        if (controls.UI_UP_P) changeItem(-1);
        if (controls.UI_DOWN_P) changeItem(1);
        
        if (controls.ACCEPT) {
            switch (optionShit[curSelected]) {
                case 'freeplay': CitroG.switchState(new FreeplayState());
                case 'editors': CitroG.switchState(new editors.EditorMenuState());
            }
        }
        if (controls.BACK) CitroG.switchState(new TitleState());
        
        super.update(delta);
    }

    function changeItem(huh:Int = 0):Void {
        curSelected += huh;
        if (curSelected >= optionShit.length) curSelected = 0;
        if (curSelected < 0) curSelected = optionShit.length - 1;

        for (i in 0...menuItems.length) {
            if (i == curSelected) {
                menuItems[i].color = 0xFFFFD700;
                menuItems[i].scale.set(0.7, 0.7);
            } else {
                menuItems[i].color = 0xFFFFFFFF;
                menuItems[i].scale.set(0.6, 0.6);
            }
            menuItems[i].screenCenter(X);
        }
    }
}