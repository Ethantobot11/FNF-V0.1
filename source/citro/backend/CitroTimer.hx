package citro.backend;

import haxe3ds.OS;

private typedef TimerMetadata = {
	targetTime:Int,
	osTime:Int,
	onComplete:Void->Void,
	loopsLeft:Int,
	ranInState:Bool
}


class CitroTimer {
	static var timers:Array<TimerMetadata> = [];

	
	public static function start(seconds:Float, onComplete:Void->Void, loops:Int = -1) {
		timers.push({
			targetTime: Std.int(seconds * 1000),
			osTime: OS.time.toInt(),
			onComplete: onComplete,
			loopsLeft: loops < 1 ? -1 : Std.int(Math.abs(loops)),
			ranInState: CitroG.substate == null
		});
	}

	
	public static function update() {
		if (timers.length == 0) {
			return;
		}

		final osTime:Int = OS.time.toInt();
		for (timer in timers) {
			if (timer.ranInState == (CitroG.substate != null)) {
				continue;
			}

			if (osTime >= timer.osTime + timer.targetTime) {
				timer.onComplete();
				timer.osTime += timer.targetTime;

				if (timer.loopsLeft != -1) {
					if (timer.loopsLeft < 1) {
						timers.remove(timer);
						continue;
					}

					timer.loopsLeft--;
				}
			}
		}
	}

	
	public static function reset() {
		timers = [];
	}
}