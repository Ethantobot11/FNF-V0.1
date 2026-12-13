package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import WeekData;

using StringTools;

class FreeplayState extends CitroState {
    var songs:Array<SongMetadata> = [];
    var curSelected:Int = 0;
    
    var uiText:CitroText;
    var weekNameText:CitroText;
    var songNameText:CitroText;

    override public function create():Void {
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
        
        try {
            WeekData.reloadWeekFiles(false);
        } catch (e:Dynamic) {
            trace("WeekData load failed, using fallback: " + e);
        }

        var hasSongs = false;
        for (weekName in WeekData.weeksList) {
            var week = WeekData.weeksLoaded.get(weekName);
            if (week != null && !week.hideFreeplay && week.songs != null) {
                var weekColor:Int = 0xFFFFFF;
                if (week.freeplayColor != null && week.freeplayColor.length >= 3) {
                    weekColor = (0xFF << 24) | (week.freeplayColor[0] << 16) | (week.freeplayColor[1] << 8) | week.freeplayColor[2];
                }

                for (songData in week.songs) {
                    if (songData != null && songData.length >= 2) {
                        var sName:String = Std.string(songData[0]);
                        var sChar:String = Std.string(songData[1]);
                        var color:Int = weekColor;
                        if (songData.length >= 3 && songData[2] != null) {
                            var cols:Array<Int> = cast songData[2];
                            if (cols.length >= 3) {
                                color = (0xFF << 24) | (cols[0] << 16) | (cols[1] << 8) | cols[2];
                            }
                        }
                        songs.push(new SongMetadata(sName, sChar, color, week.weekName));
                        hasSongs = true;
                    }
                }
            }
        }
        
        if (!hasSongs) {
            songs.push(new SongMetadata("tutorial", "gf", 0xFFA5004D, "tutorial"));
            songs.push(new SongMetadata("bopeebo", "dad", 0xFF300150, "bopeebo"));
            songs.push(new SongMetadata("fresh", "dad", 0xFF300150, "fresh"));
            songs.push(new SongMetadata("dad-battle", "dad", 0xFF300150, "dad-battle"));
        }

        uiText = new CitroText(0, 30, "Freeplay\n[A] Play  [B] Back\n[L]/[R] Scroll");
        uiText.alignment = LEFT;
        uiText.screenCenter(X);
        uiText.scale.set(0.5, 0.5);
        CitroG.state.members.push(uiText);

        weekNameText = new CitroText(0, 60, "");
        weekNameText.alignment = LEFT;
        weekNameText.screenCenter(X);
        weekNameText.scale.set(0.5, 0.5);
        CitroG.state.members.push(weekNameText);

        songNameText = new CitroText(0, 100, "");
        songNameText.alignment = LEFT;
        songNameText.screenCenter(X);
        songNameText.scale.set(0.6, 0.6);
        CitroG.state.members.push(songNameText);

        updateSelection();
        super.create();
    }

    function updateSelection():Void {
        if (songs.length > 0) {
            var selected = songs[curSelected];
            weekNameText.text = selected.weekName;
            songNameText.text = "Song: " + selected.songName + "\nCharacter: " + selected.songCharacter;
        } else {
            weekNameText.text = "";
            songNameText.text = "No songs found.";
        }
    }

    override public function update(delta:Int):Void {
        if (HID.keyPressed(HIDKey.A)) {
            if (songs.length > 0) {
                var selected = songs[curSelected];
                try {
                    PlayState.SONG = Song.loadFromJson(selected.songName.toLowerCase(), selected.songName.toLowerCase());
                    CitroG.switchState(new PlayState());
                } catch (e:Dynamic) {
                    trace("Failed to load song: " + e);
                }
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
    public var weekName:String;
    
    public function new(name:String, char:String, col:Int, week:String) {
        this.songName = name;
        this.songCharacter = char;
        this.color = col;
        this.weekName = week;
    }
}