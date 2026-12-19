package editors;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import Controls;

class EditorMenuState extends MusicBeatState {
    public static var curSelected:Int = 0;
    var options:Array<String> = ['Character Editor', 'Charting State', 'Dialogue Editor', 'Lua Editor', 'Noteskin Editor', 'Note Splash Editor'];
    var menuItems:Array<CitroText> = [];
    

    override public function create():Void {
        setMusic(Paths.music('freakyMenu'), 1.0, true);
        controls = new Controls();

        var bg = new CitroSprite(0, 0);
        bg.loadGraphic(Paths.image('menuBG'));
        bg.scale.set(0.5, 0.5);
        bg.screenCenter();
        CitroG.state.members.push(bg);

        var bgbottom = new CitroSprite(0, 0);
        bgbottom.loadGraphic(Paths.image('menuBG'));
        bgbottom.scale.set(0.5, 0.5);
        bgbottom.bottom = true;
        bgbottom.screenCenter();
        CitroG.state.members.push(bgbottom);
        
        var title = new CitroText(0, 40, "SELECT EDITOR");
        title.alignment = LEFT;
        title.screenCenter(X);
        title.scale.set(0.7, 0.7);
        CitroG.state.members.push(title);

        for (i in 0...options.length) {
            var item = new CitroText(0, 70 + (i * 32), options[i]);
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
            switch (curSelected) {
                case 0: CitroG.switchState(new CharacterEditorState());
                case 1: CitroG.switchState(new ChartingState());
                case 2: CitroG.switchState(new DialogueEditorState());
                case 3:
                    FileBrowserState.pickExtensions = ['.lua'];
                    FileBrowserState.onFilePicked = function(path:String) {
                        CitroG.switchState(new LuaEditorState(path));
                    };
                    CitroG.switchState(new FileBrowserState());
                case 4: CitroG.switchState(new AssetEditorState(0));
                case 5: CitroG.switchState(new AssetEditorState(1));
            }
        }
        if (controls.BACK) CitroG.switchState(new MainMenuState());
        super.update(delta);
    }

    function changeItem(huh:Int = 0):Void {
        curSelected += huh;
        if (curSelected >= options.length) curSelected = 0;
        if (curSelected < 0) curSelected = options.length - 1;

        for (i in 0...menuItems.length) {
            if (i == curSelected) {
                menuItems[i].color = 0xFFFFD700;
                menuItems[i].scale.set(0.6, 0.6);
            } else {
                menuItems[i].color = 0xFFFFFFFF;
                menuItems[i].scale.set(0.5, 0.5);
            }
            menuItems[i].screenCenter(X);
        }
    }
}