package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroCamera;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;
import citro.backend.CitroTween;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import Controls;

class MainMenuState extends CitroState {
    public static var curSelected:Int = 0;
    var optionShit:Array<String> = ['story_mode', 'freeplay', 'credits', 'options'];
    
    var menuItems:Array<CitroAnimate> = [];
    var controls:Controls;
    var camGame:CitroCamera;
    var camFollow:CitroSprite;
    var bg:CitroSprite;
    var magenta:CitroSprite;

    override public function create():Void {
        controls = new Controls();
        
        camGame = new CitroCamera(false);
        camGame.lerp = 0.15;
        CitroG.state.members.push(camGame);

        camFollow = new CitroSprite(0, 0);
        camFollow.makeGraphic(10, 10, 0x00000000);
        camFollow.bottom = false;
        CitroG.state.members.push(camFollow);
        camGame.target = camFollow;

        bg = new CitroSprite(0, 0);
        bg.loadGraphic('romfs:/assets/images/menuBG.t3x');
        bg.scale.set(0.35, 0.35);
        bg.bottom = false;
        bg.screenCenter();
        CitroG.state.members.push(bg);

        magenta = new CitroSprite(0, 0);
        magenta.loadGraphic('romfs:/assets/images/menuDesat.t3x');
        magenta.scale.set(0.35, 0.35);
        magenta.bottom = false;
        magenta.screenCenter();
        magenta.visible = false;
        magenta.color = 0xFFFF719B;
        CitroG.state.members.push(magenta);
        var offset:Float = 108 - (Math.max(optionShit.length, 4) - 4) * 30;
        
        for (i in 0...optionShit.length) {
            var menuItem = new CitroAnimate('romfs:/assets/images/mainmenu/menu_' + optionShit[i] + '.cea');
            menuItem.scale.set(0.4, 0.4);
            menuItem.bottom = false;
            menuItem.y = (i * 50) + offset;
            menuItem.screenCenter(X);
            menuItem.play('idle');
            
            menuItems.push(menuItem);
            camGame.add(menuItem);
        }

        changeItem(0);
        
        super.create();
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        bg.y = camGame.y * 0.1;
        magenta.y = camGame.y * 0.1;

        if (!magenta.visible && magenta.alpha <= 0) {
            magenta.visible = false;
        }

        if (HID.keyPressed(HIDKey.X)) {
            CitroG.switchState(new editors.EditorMenuState());
        }

        if (controls.UI_UP_P) {
            CitroG.sound.play('romfs:/assets/sounds/scrollMenu.cwav');
            changeItem(-1);
        }
        if (controls.UI_DOWN_P) {
            CitroG.sound.play('romfs:/assets/sounds/scrollMenu.cwav');
            changeItem(1);
        }
        
        if (controls.BACK) {
            CitroG.sound.play('romfs:/assets/sounds/cancelMenu.cwav');
            CitroG.switchState(new TitleState());
        }

        if (controls.ACCEPT) {
            CitroG.sound.play('romfs:/assets/sounds/confirmMenu.cwav');
            magenta.visible = true;
            magenta.alpha = 1.0;
            CitroTween.tweenObject(magenta, {alpha: 0.0}, 0.4, {
                onComplete: function() {
                    magenta.visible = false;
                }
            });

            switch (optionShit[curSelected]) {
                case 'story_mode':
                    // CitroG.switchState(new StoryMenuState());
                case 'freeplay': 
                    CitroG.switchState(new FreeplayState());                    
                case 'credits': 
                    // CitroG.switchState(new CreditsState());
                case 'options': 
                    // CitroG.switchState(new OptionsState());
            }
        }
        
        super.update(delta);
    }

    function changeItem(huh:Int = 0):Void {
        curSelected += huh;
        if (curSelected >= optionShit.length) curSelected = 0;
        if (curSelected < 0) curSelected = optionShit.length - 1;

        for (i in 0...menuItems.length) {
            if (i == curSelected) {
                menuItems[i].play('selected');
                camFollow.y = menuItems[i].y;
                camFollow.x = menuItems[i].x;
            } else {
                menuItems[i].play('idle');
            }
        }
    }
}