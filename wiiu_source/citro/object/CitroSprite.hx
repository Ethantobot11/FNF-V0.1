package citro.object;

import cpp.Pointer;
import sdl.SDL;
import sdl.SDL_Texture;
import sdl.SDLUtil;
import g2x.G2;
import citro.CitroG;
import citro.backend.CitroColor;

/**
 * Wii U sprite backed by SDL2 textures (PNG/JPG) through G2X-WiiU.
 */
class CitroSprite extends CitroObject {
	public var srcX:Float = 0;
	public var srcY:Float = 0;
	public var srcWidth:Float = 0;
	public var srcHeight:Float = 0;
	public var useSrcRect:Bool = false;
	public var frame(default, set):Int = 0;
	public var totalFrames(default, null):Int = 0;
	public var antialiasing = false;
	public var sheetWidth:Float = 0;
	public var sheetHeight:Float = 0;
	public var flipX:Bool = false;
	public var flipY:Bool = false;

	var graphicPath:String = null;
	var loadFailed:Bool = false;
	var frameWidth:Float = 0;
	var frameHeight:Float = 0;

	public function new(x:Float = 0, y:Float = 0) {
		super();
		this.x = x;
		this.y = y;
	}

	inline public function makeGraphic(Width:Float, Height:Float, Col:CitroColor = 0xFFFFFFFF):CitroSprite {
		width = Width;
		height = Height;
		color = Col;
		graphicPath = null;
		return this;
	}

	public function setSourceRect(x:Float, y:Float, w:Float, h:Float):Bool {
		srcX = x;
		srcY = y;
		srcWidth = w;
		srcHeight = h;
		useSrcRect = true;
		width = w;
		height = h;
		return true;
	}

	public function loadGraphic(file:String, ?frameWidthIn:Float = 0, ?frameHeightIn:Float = 0):Bool {
		final path = G2.resolveAsset(file);
		final tex = G2.caches.getTexture(path, false);
		if (tex == null) {
			trace("ERROR: Sprite load failed: " + file + " (resolved: " + path + ")");
			graphicPath = null;
			loadFailed = true;
			return false;
		}
		graphicPath = path;
		loadFailed = false;
		SDLUtil.queryTexture(tex);
		sheetWidth = SDLUtil.textureWidth();
		sheetHeight = SDLUtil.textureHeight();
		useSrcRect = false;
		srcX = 0; srcY = 0; srcWidth = 0; srcHeight = 0;
		frameWidth = frameWidthIn;
		frameHeight = frameHeightIn;

		if (frameWidthIn > 0 && frameHeightIn > 0) {
			width = frameWidthIn;
			height = frameHeightIn;
			final framesPerRow = Std.int(sheetWidth / frameWidthIn);
			final framesPerCol = Std.int(sheetHeight / frameHeightIn);
			totalFrames = framesPerRow * framesPerCol;
			G2.caches.setMeta(path + "_frames", totalFrames);
		} else {
			width = sheetWidth;
			height = sheetHeight;
			totalFrames = 1;
		}
		frame = 0;
		return true;
	}

	public function setFrame(frameIndex:Int):Void {
		if (frameIndex < 0 || frameIndex >= totalFrames) return;
		frame = frameIndex;
	}

	function set_frame(value:Int):Int {
		return value;
	}

	public function loadGraphicFromSprite(Sprite:CitroSprite):Bool {
		if (Sprite == null) return false;
		graphicPath = Sprite.graphicPath;
		width = Sprite.width;
		height = Sprite.height;
		sheetWidth = Sprite.sheetWidth;
		sheetHeight = Sprite.sheetHeight;
		frameWidth = Sprite.frameWidth;
		frameHeight = Sprite.frameHeight;
		frame = Sprite.frame;
		totalFrames = Sprite.totalFrames;
		srcX = Sprite.srcX;
		srcY = Sprite.srcY;
		srcWidth = Sprite.srcWidth;
		srcHeight = Sprite.srcHeight;
		useSrcRect = Sprite.useSrcRect;
		flipX = Sprite.flipX;
		flipY = Sprite.flipY;
		return true;
	}

	public function drawRaw(drawX:Float, drawY:Float):Void {
		if (isDestroyed || !visible || alpha <= 0 || scale == null) return;
		final sx = Math.abs(scale.x);
		final sy = Math.abs(scale.y);
		final dw = width * sx;
		final dh = height * sy;
		final col = cast color;
		final a = Std.int(Math.max(0, Math.min(1, alpha * (((col >> 24) & 0xFF) / 255.0))) * 255);

		final tex:Pointer<SDL_Texture> = graphicPath != null ? G2.caches.getTexture(graphicPath, G2.onBottom()) : null;
		if (tex == null) {
			// Texture missing or failed to load: draw a magenta error square
			// so the problem is visible instead of a blank white square.
			G2.drawRect(drawX, drawY, dw, dh, loadFailed ? 0xFFFF00FF : cast color, alpha, angle);
			return;
		}

		SDL.setTextureColorMod(tex, (col >> 16) & 0xFF, (col >> 8) & 0xFF, col & 0xFF);
		SDL.setTextureAlphaMod(tex, a);

		var rx:Float = 0;
		var ry:Float = 0;
		var rw:Float = sheetWidth;
		var rh:Float = sheetHeight;
		if (useSrcRect) {
			rx = srcX; ry = srcY; rw = srcWidth; rh = srcHeight;
		} else if (frameWidth > 0 && frameHeight > 0 && totalFrames > 1) {
			final cols = Std.int(sheetWidth / frameWidth);
			final f = frame < 0 ? 0 : (frame >= totalFrames ? totalFrames - 1 : frame);
			rx = (f % cols) * frameWidth;
			ry = Std.int(f / cols) * frameHeight;
			rw = frameWidth;
			rh = frameHeight;
		}
		final flip = (flipX ? 1 : 0) | (flipY ? 2 : 0);
		G2.drawTexturePart(tex, Std.int(rx), Std.int(ry), Std.int(rw), Std.int(rh),
			drawX, drawY, dw, dh, angle, flip);
	}

	override function update():Bool {
		if (isDestroyed || !visible || alpha <= 0) return false;
		if (scale == null) return false;
		super.update();
		drawRaw(x, y);
		return true;
	}

	override function destroy() {
		graphicPath = null;
		loadFailed = false;
		super.destroy();
	}
}
