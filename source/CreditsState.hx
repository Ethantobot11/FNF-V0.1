package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import citro.object.CitroAnimate;
import citro.object.CitroObject;
import citro.backend.CitroTween;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import Controls;
#if sys
import sys.FileSystem;
#end

class CreditsState extends MusicBeatState {
    var curSelected:Int = 0;
    var creditsStuff:Array<Array<String>> = [];
    var menuItems:Array<CitroText> = [];
    // One entry per row, null for headers, so it lines up with curSelected.
    var iconArray:Array<CitroObject> = [];
    var bg:CitroSprite;
    var descText:CitroText;
    var intendedColor:Int = 0xFF000000;
    var currentColor:Int = 0xFF000000;
    //var controls:Controls;
    var fontPath:String = "romfs:/assets/fonts/vcr.bcfnt";

    override public function create():Void {
        setMusic('romfs:/assets/music/freakyMenu.cwav', 1.0, true);
        controls = new Controls();
        
        bg = new CitroSprite(0, 0);
        bg.loadGraphic('romfs:/assets/images/menuDesat.t3x');
        bg.scale.set(0.5, 0.5);
        bg.bottom = false;
        bg.screenCenter();
        CitroG.state.members.push(bg);

        creditsStuff = [
            ['PE 3DS Team', '', '', '', '000000'],
            ['Ethantobot', 'ethantobot', 'Main Programmer', '', '808000'],
            ['', '', '', '', '000000'],
            ['Psych Engine Team', '', '', '', '000000'],
            ['Shadow Mario', 'shadowmario', 'Main Programmer', '', '444444'],
            ['Riveren', 'riveren', 'Main Artist', '', '14967B'],
            ['', '', '', '', '000000'],
            ["Funkin' Crew", '', '', '', '000000'],
            ['ninjamuffin99', 'ninjamuffin99', 'FNF Programmer', '', 'CF2D2D'],
            ['PhantomArcade', 'phantomarcade', 'FNF Animator', '', 'FADC45'],
            ['kawaisprite', 'kawaisprite', 'FNF Composer', '', '378FC7']
        ];

        var startY:Float = 30;
        for (i in 0...creditsStuff.length) {
            var isHeader:Bool = creditsStuff[i][1] == '';
            var itemText = new CitroText(0, startY + (i * 22), creditsStuff[i][0]);
            itemText.scale.set(0.4, 0.4);
            itemText.bottom = false;
            itemText.color = 0xFF000000;
            itemText.loadFont(fontPath);
            
            if (isHeader) {
                itemText.alignment = CENTER;
                itemText.x = 0;
            } else {
                itemText.alignment = LEFT;
                itemText.x = 20;
            }
            
            CitroG.state.members.push(itemText);
            menuItems.push(itemText);
            var rowIcon:CitroObject = null;

            if (!isHeader && creditsStuff[i][1] != '') {
                var iconName = creditsStuff[i][1];
                var ceaPath = 'romfs:/assets/images/credits/' + iconName + '.cea';
                var t3xPath = 'romfs:/assets/images/credits/' + iconName + '.t3x';
                var fallbackPath = 'romfs:/assets/images/icons/icon-face.t3x';
                
                var hasCEA = false;
                var hasT3X = false;
                var hasFallback = false;
                
                #if sys
                hasCEA = FileSystem.exists(ceaPath);
                hasT3X = FileSystem.exists(t3xPath);
                hasFallback = FileSystem.exists(fallbackPath);
                #end

                if (hasCEA) {
                    var icon = new CitroAnimate(ceaPath);
                    icon.scale.set(0.6, 0.6);
                    icon.bottom = false;
                    icon.x = 300;
                    icon.y = startY + (i * 22) - 5;
                    icon.play('idle');
                    icon.looped = true;
                    CitroG.state.members.push(icon);
                    rowIcon = icon;
                } 
                else if (hasT3X) {
                    var icon = new CitroSprite(300, startY + (i * 22) - 5);
                    icon.loadGraphic(t3xPath);
                    icon.scale.set(0.6, 0.6);
                    icon.bottom = false;
                    CitroG.state.members.push(icon);
                    rowIcon = icon;
                } 
                else if (hasFallback) {
                    var icon = new CitroSprite(300, startY + (i * 22) - 5);
                    icon.loadGraphic(fallbackPath);
                    icon.scale.set(0.6, 0.6);
                    icon.bottom = false;
                    CitroG.state.members.push(icon);
                    rowIcon = icon;
                }
            }
            iconArray.push(rowIcon);
        }

        descText = new CitroText(0, 200, '');
        descText.scale.set(0.35, 0.35);
        descText.bottom = false;
        descText.color = 0xFF000000;
        descText.alignment = CENTER;
        descText.loadFont(fontPath);
        CitroG.state.members.push(descText);

        changeSelection(0);
        super.create();
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        currentColor = lerpColor(currentColor, intendedColor, elapsed * 5.0);
        bg.color = currentColor;

        if (controls.UI_UP_P) changeSelection(-1);
        if (controls.UI_DOWN_P) changeSelection(1);
        
        if (controls.BACK) {
            CitroG.switchState(new MainMenuState());
        }

        if (controls.ACCEPT && iconArray.length > 0 && curSelected < iconArray.length) {
            var icon = iconArray[curSelected];
            if (icon is CitroAnimate) {
                var anim:CitroAnimate = cast icon;
                if (anim.curAnim != 'confirm') {
                    anim.play('confirm');
                    anim.looped = false;
                }
            }
        }

        for (icon in iconArray) {
            if (icon is CitroAnimate) {
                var anim:CitroAnimate = cast icon;
                if (anim.curAnim == 'confirm' && anim.finished) {
                    anim.play('idle');
                    anim.looped = true;
                }
            }
        }

        super.update(delta);
    }

    function changeSelection(change:Int = 0):Void {
        curSelected += change;
        if (curSelected < 0) curSelected = creditsStuff.length - 1;
        if (curSelected >= creditsStuff.length) curSelected = 0;
        
        // Skip headers in the direction of travel, so Up can wrap around.
        var step:Int = change < 0 ? -1 : 1;
        while (creditsStuff[curSelected][1] == '') {
            curSelected = (curSelected + step + creditsStuff.length) % creditsStuff.length;
        }

        if (creditsStuff[curSelected][1] == '') {
             for (i in 0...creditsStuff.length) {
                 if (creditsStuff[i][1] != '') {
                     curSelected = i;
                     break;
                 }
             }
        }

        var colorHex = creditsStuff[curSelected][4];
        if (colorHex != null && colorHex.length >= 6) {
            intendedColor = Std.parseInt('0xFF' + colorHex);
        }

        descText.text = creditsStuff[curSelected][2];
        
        for (i in 0...menuItems.length) {
            menuItems[i].alpha = (i == curSelected) ? 1.0 : 0.6;
        }
    }

    function lerpColor(a:Int, b:Int, t:Float):Int {
        if (t < 0) t = 0;
        if (t > 1) t = 1;
        var aR = (a >> 16) & 0xFF, aG = (a >> 8) & 0xFF, aB = a & 0xFF;
        var bR = (b >> 16) & 0xFF, bG = (b >> 8) & 0xFF, bB = b & 0xFF;
        var rR = Std.int(aR + (bR - aR) * t);
        var rG = Std.int(aG + (bG - aG) * t);
        var rB = Std.int(aB + (bB - aB) * t);
        return (0xFF << 24) | (rR << 16) | (rG << 8) | rB;
    }
}