package;

import citro.CitroG;
import haxe3ds.services.HID.HIDKey;

@:structInit
class SaveData {
    public var downScroll:Bool = false;
    public var middleScroll:Bool = false;
    public var ghostTapping:Bool = true;
    public var flashing:Bool = true;
    public var framerate:Int = 60;
    public var showFPS:Bool = false;
    public var antialiasing:Bool = true;
    public var lowQuality:Bool = false;
    public var shaders:Bool = true;
    public var hitsoundVolume:Float = 0.0;
    public var botplayName:String = 'Normal';
    public var sickWindow:Int = 45;
}

@:headerInclude("3ds.h")
class ClientPrefs {
    public static var data:SaveData = {};
    public static var defaultData:SaveData = {};
    public static var keyBinds:Map<String, Array<Int>> = [];
    public static var defaultKeyBinds:Map<String, Array<Int>> = [];

    public static function init() {
        defaultData = {
            downScroll: false, middleScroll: false, ghostTapping: true, flashing: true, framerate: 60,
            showFPS: false, antialiasing: true, lowQuality: false, shaders: true,
            hitsoundVolume: 0.0, botplayName: 'Normal', sickWindow: 45
        };
        
        data = {
            downScroll: defaultData.downScroll, middleScroll: defaultData.middleScroll,
            ghostTapping: defaultData.ghostTapping, flashing: defaultData.flashing, framerate: defaultData.framerate,
            showFPS: defaultData.showFPS, antialiasing: defaultData.antialiasing, lowQuality: defaultData.lowQuality,
            shaders: defaultData.shaders, hitsoundVolume: defaultData.hitsoundVolume,
            botplayName: defaultData.botplayName, sickWindow: defaultData.sickWindow
        };

        defaultKeyBinds = [
            'note_up' => [HIDKey.X, HIDKey.UP], 'note_down' => [HIDKey.B, HIDKey.DOWN],
            'note_left' => [HIDKey.Y, HIDKey.LEFT], 'note_right' => [HIDKey.A, HIDKey.RIGHT],
            'ui_up' => [HIDKey.UP], 'ui_down' => [HIDKey.DOWN], 'ui_left' => [HIDKey.LEFT], 'ui_right' => [HIDKey.RIGHT],
            'accept' => [HIDKey.A], 'back' => [HIDKey.B], 'pause' => [HIDKey.START], 'reset' => [HIDKey.SELECT]
        ];
        
        keyBinds = [
            'note_up' => defaultKeyBinds.get('note_up').copy(), 'note_down' => defaultKeyBinds.get('note_down').copy(),
            'note_left' => defaultKeyBinds.get('note_left').copy(), 'note_right' => defaultKeyBinds.get('note_right').copy(),
            'ui_up' => defaultKeyBinds.get('ui_up').copy(), 'ui_down' => defaultKeyBinds.get('ui_down').copy(),
            'ui_left' => defaultKeyBinds.get('ui_left').copy(), 'ui_right' => defaultKeyBinds.get('ui_right').copy(),
            'accept' => defaultKeyBinds.get('accept').copy(), 'back' => defaultKeyBinds.get('back').copy(),
            'pause' => defaultKeyBinds.get('pause').copy(), 'reset' => defaultKeyBinds.get('reset').copy()
        ];

        loadPrefs();
    }

    public static function loadPrefs() {
        var saveData = CitroG.save.data;
        if (saveData == null) return;
        if (saveData.downScroll != null) data.downScroll = saveData.downScroll;
        if (saveData.middleScroll != null) data.middleScroll = saveData.middleScroll;
        if (saveData.ghostTapping != null) data.ghostTapping = saveData.ghostTapping;
        if (saveData.flashing != null) data.flashing = saveData.flashing;
        if (saveData.framerate != null) data.framerate = saveData.framerate;
        if (saveData.showFPS != null) data.showFPS = saveData.showFPS;
        if (saveData.antialiasing != null) data.antialiasing = saveData.antialiasing;
        if (saveData.lowQuality != null) data.lowQuality = saveData.lowQuality;
        if (saveData.shaders != null) data.shaders = saveData.shaders;
        if (saveData.hitsoundVolume != null) data.hitsoundVolume = saveData.hitsoundVolume;
        if (saveData.botplayName != null) data.botplayName = saveData.botplayName;
        if (saveData.sickWindow != null) data.sickWindow = saveData.sickWindow;
        if (saveData.keyBinds != null) {
            var loadedBinds:Map<String, Array<Int>> = saveData.keyBinds;
            for (key in loadedBinds.keys()) {
                if (keyBinds.exists(key)) keyBinds.set(key, loadedBinds.get(key));
            }
        }
    }

    public static function saveSettings() {
        var saveData:Dynamic = CitroG.save.data;
        if (saveData == null) saveData = {};
        
        Reflect.setField(saveData, "downScroll", data.downScroll);
        Reflect.setField(saveData, "middleScroll", data.middleScroll);
        Reflect.setField(saveData, "ghostTapping", data.ghostTapping);
        Reflect.setField(saveData, "flashing", data.flashing);
        Reflect.setField(saveData, "framerate", data.framerate);
        Reflect.setField(saveData, "showFPS", data.showFPS);
        Reflect.setField(saveData, "antialiasing", data.antialiasing);
        Reflect.setField(saveData, "lowQuality", data.lowQuality);
        Reflect.setField(saveData, "shaders", data.shaders);
        Reflect.setField(saveData, "hitsoundVolume", data.hitsoundVolume);
        Reflect.setField(saveData, "botplayName", data.botplayName);
        Reflect.setField(saveData, "sickWindow", data.sickWindow);
        Reflect.setField(saveData, "keyBinds", keyBinds);
        CitroG.save.data = saveData;
        CitroG.save.flush();
    }
}