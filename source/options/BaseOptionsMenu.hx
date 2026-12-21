package options;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backend.Controls;
import backend.ClientPrefs;

class BaseOptionsMenu extends MusicBeatState {
    public var title:String = 'Options';
    public var optionsArray:Array<Option> = [];
    public var menuItems:Array<Alphabet> = [];
    public var descText:Alphabet;
    public var checkboxes:Array<CheckboxThingie> = [];
    public var curSelected:Int = 0;
    
    public var bg:CitroSprite;

    override public function create():Void {
        controls = new Controls();
        setMusic(Paths.music('freakyMenu'), 1.0, true);
        
        bg = new CitroSprite(0, 0);
        bg.loadGraphic(Paths.image('menuDesat'));
        bg.scale.set(0.5, 0.5);
        bg.color = 0xFFFFCC00;
        bg.screenCenter();
        CitroG.state.members.push(bg);

        var titleText = new Alphabet(0, 20, title, true, 0.5);
        titleText.autoCenter = true;
        titleText.setTint(0xFF000000);
        CitroG.state.members.push(titleText);

        descText = new Alphabet(20, 200, '', true, 0.35);
        descText.setTint(0xFF000000);
        CitroG.state.members.push(descText);

        for (i in 0...optionsArray.length) {
            var item = new Alphabet(20, 60 + (i * 30), optionsArray[i].name, true, 0.4);
            item.setTint(0xFF000000);
            CitroG.state.members.push(item);
            menuItems.push(item);

            var checkbox = new CheckboxThingie(2, 60 + (i * 30), optionsArray[i].getValue() == true);
            checkbox.visible = optionsArray[i].type == 'bool';
            CitroG.state.members.push(checkbox);
            checkboxes.push(checkbox);
        }

        changeSelection(0);
        super.create();
    }

    override public function update(delta:Int):Void {
        if (controls.UI_UP_P) changeSelection(-1);
        if (controls.UI_DOWN_P) changeSelection(1);
        
        if (controls.BACK) {
            CitroG.switchState(new OptionsState());
        }

        if (controls.ACCEPT) {
            if (optionsArray[curSelected].type == 'bool') {
                var currentVal:Bool = optionsArray[curSelected].getValue();
                optionsArray[curSelected].setValue(!currentVal);
                updateTextFrom(optionsArray[curSelected]);
            }
        }

        if (controls.UI_LEFT_P || controls.UI_RIGHT_P) {
            var add:Float = controls.UI_LEFT ? -1 : 1;
            var opt = optionsArray[curSelected];
            
            switch (opt.type) {
                case 'int':
                    var val:Int = cast opt.getValue();
                    var change:Int = cast opt.changeValue;
                    val += Std.int(add * change);
                    if (opt.minValue != null && val < cast opt.minValue) val = cast opt.minValue;
                    if (opt.maxValue != null && val > cast opt.maxValue) val = cast opt.maxValue;
                    opt.setValue(val);
                    
                case 'float', 'percent':
                    var val:Float = cast opt.getValue();
                    var change:Float = cast opt.changeValue;
                    val += add * change;
                    if (opt.minValue != null && val < cast opt.minValue) val = cast opt.minValue;
                    if (opt.maxValue != null && val > cast opt.maxValue) val = cast opt.maxValue;
                    opt.setValue(val);
                    
                case 'string':
                    var idx:Int = opt.curOption;
                    idx += Std.int(add);
                    if (idx < 0) idx = opt.options.length - 1;
                    if (idx >= opt.options.length) idx = 0;
                    opt.curOption = idx;
                    opt.setValue(opt.options[idx]);
            }
            updateTextFrom(opt);
        }

        super.update(delta);
    }

    public function addOption(option:Option):Void {
        optionsArray.push(option);
    }

    function changeSelection(change:Int = 0):Void {
        curSelected += change;
        if (curSelected < 0) curSelected = optionsArray.length - 1;
        if (curSelected >= optionsArray.length) curSelected = 0;

        descText.text = optionsArray[curSelected].description;
        
        for (i in 0...menuItems.length) {
            menuItems[i].setAlpha((i == curSelected) ? 1.0 : 0.6);
        }
        
        updateTextFrom(optionsArray[curSelected]);
    }

    function updateTextFrom(option:Option):Void {
        if (curSelected < menuItems.length) {
            var valStr:String = '';
            switch (option.type) {
                case 'bool':
                    valStr = '';
                    if (curSelected < checkboxes.length) checkboxes[curSelected].daValue = option.getValue() == true;
                case 'int', 'float', 'percent':
                    valStr = Std.string(option.getValue());
                case 'string':
                    valStr = option.getValue();
            }
            menuItems[curSelected].text = option.name + ': ' + valStr;
        }
    }
}
