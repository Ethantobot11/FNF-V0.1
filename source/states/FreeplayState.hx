package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroText;
import citro.object.CitroSprite;
import citro.backend.CitroSound;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import options.GameplayChangersSubstate;
import backend.WeekData;
import backend.Song;

using StringTools;

class FreeplayState extends MusicBeatState {
    var songs:Array<SongMetadata> = [];
    var curSelected:Int = 0;
    var curDifficulty:Int = 1; 
    var bg:CitroSprite;
    var intendedColor:Int = 0xFF000000;
    var currentColor:Int = 0xFF000000;
    var scoreText:Alphabet;
    var scoreBG:CitroSprite;
    var diffText:Alphabet;
    var bottomBar:CitroSprite;
    var bottomText:Alphabet;
    var songList:Array<{text:Alphabet, targetY:Float, currentY:Float}> = [];
    var iconArray:Array<HealthIcon> = [];
    var previewSound:CitroSound;
    var instPlaying:Int = -1;

    override public function create():Void {
        setMusic(Paths.music('freakyMenu'), 1.0, true);
        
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
        bg.loadGraphic(Paths.image('menuBG'));
        bg.scale.set(0.5, 0.5);
        bg.screenCenter();
        CitroG.state.members.push(bg);

        for (i in 0...songs.length) {
            var songText = new Alphabet(60, 120, songs[i].songName.toUpperCase(), true, 0.5);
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

        scoreText = new Alphabet(0, 10, "PERSONAL BEST: 0 (0.00%)", true, 0.4);
        scoreText.autoCenter = true;
        CitroG.state.members.push(scoreText);

        diffText = new Alphabet(0, 190, "< NORMAL >", true, 0.4);
        diffText.autoCenter = true;
        CitroG.state.members.push(diffText);

        bottomBar = new CitroSprite(0, 215);
        bottomBar.makeGraphic(CitroG.WIDTH, 25, 0xFF000000);
        bottomBar.alpha = 0.6;
        bottomBar.bottom = false;
        CitroG.state.members.push(bottomBar);

        bottomText = new Alphabet(0, 220, "[A] Play  [B] Back  [X] Preview  [Y] Gameplay Changers  [</>] Difficulty", true, 0.35);
        bottomText.autoCenter = true;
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
            // Only animate/draw the handful of entries that are on screen:
            // every Alphabet is dozens of glyph sprites.
            var onScreen:Bool = item.targetY > -50 && item.targetY < 290;
            item.text.setVisible(onScreen);
            if (iconArray[i] != null) iconArray[i].visible = onScreen;
            if (!onScreen) {
                item.currentY = item.targetY;
                continue;
            }
            item.currentY += (item.targetY - item.currentY) * (elapsed * 15.0);
            item.text.setY(item.currentY);
            var targetAlpha:Float = (i == curSelected) ? 1.0 : 0.6;
            var curAlpha:Float = item.text.getAlpha();
            item.text.setAlpha(curAlpha + (targetAlpha - curAlpha) * (elapsed * 10.0));
            if (iconArray[i] != null) {
                iconArray[i].y = item.currentY - 10;
                iconArray[i].alpha = item.text.getAlpha();
            }
        }

        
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
                    
                    var loadedSong = Paths.exists(chartKey)
                        ? Song.loadFromJson(folder + diffSuffix, folder)
                        : Song.loadFromJson(folder, folder);
                    
                    PlayState.SONG = loadedSong;
                    CitroG.sound.stopMusic();
                    LoadingState.loadAndSwitchState(new PlayState());
                } catch (e:Dynamic) {
                    trace("Failed to load song: " + e);
                    
                    PlayState.SONG = Song.loadFromJson(selected.songName.toLowerCase(), selected.songName.toLowerCase());
                    CitroG.sound.stopMusic();
                    LoadingState.loadAndSwitchState(new PlayState());
                }
            }
        }
        
        if (HID.keyPressed(HIDKey.X)) {
            if (previewSound == null) {
                playPreview();
            } else if (previewSound.isPaused) {
                previewSound.resume();
                pauseMenuMusic();
            } else {
                previewSound.pause();
                resumeMenuMusic();
            }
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
        
        if (playSound) CitroG.sound.play(Paths.sound('scrollMenu'));
    }

    function changeDiff(change:Int = 0):Void {
        curDifficulty += change;
        if (curDifficulty < 0) curDifficulty = 2;
        if (curDifficulty > 2) curDifficulty = 0;
        
        updateDiffText();
        CitroG.sound.play(Paths.sound('scrollMenu'));
    }

    function updateDiffText():Void {
        var diffs:Array<String> = ["EASY", "NORMAL", "HARD"];
        diffText.text = "< " + diffs[curDifficulty] + " >";
    }

    function playPreview():Void {
        if (instPlaying == curSelected) return;
        stopPreview();
        pauseMenuMusic();
        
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
        resumeMenuMusic();
    }

    var previewPausedMusic:Bool = false;

    function pauseMenuMusic():Void {
        var music:CitroSound = CitroG.sound.currentMusic;
        if (music != null && !music.isPaused) {
            music.pause();
            previewPausedMusic = true;
        }
    }

    function resumeMenuMusic():Void {
        if (!previewPausedMusic) return;
        previewPausedMusic = false;
        var music:CitroSound = CitroG.sound.currentMusic;
        if (music != null && music.isPaused) music.resume();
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
