package citro.backend;

import g2x.G2;

/**
 * Wii U cache wrapper. Textures are owned by G2X (G2.caches); this keeps the
 * 3DS API (custom cache map + meta) alive for game code.
 */
class CitroCache {
	public var cache:Map<String, Dynamic> = new Map();
	public var meta:Map<String, Dynamic> = new Map();

	public function new() {}

	public function exists(path:String):Bool {
		return cache.exists(path) || G2.caches.exists(path) || meta.exists(path);
	}

	public function get(path:String):Dynamic {
		if (cache.exists(path)) return cache.get(path);
		return G2.caches.get(path);
	}

	public function set(path:String, ptr:Dynamic):Void {
		if (ptr != null) cache.set(path, ptr);
	}

	public function getMeta(path:String):Null<Int> {
		final v = meta.get(path);
		if (v != null) return cast v;
		final g = G2.caches.getMeta(path);
		return g != null ? cast g : null;
	}

	public function setMeta(path:String, value:Int):Void {
		meta.set(path, value);
		G2.caches.setMeta(path, value);
	}

	public function remove(path:String):Void {
		cache.remove(path);
		meta.remove(path);
		G2.caches.remove(path);
	}

	public function keyValueIterator() {
		return cache.keyValueIterator();
	}

	public function clear():Void {
		// Keep textures loaded (G2.caches.clear keeps them alive too).
		cache.clear();
		meta.clear();
		G2.caches.clear();
	}
}
