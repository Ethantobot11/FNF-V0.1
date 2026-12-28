package states;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroAnimate;
import citro.backend.CitroSound;
import backend.Controls;
import backend.Song;
import backend.JsonUtil;
#if sys
import sys.FileSystem;
#end

class LoadingState extends CitroState {
    static inline var MIN_TIME:Float = 3.0;

    var target:CitroState;
    var funkay:CitroSprite;
    var loadBar:CitroSprite;
    var statusText:CitroText;
    var controls:Controls;

    var tasks:Array<String->Void> = [];
    var taskIndex:Int = 0;
    var progress:Float = 0;
    var elapsedTotal:Float = 0;
    var finished:Bool = false;

    public function new(target:CitroState) {
        super();
        this.target = target;
    }

    override public function create():Void {
        controls = new Controls();
        CitroG.sound.stopMusic(); 
        // Fresh CEA data + a GC pass between songs; doing it here is a safe
        // point (done used to happen while a pause menu was closing).
        CitroAnimate.clearCache();
        #if cpp
        cpp.vm.Gc.run(true);
        #end
        var bg = new CitroSprite(0, 0);
        bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFFCAFF4D);
        bg.bottom = false;
        CitroG.state.members.push(bg);
        funkay = new CitroSprite(0, 0);
        try funkay.loadGraphic(Paths.image('funkay')) catch (e:Dynamic) {}
        funkay.scale.set(0.5, 0.5);
        funkay.screenCenter();
        CitroG.state.members.push(funkay);
        loadBar = new CitroSprite(0, CitroG.HEIGHT - 18);
        loadBar.makeGraphic(CitroG.WIDTH, 8, 0xFFFF16D2);
        loadBar.bottom = false;
        CitroG.state.members.push(loadBar);
        statusText = new CitroText(0, CitroG.HEIGHT - 40, "Loading...");
        statusText.alignment = CENTER;
        statusText.screenCenter(X);
        statusText.scale.set(0.4, 0.4);
        statusText.bottom = false;
        CitroG.state.members.push(statusText);
        var songName = (PlayState.SONG != null) ? PlayState.SONG.songNameLower : "tutorial";
        tasks.push(function(label) warmSound(Paths.inst(songName), "Inst"));
        if (PlayState.SONG != null && PlayState.SONG.needsVoices)
            tasks.push(function(label) warmSound(Paths.voices(songName), "Voices"));
        tasks.push(function(label) warmSound(Paths.music('gameOver'), "gameOver"));
        tasks.push(function(label) warmSound(Paths.music('gameOverEnd'), "gameOverEnd"));
        tasks.push(function(label) warmSound(Paths.sound('fnf_loss_sfx'), "death"));
        tasks.push(function(label) warmT3X(Paths.image('stageback')));
        tasks.push(function(label) warmT3X(Paths.image('stagefront')));
        tasks.push(function(label) warmCEA(Paths.cea('NOTE_assets')));
        tasks.push(function(label) warmCEA(Paths.cea('noteSplashes')));
        // Note skins used by events are tucked into the loading screen so the
        // event itself doesn't have to read the CEA/T3X mid-song.
        if (PlayState.SONG != null && PlayState.SONG.events != null) {
            var seenSkins:Map<String, Bool> = new Map();
            for (ev in PlayState.SONG.events) {
                var evName:String = Std.string(ev[2]);
                if (evName != 'noteskinchangeDad' && evName != 'noteskinchangeBF') continue;
                var skin:String = PlayState.resolveNoteSkin(ev.length > 3 ? Std.string(ev[3]) : '');
                if (skin == null || seenSkins.exists(skin)) continue;
                seenSkins.set(skin, true);
                addSkinTask(skin);
            }
        }
        tasks.push(function(label) warmCEA(Paths.cea('characters/BOYFRIEND_DEAD')));
        if (PlayState.SONG != null) {
            tasks.push(function(label) warmCharacter(PlayState.SONG.player1));
            tasks.push(function(label) warmCharacter(PlayState.SONG.player2));
            tasks.push(function(label) warmCharacter(PlayState.SONG.gfVersion));
        }

        super.create();
    }

    function warmSound(path:String, label:String):Void {
        if (!FileSystem.exists(path)) return;
        try { 
            // Create the CitroSound object but do NOT call load() here:
            // SDL_mixer.loadMUS/loadWAV is synchronous and can block for
            // seconds on large OGG/MP3 files, freezing the loading screen.
            // The sound decodes lazily on first play instead.
            var s = new CitroSound(path);
        } catch (e:Dynamic) { trace("Audio fail: " + label); }
    }

    function warmT3X(path:String):Void {
        if (!FileSystem.exists(path)) return;
        try { 
            var sp = new CitroSprite(); 
            sp.loadGraphic(path);
        } catch (e:Dynamic) {}
    }

    function warmCEA(path:String):Void {
        if (!FileSystem.exists(path)) return;
        try {
            var content = sys.io.File.getContent(path);
            if (content != null) {
                var lines = content.split("\n");
                if (lines.length > 0) {
                    var parts = lines[0].split("?");
                    if (parts.length > 0) {
                        var t3xName = parts[0];
                        var dir = path.substr(0, path.lastIndexOf("/"));
                        var fullT3xPath = dir + "/" + t3xName;
                        if (FileSystem.exists(fullT3xPath)) {
                            var sp = new CitroSprite();
                            sp.loadGraphic(fullT3xPath);
                        }
                    }
                }
            }
        } catch (e:Dynamic) {}
    }

    function addSkinTask(skin:String):Void {
        tasks.push(function(label) warmCEA(Paths.cea(skin)));
    }

    /** Warms the CEA/T3X of a character JSON's image so it can't fail mid-song. */
    function warmCharacter(name:String):Void {
        if (name == null) return;
        var p:String = Paths.resolve('characters/' + name + '.json');
        if (p == null) return;
        var data:Dynamic = JsonUtil.loadJson(p);
        if (data == null) return;
        var image:Dynamic = JsonUtil.getFieldTrimmed(data, "image");
        if (image != null) warmCEA(Paths.cea(Std.string(image)));
    }

    override public function update(delta:Int):Void {
        var elapsed:Float = delta / 1000.0;
        elapsedTotal += elapsed;

        if (taskIndex < tasks.length) {
            var label = 'task ' + taskIndex + ' / ' + tasks.length;
            try {
                tasks[taskIndex](label);
                statusText.text = "Loading... " + Std.int(progress * 100) + "% - " + label;
            } catch (e:Dynamic) {
                trace("preload error: " + e);
                statusText.text = "Loading... " + Std.int(progress * 100) + "% - " + label + " (failed)";
            }
            taskIndex++;
            progress = taskIndex / tasks.length;
        } else if (elapsedTotal >= MIN_TIME && !finished) {
            finished = true;
            onLoad();
            return;
        }

        loadBar.scale.x += (progress - loadBar.scale.x) * (elapsed * 12.0);
        if (loadBar.scale.x < 0.001) loadBar.scale.x = 0.001;

        if (controls.ACCEPT && taskIndex >= tasks.length) { 
            finished = true; 
            onLoad(); 
            return; 
        }

        super.update(delta);
    }

    function onLoad():Void {
        CitroG.switchStateKeepCache(target);
    }

    public static function loadAndSwitchState(target:CitroState):Void {
        CitroG.switchState(new LoadingState(target));
    }
}