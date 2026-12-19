package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import citro.backend.CitroSound;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import options.GameplayChangersSubstate;
import WeekData;
import Song;

using StringTools;

class FreeplayState extends MusicBeatState {
    var songs:Array<SongMetadata> = [];
    var curSelected:Int = 0;
    var curDifficulty:Int = 1; // 0 = Easy, 1 = Normal, 2 = Hard
    var bg:CitroSprite;
    var intendedColor:Int = 0xFF000000;
    var currentColor:Int = 0xFF000000;
    var scoreText:CitroText;
    var scoreBG:CitroSprite;
    var diffText:CitroText;
    var bottomBar:CitroSprite;
    var bottomText:CitroText;
    var songList:Array<{text:CitroText, targetY:Float, currentY:Float}> = [];
    var iconArray:Array<HealthIcon> = [];
    var previewSound:CitroSound;
    var instPlaying:Int = -1;

    override public function create():Void {
        setMusic('romfs:/assets/music/freakyMenu.cwav', 1.0, true);
        
        super.create();
        
        try {
            WeekData.reloadWeekFiles(false);
        } catch (e:Dynamic) {
            trace("WeekData load failed: " + e);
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
                            var cols:Array<Dynamic> = cast songData[2];
                            if (cols != null && cols.length >= 3) {
                                color = (0xFF << 24) | (Std.int(cols[0]) << 16) | (Std.int(cols[1]) << 8) | Std.int(cols[2]);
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
            songs.push(new SongMetadata("fresh", "dad", 0xFFA5004D, "fresh"));
            songs.push(new SongMetadata("dad-battle", "dad", 0xFFA5004D, "dad-battle"));
            songs.push(new SongMetadata("lost-duo", "ArtjomtobotC", 0xFFA5004D, "lost-duo"));
            songs.push(new SongMetadata("party-time", "Ethantobot11", 0xFFA5004D, "party-time"));
        }

        bg = new CitroSprite(0, 0);
        bg.loadGraphic('romfs:/assets/images/menuBG.t3x');
        bg.scale.set(0.5, 0.5);
        bg.screenCenter();
        CitroG.state.members.push(bg);

        for (i in 0...songs.length) {
            var songText = new CitroText(60, 120, songs[i].songName.toUpperCase());
            songText.alignment = LEFT;
            songText.borderStyle = OUTLINE;
            songText.borderColor = 0xFF000000;
            songText.borderSize = 1;
            songText.scale.set(0.5, 0.5);
            songText.bottom = false;
            CitroG.state.members.push(songText);
            
            songList.push({text: songText, targetY: 120, currentY: 120});
            var icon = new HealthIcon(20, 120, songs[i].songCharacter, false);
            icon.scale.set(0.4, 0.4);
            icon.bottom = false;
            CitroG.state.members.push(icon);
            iconArray.push(icon);
        }

        scoreBG = new CitroSprite(200, 5);
        scoreBG.makeGraphic(200, 40, 0xFF000000);
        scoreBG.alpha = 0.6;
        scoreBG.bottom = false;
        CitroG.state.members.push(scoreBG);

        scoreText = new CitroText(390, 10, "PERSONAL BEST: 0 (0.00%)");
        scoreText.alignment = RIGHT;
        scoreText.scale.set(0.4, 0.4);
        scoreText.borderStyle = OUTLINE;
        scoreText.borderColor = 0xFFFFFFFF;
        scoreText.borderSize = 1;
        scoreText.bottom = false;
        CitroG.state.members.push(scoreText);

        diffText = new CitroText(390, 35, "< NORMAL >");
        diffText.alignment = RIGHT;
        diffText.scale.set(0.4, 0.4);
        diffText.borderStyle = OUTLINE;
        diffText.borderColor = 0xFFFFFFFF;
        diffText.borderSize = 1;
        diffText.bottom = false;
        CitroG.state.members.push(diffText);

        bottomBar = new CitroSprite(0, 215);
        bottomBar.makeGraphic(CitroG.WIDTH, 25, 0xFF000000);
        bottomBar.alpha = 0.6;
        bottomBar.bottom = false;
        CitroG.state.members.push(bottomBar);

        bottomText = new CitroText(0, 220, "[A] Play  [B] Back  [X] Preview  [Y] Gameplay Changers  [</>] Difficulty");
        bottomText.alignment = CENTER;
        bottomText.screenCenter(X);
        bottomText.scale.set(0.35, 0.35);
        bottomText.borderStyle = OUTLINE;
        bottomText.borderColor = 0xFFFFFFFF;
        bottomText.borderSize = 1;
        bottomText.bottom = false;
        CitroG.state.members.push(bottomText);

        changeSelection(0, false);
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        super.update(delta);
        
        currentColor = lerpColor(currentColor, intendedColor, elapsed * 5.0);
        bg.color = currentColor;

        for (i in 0...songList.length) {
            var item = songList[i];
            item.currentY += (item.targetY - item.currentY) * (elapsed * 15.0);
            item.text.y = item.currentY;
            var targetAlpha:Float = (i == curSelected) ? 1.0 : 0.6;
            item.text.alpha += (targetAlpha - item.text.alpha) * (elapsed * 10.0);
            if (iconArray[i] != null) {
                iconArray[i].y = item.currentY - 10;
                iconArray[i].alpha = item.text.alpha;
            }
        }

        // The Gameplay Changers substate is open: it reads the buttons, not us.
        if (CitroG.substate != null) return;

        if (HID.keyPressed(HIDKey.B)) {
            stopPreview();
            MusicBeatState.switchState(new MainMenuState());
            return;
        }

        if (HID.keyPressed(HIDKey.Y)) {
            openSubstate(new GameplayChangersSubstate());
            return;
        }

        if (HID.keyPressed(HIDKey.UP)) changeSelection(-1);
        if (HID.keyPressed(HIDKey.DOWN)) changeSelection(1);
        if (HID.keyPressed(HIDKey.LEFT)) changeDiff(-1);
        if (HID.keyPressed(HIDKey.RIGHT)) changeDiff(1);
        if (HID.keyPressed(HIDKey.A)) {
            stopPreview();
            if (songs.length > 0) {
                var selected = songs[curSelected];
                try {
                    var diffSuffix = "";
                    if (curDifficulty == 0) diffSuffix = "-easy";
                    else if (curDifficulty == 2) diffSuffix = "-hard";
                    var folder = selected.songName.toLowerCase();
                    var chartKey = Paths.chartKey(folder, folder + diffSuffix);
                    // Fall back to the Normal chart when this difficulty has no file.
                    var loadedSong = Paths.exists(chartKey)
                        ? Song.loadFromJson(folder + diffSuffix, folder)
                        : Song.loadFromJson(folder, folder);
                    
                    PlayState.SONG = loadedSong;
                    CitroG.sound.stopMusic();
                    LoadingState.loadAndSwitchState(new PlayState());
                } catch (e:Dynamic) {
                    trace("Failed to load song: " + e);
                    // Emergency fallback
                    PlayState.SONG = Song.loadFromJson(selected.songName.toLowerCase(), selected.songName.toLowerCase());
                    CitroG.sound.stopMusic();
                    LoadingState.loadAndSwitchState(new PlayState());
                }
            }
        }
        
        if (HID.keyPressed(HIDKey.X)) {
            playPreview();
        }
    }

    function changeSelection(change:Int = 0, playSound:Bool = true):Void {
        curSelected += change;
        if (curSelected < 0) curSelected = songs.length - 1;
        if (curSelected >= songs.length) curSelected = 0;
        var spacing:Float = 45.0;
        var centerOffset:Float = 120.0;
        for (i in 0...songList.length) {
            songList[i].targetY = centerOffset + ((i - curSelected) * spacing);
        }

        intendedColor = songs[curSelected].color;
        updateDiffText();
        
        if (playSound) CitroG.sound.play('romfs:/assets/sounds/scrollMenu.cwav');
    }

    function changeDiff(change:Int = 0):Void {
        curDifficulty += change;
        if (curDifficulty < 0) curDifficulty = 2;
        if (curDifficulty > 2) curDifficulty = 0;
        
        updateDiffText();
        CitroG.sound.play('romfs:/assets/sounds/scrollMenu.cwav');
    }

    function updateDiffText():Void {
        var diffs:Array<String> = ["EASY", "NORMAL", "HARD"];
        diffText.text = "< " + diffs[curDifficulty] + " >";
    }

    function playPreview():Void {
        if (instPlaying == curSelected) return;
        stopPreview();
        
        var selected = songs[curSelected];
        var path = Paths.inst(selected.songName);
        
        #if sys
        if (sys.FileSystem.exists(path)) {
            previewSound = CitroG.sound.play(path, 0.5, true);
            instPlaying = curSelected;
        }
        #end
    }

    function stopPreview():Void {
        if (previewSound != null) {
            previewSound.stop();
            previewSound = null;
        }
        instPlaying = -1;
    }

    function lerpColor(a:Int, b:Int, t:Float):Int {
        if (t < 0) t = 0;
        if (t > 1) t = 1;
        var aA = (a >> 24) & 0xFF, aR = (a >> 16) & 0xFF, aG = (a >> 8) & 0xFF, aB = a & 0xFF;
        var bA = (b >> 24) & 0xFF, bR = (b >> 16) & 0xFF, bG = (b >> 8) & 0xFF, bB = b & 0xFF;
        var rA = Std.int(aA + (bA - aA) * t);
        var rR = Std.int(aR + (bR - aR) * t);
        var rG = Std.int(aG + (bG - aG) * t);
        var rB = Std.int(aB + (bB - aB) * t);
        return (0xFF << 24) | (rR << 16) | (rG << 8) | rB;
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
