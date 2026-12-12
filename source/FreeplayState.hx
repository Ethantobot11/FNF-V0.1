package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import sys.FileSystem;
import JsonUtil;

using StringTools;

class FreeplayState extends CitroState {
    var songs:Array<SongMetadata> = [];
    var curSelected:Int = 0;
    var uiText:CitroText;
    var songNameText:CitroText;

    override public function create():Void {
        loadWeeks();
        
        uiText = new CitroText(0, 20, "Freeplay\n[A] Play  [B] Back\n[L]/[R] Scroll");
        uiText.alignment = CENTER;
        uiText.screenCenter(X);
        uiText.scale.set(0.5, 0.5);
        CitroG.state.members.push(uiText);

        songNameText = new CitroText(0, 60, "");
        songNameText.alignment = CENTER;
        songNameText.screenCenter(X);
        songNameText.scale.set(0.6, 0.6);
        CitroG.state.members.push(songNameText);

        updateSelection();
        super.create();
    }

    function loadWeeks():Void {
        var weeksDir = "romfs:/assets/weeks/";
        #if sys
        if (FileSystem.exists(weeksDir)) {
            var files = FileSystem.readDirectory(weeksDir);
            for (file in files) {
                if (file.endsWith(".json")) {
                    var path = weeksDir + file;
                    var data = JsonUtil.loadJson(path);
                    if (data != null && JsonUtil.getFieldTrimmed(data, "songs") != null) {
                        var weekSongs:Array<Dynamic> = cast JsonUtil.getFieldTrimmed(data, "songs");
                        for (songData in weekSongs) {
                            if (songData != null && songData.length >= 2) {
                                var sName:String = Std.string(songData[0]);
                                var sChar:String = Std.string(songData[1]);
                                var color:Int = 0xFFFFFF;
                                if (songData.length >= 3 && songData[2] != null) {
                                    var cols:Array<Int> = cast songData[2];
                                    if (cols.length >= 3) {
                                        color = (0xFF << 24) | (cols[0] << 16) | (cols[1] << 8) | cols[2];
                                    }
                                }
                                songs.push(new SongMetadata(sName, sChar, color));
                            }
                        }
                    }
                }
            }
        }
        #end
        
        if (songs.length == 0) {
            songs.push(new SongMetadata("Tutorial", "gf", 0xFFA5004D));
        }
    }

    function updateSelection():Void {
        if (songs.length > 0) {
            songNameText.text = "Selected: " + songs[curSelected].songName + "\nCharacter: " + songs[curSelected].songCharacter;
        } else {
            songNameText.text = "No songs found.";
        }
    }

    override public function update(delta:Int):Void {
        if (HID.keyPressed(HIDKey.A)) {
            if (songs.length > 0) {
                var selected = songs[curSelected];
                PlayState.SONG = Song.loadFromJson(selected.songName.toLowerCase(), selected.songName.toLowerCase());
                CitroG.switchState(new PlayState());
            }
        } else if (HID.keyPressed(HIDKey.B)) {
            CitroG.switchState(new MainMenuState());
        } else if (HID.keyPressed(HIDKey.L) || HID.keyPressed(HIDKey.UP)) {
            curSelected--;
            if (curSelected < 0) curSelected = songs.length - 1;
            updateSelection();
        } else if (HID.keyPressed(HIDKey.R) || HID.keyPressed(HIDKey.DOWN)) {
            curSelected++;
            if (curSelected >= songs.length) curSelected = 0;
            updateSelection();
        }
        super.update(delta);
    }
}

class SongMetadata {
    public var songName:String;
    public var songCharacter:String;
    public var color:Int;
    public function new(name:String, char:String, col:Int) {
        this.songName = name;
        this.songCharacter = char;
        this.color = col;
    }
}