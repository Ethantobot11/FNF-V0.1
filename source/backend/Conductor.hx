package backend;

import backend.Song;

typedef BPMChangeEvent = {
	var stepTime:Int;
	var songTime:Float;
	var bpm:Float;
	@:optional var stepCrochet:Float;
}

class Conductor {
	public static var bpm:Float = 100;
	public static var crochet:Float = (60 / bpm) * 1000;
	public static var stepCrochet:Float = crochet / 4;
	public static var songPosition:Float = 0;
	public static var offset:Float = 0;
	public static var bpmChangeMap:Array<BPMChangeEvent> = [];

	public static function mapBPMChanges(song:Song):Void {
		bpmChangeMap = [];
		if (song == null) return;
		var curBPM:Float = song.bpm;
		var totalSteps:Int = 0;
		var totalPos:Float = 0;
		for (i in 0...song.notes.length) {
			var sec = song.notes[i];
			if (sec != null && sec.changeBPM && sec.bpm != curBPM) {
				curBPM = sec.bpm;
				bpmChangeMap.push({
					stepTime: totalSteps,
					songTime: totalPos,
					bpm: curBPM,
					stepCrochet: calculateCrochet(curBPM) / 4
				});
			}
			var beats:Float = (sec != null && sec.sectionBeats > 0) ? sec.sectionBeats : 4.0;
			var deltaSteps:Int = Math.round(beats * 4);
			totalSteps += deltaSteps;
			totalPos += ((60 / curBPM) * 1000 / 4) * deltaSteps;
		}
	}

	public static function getBPMFromSeconds(time:Float):BPMChangeEvent {
		var last:BPMChangeEvent = {stepTime: 0, songTime: 0, bpm: bpm, stepCrochet: stepCrochet};
		for (e in bpmChangeMap) {
			if (time >= e.songTime) last = e;
		}
		return last;
	}

	public static function getStep(time:Float):Float {
		var last:BPMChangeEvent = getBPMFromSeconds(time);
		var sc:Float = last.stepCrochet != null && last.stepCrochet > 0 ? last.stepCrochet : stepCrochet;
		return last.stepTime + (time - last.songTime) / sc;
	}

	public static function getBeat(time:Float):Float {
		return getStep(time) / 4;
	}

	public static function changeBPM(newBpm:Float):Void {
		if (newBpm <= 0) return;
		bpm = newBpm;
		crochet = calculateCrochet(bpm);
		stepCrochet = crochet / 4;
	}

	public static inline function calculateCrochet(bpm:Float):Float {
		return (60 / bpm) * 1000;
	}
}
