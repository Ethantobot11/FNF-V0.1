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
    
    static var ceaCache:Map<String, {atlasPath:String, frames:Map<String, CitroFrame>, frameOrder:Array<String>, first:String, scale:Float}> = new Map();

    /** Drops cached CEA frame data (used when leaving a song). */
    public static function clearCache():Void {
        ceaCache = new Map();
    }
    
    public static var NEG_SCALE_DRAWS_LEFT:Bool = false;
    
    public var flipX:Bool = false;
    
    public var atlasScale:Float = 1;
    
    public var drawOffX:Float = 0;
    public var drawOffY:Float = 0;
    var curFrames:Array<CitroFrame> = [];
    var timeLeft:Float = 0;
    public var frames:Map<String, CitroFrame>;
    /** Atlas frame keys in file order, so index-based animations also work for CEA atlases. */
    public var frameOrder:Array<String> = [];
    public var atlasSprite:CitroSprite = null;
    var atlasPath:String = "";

    public var framerate:Float = 24;
    public var frame:Int = 0;
    public var curAnim:String = "";
    public var finished:Bool = false;
    public var looped:Bool = false;
    public var antialiasing = false;
    /** Sliced glitch rendering: 0 = off, otherwise number of horizontal bands. */
    public var sliceCount:Int = 0;
    public var sliceHeight:Float = 20;
    public var sliceJitter:Float = 5;
    public var sliceInvert:Bool = false;
    var sliceClock:Float = 0;
    public var animations:Map<String, Array<Int>>;
    /** Animations that reference atlas frames by name instead of the t3x "frame-N" convention. */
    public var animFrameNames:Map<String, Array<String>> = new Map();
    static var warnedAnims:Map<String, Bool> = new Map();
    /** When >= 0 the animation is pinned to this frame (used for sustain holds). */
    public var freezeAtFrame:Int = -1;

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
        animFrameNames = new Map();
        frameOrder = [];
        curFrames = [];
        curAnim = "";
        finished = true;
        atlasPath = "";

        final cached = ceaCache.get(ceaFile);
        if (cached != null) {
            atlasSprite = new CitroSprite();
            if (!atlasSprite.loadGraphic(cached.atlasPath)) {
                trace('[CitroAnimate] Failed to load atlas: ' + cached.atlasPath);
                atlasSprite.destroy();
                atlasSprite = null;
                return;
            }
            atlasPath = cached.atlasPath;
            frames = cached.frames;
            frameOrder = cached.frameOrder;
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
                            trace('[CitroAnimate] Failed to load atlas: ' + atlasPath);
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
                    frameOrder.push(fullKey);
                }
                if (atlasPath != "") ceaCache.set(ceaFile, {atlasPath: atlasPath, frames: frames, frameOrder: frameOrder, first: firstAnimFound, scale: atlasScale});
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

    public function addAnimByName(name:String, frameNames:Array<String>):Void {
        animFrameNames.set(name, frameNames);
    }

    public function getDrawLeft():Float {
        if (curFrames.length == 0 || frame < 0 || frame >= curFrames.length) return x;
        return x - curFrames[frame].offsetX * Math.abs(scale.x) - drawOffX;
    }

    public function freezeFrame(index:Int):Void {
        freezeAtFrame = index;
        if (curFrames.length > 0) {
            frame = index >= 0 && index < curFrames.length ? index : curFrames.length - 1;
        }
    }

    public function play(animation:String, ?force:Bool = false):Bool {
        if (isDestroyed || atlasSprite == null) return false;
        if (!force && animation == curAnim && curFrames.length > 0 && !finished) return true;

        
        var list:Array<CitroFrame> = [];
        if (animFrameNames.exists(animation)) {
            for (frameName in animFrameNames[animation]) {
                var frm = frames.get(frameName);
                if (frm != null) list.push(frm);
            }
        } else if (animations.exists(animation)) {
            for (index in animations[animation]) {
                var frm = frames.get('frame-$index');
                if (frm == null && index >= 0 && index < frameOrder.length) frm = frames.get(frameOrder[index]);
                if (frm != null) list.push(frm);
            }
        } else {
            var n:Int = 0;
            while (frames.exists('$animation-$n')) {
                list.push(frames.get('$animation-$n'));
                n++;
            }
        }

        if (list.length == 0) {
            if (!warnedAnims.exists(animation)) {
                warnedAnims.set(animation, true);
                trace("WARNING: Animation '" + animation + "' not found!");
            }
            return false;
        }

        curFrames = list;
        curAnim = animation;
        freezeAtFrame = -1;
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

        if (freezeAtFrame >= 0) {
            frame = freezeAtFrame < curFrames.length ? freezeAtFrame : curFrames.length - 1;
        } else if ((timeLeft -= CitroG.deltaTime) < 1) {
            timeLeft = 1000 / framerate;
            frame++;
            if (frame >= curFrames.length) {
                if (looped) {
                    frame = 0;
                } else {
                    finished = true;
                    frame = curFrames.length - 1;
                }
            }
        }

        final frm = (frame >= 0 && frame < curFrames.length) ? curFrames[frame] : null;
        if (frm == null) return false;

        sliceClock += CitroG.deltaTime / 1000.0;

        width = frm.frameWidth;
        height = frm.frameHeight;
        final sx:Float = Math.abs(scale.x);
        final sy:Float = Math.abs(scale.y);

        var baseX:Float;
        if (flipX) {
            final right:Float = (x - drawOffX) + (frm.frameWidth + frm.offsetX) * sx;
            baseX = NEG_SCALE_DRAWS_LEFT ? right : right - frm.srcWidth * sx;
        } else {
            baseX = x - frm.offsetX * sx - drawOffX;
        }
        final baseY:Float = y - frm.offsetY * sy - drawOffY;

        atlasSprite.flipX = flipX;
        atlasSprite.scale.x = scale.x;
        atlasSprite.scale.y = scale.y;
        atlasSprite.alpha = alpha;
        atlasSprite.angle = angle;

        if (sliceCount > 0 && sliceHeight > 0) {
            // Draw the frame as offset horizontal bands. Bands are relative to
            // the frame's own source rect, so they can never hide the sprite.
            var drawn:Bool = false;
            for (s in 0...sliceCount) {
                var top:Float = frm.srcY + s * sliceHeight;
                if (top >= frm.srcY + frm.srcHeight) break;
                var bandH:Float = Math.min(sliceHeight, frm.srcY + frm.srcHeight - top);
                if (bandH <= 0) continue;

                var seed:Float = sliceClock * 13.0 + s * 7.3;
                var offX:Float = Math.sin(seed * 9.1) * sliceJitter + Math.sin(seed * 3.7) * sliceJitter * 0.5;
                if (Math.sin(seed * 17.0) > 0.85) offX += Math.sin(seed * 53.0) * sliceJitter * 2;

                atlasSprite.x = baseX + offX;
                atlasSprite.y = baseY + (top - frm.srcY) * sy;

                if (sliceInvert && ((s + Std.int(sliceClock * 8)) % 3) == 0) {
                    atlasSprite.tintMode = 6;
                    atlasSprite.color = cast 0xFF000000;
                    atlasSprite.tintStrength = 1;
                } else {
                    atlasSprite.tintMode = tintMode;
                    atlasSprite.color = color;
                    atlasSprite.tintStrength = tintStrength;
                }
                atlasSprite.setSourceRect(frm.srcX, top, frm.srcWidth, bandH);
                if (atlasSprite.update()) drawn = true;
            }
            return drawn;
        }

        atlasSprite.x = baseX;
        atlasSprite.y = baseY;
        atlasSprite.color = color;
        atlasSprite.tintStrength = tintStrength;
        atlasSprite.tintMode = tintMode;
        atlasSprite.setSourceRect(frm.srcX, frm.srcY, frm.srcWidth, frm.srcHeight);
        return atlasSprite.update();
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
