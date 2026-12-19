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

class MainMenuState extends MusicBeatState {
    public static var curSelected:Int = 0;
    var optionShit:Array<String> = ['freeplay', 'credits', 'options'];
    
    var menuItems:Array<CitroAnimate> = [];
    var camGame:CitroCamera;
    var camFollow:CitroSprite;
    var bg:CitroSprite;
    var magenta:CitroSprite;

    override public function create():Void {
        setMusic('romfs:/assets/music/freakyMenu.cwav', 1.0, true);
        
        super.create();
        
        camGame = new CitroCamera(false);
        camGame.lerp = 0.15;
        add(camGame);

        camFollow = new CitroSprite(0, 0);
        camFollow.makeGraphic(10, 10, 0x00000000);
        camFollow.bottom = false;
        CitroG.state.members.push(camFollow);
        camGame.target = camFollow;

        bg = new CitroSprite(0, 0);
        bg.loadGraphic('romfs:/assets/images/menuBG.t3x');
        bg.scale.set(0.5, 0.5);
        bg.screenCenter();
        camGame.add(bg);

        magenta = new CitroSprite(0, 0);
        magenta.loadGraphic('romfs:/assets/images/menuDesat.t3x');
        magenta.scale.set(0.5, 0.5);
        magenta.bottom = false;
        magenta.screenCenter();
        magenta.visible = false;
        magenta.color = 0xFFFF719B;
        camGame.add(magenta);

        var offset:Float = 108 - (Math.max(optionShit.length, 4) - 4) * 30;
        
        for (i in 0...optionShit.length) {
            var animName = optionShit[i];
            var menuItem = new CitroAnimate('romfs:/assets/images/mainmenu/menu_' + animName + '.cea');
            menuItem.scale.set(0.4, 0.4);
            menuItem.bottom = false;
            menuItem.y = (i * 50) + offset;
            menuItem.x = (CitroG.WIDTH / 2); 
            menuItem.play(animName + ' basic');
            menuItems.push(menuItem);
            camGame.add(menuItem);
        }

        camFollow.x = CitroG.WIDTH / 2;
        camFollow.y = menuItems[0].y;
        
        changeItem(0);
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        bg.y = camGame.y * 0.1;
        magenta.y = camGame.y * 0.1;

        if (HID.keyPressed(HIDKey.X)) {
            MusicBeatState.switchState(new editors.EditorMenuState());
        }

        // Y = Mods menu (there is no "mods" button image yet, so it has a shortcut).
        if (HID.keyPressed(HIDKey.Y)) {
            MusicBeatState.switchState(new ModsState());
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
            MusicBeatState.switchState(new TitleState());
        }

        if (controls.ACCEPT) {
            CitroG.sound.play('romfs:/assets/sounds/confirmMenu.cwav');
            magenta.visible = true;
            magenta.alpha = 1.0;
            CitroTween.tweenObject(magenta, {alpha: 0.0}, 0.4, {
                onComplete: function() { magenta.visible = false; }
            });

            switch (optionShit[curSelected]) {
                case 'freeplay': MusicBeatState.switchState(new FreeplayState());
                case 'credits': MusicBeatState.switchState(new CreditsState());   
                case 'options': MusicBeatState.switchState(new OptionsState());                 
            }
        }
        
        super.update(delta);
    }

    function changeItem(huh:Int = 0):Void {
        curSelected += huh;
        if (curSelected >= optionShit.length) curSelected = 0;
        if (curSelected < 0) curSelected = optionShit.length - 1;

        for (i in 0...menuItems.length) {
            var animName = optionShit[i];
            if (i == curSelected) {
                menuItems[i].play(animName + ' white');
            } else {
                menuItems[i].play(animName + ' basic');
            }
        }
        camFollow.y = menuItems[curSelected].y;
        camFollow.x = CitroG.WIDTH / 2;
    }
}
