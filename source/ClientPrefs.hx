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

    /**
     * Gameplay changers (Freeplay -> Y), same names as Psych Engine:
     * scrolltype ('multiplicative' | 'constant'), scrollspeed, healthgain, healthloss, instakill, practice, botplay.
     */
    public static var gameplaySettings:Map<String, Dynamic> = new Map();

    public static function defaultGameplaySettings():Map<String, Dynamic> {
        final m:Map<String, Dynamic> = new Map();
        m.set('scrolltype', 'multiplicative');
        m.set('scrollspeed', 1.0);
        m.set('healthgain', 1.0);
        m.set('healthloss', 1.0);
        m.set('instakill', false);
        m.set('practice', false);
        m.set('botplay', false);
        return m;
    }

    public static function resetGameplaySettings():Void {
        gameplaySettings = defaultGameplaySettings();
        saveSettings();
    }

    public static function getGameplaySetting(name:String, ?defaultValue:Dynamic):Dynamic {
        final v:Dynamic = gameplaySettings.get(name);
        return v != null ? v : defaultValue;
    }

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

        gameplaySettings = defaultGameplaySettings();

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
        var saveData:Dynamic = CitroG.save.data;
        if (saveData == null) return;
        if (Reflect.hasField(saveData, "downScroll")) data.downScroll = saveData.downScroll;
        if (Reflect.hasField(saveData, "middleScroll")) data.middleScroll = saveData.middleScroll;
        if (Reflect.hasField(saveData, "ghostTapping")) data.ghostTapping = saveData.ghostTapping;
        if (Reflect.hasField(saveData, "flashing")) data.flashing = saveData.flashing;
        if (Reflect.hasField(saveData, "framerate")) data.framerate = saveData.framerate;
        if (Reflect.hasField(saveData, "showFPS")) data.showFPS = saveData.showFPS;
        if (Reflect.hasField(saveData, "antialiasing")) data.antialiasing = saveData.antialiasing;
        if (Reflect.hasField(saveData, "lowQuality")) data.lowQuality = saveData.lowQuality;
        if (Reflect.hasField(saveData, "shaders")) data.shaders = saveData.shaders;
        if (Reflect.hasField(saveData, "hitsoundVolume")) data.hitsoundVolume = saveData.hitsoundVolume;
        if (Reflect.hasField(saveData, "botplayName")) data.botplayName = saveData.botplayName;
        if (Reflect.hasField(saveData, "sickWindow")) data.sickWindow = saveData.sickWindow;
        if (Reflect.hasField(saveData, "gameplaySettings")) {
            final saved:Dynamic = Reflect.field(saveData, "gameplaySettings");
            if (saved != null) {
                for (key in Reflect.fields(saved)) {
                    if (gameplaySettings.exists(key)) gameplaySettings.set(key, Reflect.field(saved, key));
                }
            }
        }
        if (Reflect.hasField(saveData, "keyBinds")) {
            var loadedBinds:Dynamic = saveData.keyBinds;
            if (loadedBinds != null) {
                for (key in Reflect.fields(loadedBinds)) {
                    if (keyBinds.exists(key)) {
                        var val:Dynamic = Reflect.field(loadedBinds, key);
                        if (val != null && Std.is(val, Array)) {
                            var arr:Array<Int> = [];
                            var valArray:Array<Dynamic> = cast val;
                            for (item in valArray) {
                                arr.push(Std.int(item));
                            }
                            keyBinds.set(key, arr);
                        }
                    }
                }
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
        final gs:Dynamic = {};
        for (key in gameplaySettings.keys()) Reflect.setField(gs, key, gameplaySettings.get(key));
        Reflect.setField(saveData, "gameplaySettings", gs);
        Reflect.setField(saveData, "keyBinds", keyBinds);
        CitroG.save.data = saveData;
        CitroG.save.flush();
    }
}
