package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroCamera;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;
import citro.backend.CitroTween;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backend.Controls;

class MainMenuState extends MusicBeatState {
    public static var curSelected:Int = 0;
    var optionShit:Array<String> = ['freeplay', 'mods' ,'credits', 'options'];
    
    var menuItems:Array<CitroAnimate> = [];
    var camGame:CitroCamera;
    var camFollow:CitroSprite;
    var bg:CitroSprite;
    var magenta:CitroSprite;

    override public function create():Void {
        setMusic(Paths.music('freakyMenu'), 1.0, true);
        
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
        bg.loadGraphic(Paths.image('menuBG'));
        bg.scale.set(0.5, 0.5);
        bg.screenCenter();
        camGame.add(bg);

        magenta = new CitroSprite(0, 0);
        magenta.loadGraphic(Paths.image('menuDesat'));
        magenta.scale.set(0.5, 0.5);
        magenta.bottom = false;
        magenta.screenCenter();
        magenta.visible = false;
        magenta.color = 0xFFFF719B;
        camGame.add(magenta);

        var offset:Float = 108 - (Math.max(optionShit.length, 4) - 4) * 80;
        
        for (i in 0...optionShit.length) {
            var animName = optionShit[i];
            var menuItem = new CitroAnimate(Paths.cea('mainmenu/menu_' + animName));
            menuItem.scale.set(0.4, 0.4);
            menuItem.bottom = false;
            menuItem.y = ((i * 140) + offset) * StageData.SCALE;
            menuItem.play(animName + ' basic');
            menuItem.screenCenter(X);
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

        
        if (HID.keyPressed(HIDKey.Y)) {
            MusicBeatState.switchState(new VideoTestState());
        }
        if (HID.keyPressed(HIDKey.L)) {
            MusicBeatState.switchState(new ShaderTestState());
            return;
        }
        if (HID.keyPressed(HIDKey.SELECT)) {
            MusicBeatState.switchState(new ModsState());
        }

        if (controls.UI_UP_P) {
            CitroG.sound.play(Paths.sound('scrollMenu'));
            changeItem(-1);
        }
        if (controls.UI_DOWN_P) {
            CitroG.sound.play(Paths.sound('scrollMenu'));
            changeItem(1);
        }
        
        if (controls.BACK) {
            CitroG.sound.play(Paths.sound('cancelMenu'));
            MusicBeatState.switchState(new TitleState());
        }

        if (controls.ACCEPT) {
            CitroG.sound.play(Paths.sound('confirmMenu'));
            magenta.visible = true;
            magenta.alpha = 1.0;
            CitroTween.tweenObject(magenta, {alpha: 0.0}, 0.4, {
                onComplete: function() { magenta.visible = false; }
            });

            switch (optionShit[curSelected]) {
                case 'freeplay': MusicBeatState.switchState(new FreeplayState());
                case 'mods': MusicBeatState.switchState(new ModsState());   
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
