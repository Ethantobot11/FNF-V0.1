package citro.object;

#if (!wiiu || !cafe)

import sys.io.File;
import citro.object.CitroSprite;
import citro.object.CitroObject;
import citro.object.CitroAtlas;
import citro.CitroG;

using StringTools;

typedef CitroFrame = {
    var srcX:Float;
    var srcY:Float;
    var srcWidth:Float;
    var srcHeight:Float;
    var offsetX:Float;
    var offsetY:Float;
    var frameWidth:Float;
    var frameHeight:Float;
}

class CitroAnimate extends CitroObject {
    // Parsed .cea files, shared so each file is read from romfs only once.
    static var ceaCache:Map<String, {atlasPath:String, frames:Map<String, CitroFrame>, first:String, scale:Float}> = new Map();
    /**
     * Where a mirrored (flipX) image is drawn, relative to the x it is given:
     * false = it stays in place and only the texture is mirrored (what the icon placement in PlayState assumes),
     * true  = it extends to the LEFT of x (plain negative-width vertex math).
     * If flipped characters appear shifted by their own width, flip this value.
     */
    public static var NEG_SCALE_DRAWS_LEFT:Bool = false;
    // Mirrors the whole animation horizontally (used by Character for flip_x / playable characters, and by BF's icon).
    public var flipX:Bool = false;
    // How much convert_assets.py shrank this atlas.
    public var atlasScale:Float = 1;
    // Extra per-animation offset, in screen pixels.
    public var drawOffX:Float = 0;
    public var drawOffY:Float = 0;
    var curFrames:Array<CitroFrame> = [];
    var timeLeft:Float = 0;
    public var frames:Map<String, CitroFrame>;
    public var atlasSprite:CitroSprite = null;
    var atlasPath:String = "";

    public var framerate:Float = 24;
    public var frame:Int = 0;
    public var curAnim:String = "";
    public var finished:Bool = false;
    public var looped:Bool = false;
    public var antialiasing = false;
    public var animations:Map<String, Array<Int>>;

    public function new(?ceaFile:String, defaultAnim:String = "") {
        super();
        frames = new Map();
        animations = new Map();
        if (ceaFile != null) {
            loadCEA(ceaFile, defaultAnim);
        }
    }

