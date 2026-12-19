package haxe3ds.types;

#if (!wiiu || !cafe)


class Event<Args> {
	private var listeners:Array<Args->Void> = [];

	
	public function new(defFn:Void->Void = null) {
		if (defFn != null) {
			defFn();
		}
	}

	
	public function addEvent(listener:Args->Void):Int {
		if (listener == null) {
			return -1;
		}
		return listeners.push(listener);
	}

	
	public function callEvents(argument:Args) {
		for (listener in listeners) {
			listener(argument);
		}
	}

	
	public inline function clear() {
		listeners.splice(0, listeners.length);
		listeners = [];
	}
}

#end