    function loadCEA(ceaFile:String, defaultAnim:String):Void {
        if (atlasSprite != null) { atlasSprite.destroy(); atlasSprite = null; }
        frames = new Map();
        animations = new Map();
        atlasPath = "";

        final cached = ceaCache.get(ceaFile);
        if (cached != null) {
            atlasSprite = new CitroSprite();
            if (!atlasSprite.loadGraphic(cached.atlasPath)) {
                atlasSprite.destroy();
                atlasSprite = null;
                return;
            }
            atlasPath = cached.atlasPath;
            frames = cached.frames;
            atlasScale = cached.scale;
            play(defaultAnim == "" ? cached.first : defaultAnim);
            return;
        }

        try {
            final file:String = File.getContent(ceaFile);
            var dir:String = ceaFile.substr(0, ceaFile.lastIndexOf("/"));
            if (dir == "") dir = ".";

            if (file != "") {
                var firstAnimFound:String = "";
                for (line in file.split("\n")) {
                    line = line.trim();
                    if (line.startsWith("#scale=")) atlasScale = Std.parseFloat(line.substr(7));
                    if (line == "" || line.startsWith("#")) continue; 
                    
                    final row:Array<String> = line.split("?");
                    if (row.length < 10) continue;

                    final atlasFile:String = row[0].trim();
                    final srcX:Float = Std.parseFloat(row[1]);
                    final srcY:Float = Std.parseFloat(row[2]);
                    final srcWidth:Float = Std.parseFloat(row[3]);
                    final srcHeight:Float = Std.parseFloat(row[4]);
                    final offsetX:Float = Std.parseFloat(row[5]);
                    final offsetY:Float = Std.parseFloat(row[6]);
                    final frameWidth:Float = Std.parseFloat(row[7]);
                    final frameHeight:Float = Std.parseFloat(row[8]);
                    final fullKey:String = row[9].trim();

                    if (atlasPath == "") {
                        atlasPath = '$dir/$atlasFile';
                        atlasSprite = new CitroSprite();
                        if (!atlasSprite.loadGraphic(atlasPath)) {
                            atlasSprite.destroy();
                            atlasSprite = null;
                            return; 
                        }
                    }

                    var separatorIndex:Int = fullKey.lastIndexOf("-");
                    if (separatorIndex == -1) separatorIndex = fullKey.lastIndexOf("_");
                    final animName:String = separatorIndex != -1 ? fullKey.substr(0, separatorIndex) : fullKey;
                    if (firstAnimFound == "") firstAnimFound = animName;

                    frames.set(fullKey, {
                        srcX: srcX, srcY: srcY, srcWidth: srcWidth, srcHeight: srcHeight,
                        offsetX: offsetX, offsetY: offsetY, frameWidth: frameWidth, frameHeight: frameHeight
                    });
                }
                if (atlasPath != "") ceaCache.set(ceaFile, {atlasPath: atlasPath, frames: frames, first: firstAnimFound, scale: atlasScale});
                if (defaultAnim == "") defaultAnim = firstAnimFound;
            }
            play(defaultAnim);
        } catch (e:Dynamic) {
            trace("⚠️ CRITICAL: Could not load CEA file: " + ceaFile);
            trace("️ Error: " + e);
            trace("⚠️ Creating a magenta placeholder to prevent crash.");
            
            atlasSprite = new CitroSprite();
            atlasSprite.makeGraphic(32, 32, 0xFFFF00FF);
            frames.set("placeholder-0", { srcX: 0, srcY: 0, srcWidth: 32, srcHeight: 32, offsetX: 0, offsetY: 0, frameWidth: 32, frameHeight: 32 });
            play("placeholder");
        }
    }
    
    /**
     * Load multiple animations from a single T3X atlas (Grid-based)
     * @param t3xPath Path to the T3X file
     * @param frameWidth Width of each frame
     * @param frameHeight Height of each frame
     * @param animDefs Animation definitions: [animName => [frameIndices]]
     */
    public function loadFromT3XWithAnims(t3xPath:String, frameWidth:Float, frameHeight:Float, animDefs:Map<String, Array<Int>>):Void {
        if (atlasSprite != null) { atlasSprite.destroy(); atlasSprite = null; }
        frames = new Map();
        animations = new Map();
        atlasPath = t3xPath;
        
        atlasSprite = new CitroSprite();
        if (!atlasSprite.loadGraphic(t3xPath, frameWidth, frameHeight)) {
            atlasSprite.destroy();
            atlasSprite = null;
            trace("ERROR: Failed to load T3X file: " + t3xPath);
            return;
        }

        var framesPerRow:Int = Std.int(atlasSprite.sheetWidth / frameWidth);
        var framesPerCol:Int = Std.int(atlasSprite.sheetHeight / frameHeight);
        var maxFrames:Int = framesPerRow * framesPerCol;     
        
        for (i in 0...maxFrames) {
            final frameKey:String = 'frame-$i';
            var frameX:Int = i % framesPerRow;
            var frameY:Int = Std.int(i / framesPerRow);
            
            final srcX:Float = frameX * frameWidth;
            final srcY:Float = frameY * frameHeight;
            
            frames.set(frameKey, {
                srcX: srcX,
                srcY: srcY,
                srcWidth: frameWidth,
                srcHeight: frameHeight,
                offsetX: 0,
                offsetY: 0,
                frameWidth: frameWidth,
                frameHeight: frameHeight
            });
        }
        
        for (animName => frameIndices in animDefs) {
            animations.set(animName, frameIndices);
        }
        
        for (animName in animDefs.keys()) {
            play(animName);
            break;
        }
    }

    public function reloadCEA(ceaFile:String, defaultAnim:String):Void {
        if (atlasSprite != null) { atlasSprite.destroy(); atlasSprite = null; }
        frames = new Map();
        animations = new Map();
        atlasPath = "";
        loadCEA(ceaFile, defaultAnim);
    }
    
    public function loadFromAtlas(atlas:CitroAtlas, animPrefix:String, totalFrames:Int):Void {
        if (atlasSprite != null) { atlasSprite.destroy(); atlasSprite = null; }
        frames = new Map();
        animations = new Map();
        atlasPath = atlas.texturePath;
        
        atlasSprite = new CitroSprite();
        if (!atlasSprite.loadGraphic(atlasPath)) {
            atlasSprite.destroy();
            atlasSprite = null;
            return;
        }

        for (i in 0...totalFrames) {
            final frameName = '$animPrefix$i';
            final rect = atlas.getFrame(frameName);
            if (rect != null) {
                frames.set(frameName, {
                    srcX: rect.x, srcY: rect.y, srcWidth: rect.w, srcHeight: rect.h,
                    offsetX: 0, offsetY: 0, frameWidth: rect.w, frameHeight: rect.h
                });
            }
        }
        play(animPrefix);
    }

    public function addAnim(name:String, frames:Array<Int>):Void {
        animations.set(name, frames);
    }

    public function play(animation:String):Bool {
        if (isDestroyed || atlasSprite == null) return false;

        // Resolve the frame list here, so update() builds no strings.
        var list:Array<CitroFrame> = [];
        if (animations.exists(animation)) {
            for (index in animations[animation]) list.push(frames.get('frame-$index'));
        } else {
            var n:Int = 0;
            while (frames.exists('$animation-$n')) {
                list.push(frames.get('$animation-$n'));
                n++;
            }
        }

        if (list.length == 0) {
            trace("WARNING: Animation '" + animation + "' not found!");
            return false;
        }

        curFrames = list;
        curAnim = animation;
        frame = 0;
        timeLeft = 1000 / framerate;
        finished = false;
        if (list[0] != null) {
            width = list[0].frameWidth;
            height = list[0].frameHeight;
        }
        return true;
    }

    override function update():Bool {
        if (isDestroyed || atlasSprite == null) return false;
        if (!visible || alpha <= 0) return false;
        if (scale == null) return false; 
        super.update(); 

        if ((timeLeft -= CitroG.deltaTime) < 1) {
            timeLeft = 1000 / framerate;
            frame++;
            if (frame >= curFrames.length) {
                finished = true;
                frame = looped ? 0 : curFrames.length - 1;
            }
        }

        final frm = (frame >= 0 && frame < curFrames.length) ? curFrames[frame] : null;
        if (frm != null) {
            width = frm.frameWidth;
            height = frm.frameHeight;
            final sx:Float = Math.abs(scale.x);
            final sy:Float = Math.abs(scale.y);
            if (flipX) {
                // Mirror the trimmed frame inside its full frame box, so the character stays where it is.
                final right:Float = (x - drawOffX) + (frm.frameWidth + frm.offsetX) * sx;
                atlasSprite.x = NEG_SCALE_DRAWS_LEFT ? right : right - frm.srcWidth * sx;
            } else {
                // frameX/frameY are subtracted, and follow the sprite's scale.
                atlasSprite.x = x - frm.offsetX * sx - drawOffX;
            }
            atlasSprite.y = y - frm.offsetY * sy - drawOffY;
            atlasSprite.flipX = flipX;
            atlasSprite.scale.x = scale.x;
            atlasSprite.scale.y = scale.y;
            atlasSprite.alpha = alpha;
            atlasSprite.color = color;
            atlasSprite.setSourceRect(frm.srcX, frm.srcY, frm.srcWidth, frm.srcHeight);
            
            return atlasSprite.update();
        }

        return false;
    }

    override function destroy() {
        if (atlasSprite != null) { atlasSprite.destroy(); atlasSprite = null; }
        frames = new Map();
        animations = new Map();
        curFrames = [];
        super.destroy();
    }
}
#end
