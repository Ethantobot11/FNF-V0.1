package backend;

import backend.JsonUtil;
import objects.Section.SwagSection;

class Song {
    public var bpm:Float;
    public var notes:Array<SwagSection>;
    public var player1:String;
    public var player2:String;
    public var gfVersion:String;
    public var stage:String;
    public var arrowSkin:String;
    public var needsVoices:Bool;
    
    public var events:Array<Dynamic>;
    
    public var songNameLower:String;

    public function new(bpm:Float, notes:Array<SwagSection>, p1:String, p2:String, gf:String, stg:String, skin:String, needsVocals:Bool, evts:Array<Dynamic>, lowerName:String) {
        this.bpm = bpm;
        this.notes = notes;
        this.player1 = p1;
        this.player2 = p2;
        this.gfVersion = gf;
        this.stage = stg;
        this.arrowSkin = skin;
        this.needsVoices = needsVocals;
        this.events = evts != null ? evts : [];
        this.songNameLower = lowerName;
    }

    static inline function str(v:Dynamic):String {
        return v == null ? "" : Std.string(v);
    }

    
    public static function stripDifficulty(name:String):String {
        for (suffix in ["-easy", "-hard"]) {
            if (name.length > suffix.length && StringTools.endsWith(name, suffix)) return name.substr(0, name.length - suffix.length);
        }
        return name;
    }

    
    public static function loadFromJson(jsonInput:String, ?folder:String):Song {
        var chartName = Paths.formatSong(jsonInput);
        var folderName = stripDifficulty(Paths.formatSong(folder != null ? folder : jsonInput));

        
        var chartKey = Paths.chartKey(folderName, chartName);
        if (!Paths.exists(chartKey)) chartKey = Paths.chartKey(folderName, folderName);
        var data = JsonUtil.loadJson(Paths.getPath(chartKey));
        
        var bpm:Float = 150;
        var notes:Array<SwagSection> = [];
        var p1:String = "bf", p2:String = "dad", gf:String = "gf", stg:String = "stage", skin:String = "";
        var needsVocals:Bool = true;
        var evts:Array<Dynamic> = [];
        var fileEvts:Array<Dynamic> = [];

        if (data != null) {
            var songData = JsonUtil.getFieldTrimmed(data, "song");
            if (songData != null) {
                var rawBpm = JsonUtil.getFieldTrimmed(songData, "bpm");
                if (rawBpm != null) bpm = Std.parseFloat(Std.string(rawBpm));
                
                var rawNeedsVoices = JsonUtil.getFieldTrimmed(songData, "needsVoices");
                if (rawNeedsVoices != null) needsVocals = (rawNeedsVoices == true);

                var rawNotes = JsonUtil.getFieldTrimmed(songData, "notes");
                if (rawNotes != null) {
                    var notesArray:Array<Dynamic> = cast rawNotes;
                    for (sec in notesArray) {
                        var mustHit = JsonUtil.getFieldTrimmed(sec, "mustHitSection");
                        var secNotes = JsonUtil.getFieldTrimmed(sec, "sectionNotes");
                        var secBeats = JsonUtil.getFieldTrimmed(sec, "sectionBeats");
                        var gfSec = JsonUtil.getFieldTrimmed(sec, "gfSection");
                        var secBpm = JsonUtil.getFieldTrimmed(sec, "bpm");
                        var changeBpm = JsonUtil.getFieldTrimmed(sec, "changeBPM");
                        var altAnim = JsonUtil.getFieldTrimmed(sec, "altAnim");

                        
                        if (secNotes != null) {
                            var oldNotes:Array<Dynamic> = cast secNotes;
                            for (n in oldNotes) {
                                if (n != null && n.length >= 3 && n[1] == -1) evts.push([n[0], -1, str(n[2]), str(n.length > 3 ? n[3] : null), str(n.length > 4 ? n[4] : null)]);
                            }
                        }
                        
                        notes.push({ 
                            sectionNotes: secNotes != null ? cast secNotes : [], 
                            mustHitSection: mustHit == true,
                            sectionBeats: secBeats != null ? Std.parseFloat(Std.string(secBeats)) : 4.0,
                            typeOfSection: 0,
                            gfSection: gfSec == true,
                            bpm: secBpm != null ? Std.parseFloat(Std.string(secBpm)) : bpm,
                            changeBPM: changeBpm == true,
                            altAnim: altAnim == true
                        });
                    }
                }
                
                var rawP1 = JsonUtil.getFieldTrimmed(songData, "player1"); if (rawP1 != null) p1 = Std.string(rawP1);
                var rawP2 = JsonUtil.getFieldTrimmed(songData, "player2"); if (rawP2 != null) p2 = Std.string(rawP2);
                var rawGf = JsonUtil.getFieldTrimmed(songData, "gfVersion"); if (rawGf != null) gf = Std.string(rawGf);
                var rawStg = JsonUtil.getFieldTrimmed(songData, "stage"); if (rawStg != null) stg = Std.string(rawStg);
                var rawSkin = JsonUtil.getFieldTrimmed(songData, "arrowSkin"); if (rawSkin != null) skin = Std.string(rawSkin);

                
                var rawEvts = JsonUtil.getFieldTrimmed(songData, "events");
                if (rawEvts != null) addPsychEvents(evts, cast rawEvts);
            }
        }

        
        var eventsKey = Paths.chartKey(folderName, 'events');
        if (Paths.exists(eventsKey)) {
            var eventsData = JsonUtil.loadJson(Paths.getPath(eventsKey));
            var eSongData = eventsData != null ? JsonUtil.getFieldTrimmed(eventsData, "song") : null;
            if (eSongData != null) {
                var rawEvents = JsonUtil.getFieldTrimmed(eSongData, "notes");
                if (rawEvents != null) {
                    var eventsArray:Array<Dynamic> = cast rawEvents;
                    for (sec in eventsArray) {
                        var secNotes = JsonUtil.getFieldTrimmed(sec, "sectionNotes");
                        if (secNotes != null) {
                            var secNotesArray:Array<Dynamic> = cast secNotes;
                            for (n in secNotesArray) {
                                if (n[1] == -1) {
                                    fileEvts.push(n);
                                }
                            }
                        }
                    }
                }
                var rawEvts2 = JsonUtil.getFieldTrimmed(eSongData, "events");
                if (rawEvts2 != null) addPsychEvents(fileEvts, cast rawEvts2);
            }
        }

        // Charts often embed a copy of the same events that events.json has,
        // and this used to run every event twice (which made character
        // changes flip back and forth). Merge them instead: events.json is
        // appended last, so its copy wins when both define the same event.
        for (ev in fileEvts) evts.push(ev);
        evts = dedupeEvents(evts);

        return new Song(bpm, notes, p1, p2, gf, stg, skin, needsVocals, evts, folderName);
    }

    static function eventKey(ev:Array<Dynamic>):String {
        var t:Float = Std.parseFloat(Std.string(ev[0]));
        if (Math.isNaN(t)) t = 0;
        t = Math.round(t * 100) / 100;
        return t + '|' + Std.string(ev[2]) + '|' + Std.string(ev[3]);
    }

    /** Removes duplicate events (same time/name/slot), keeping the last one. */
    static function dedupeEvents(list:Array<Dynamic>):Array<Dynamic> {
        var out:Array<Dynamic> = [];
        var index:Map<String, Int> = new Map();
        for (ev in list) {
            if (ev == null) continue;
            var key:String = eventKey(ev);
            var i:Null<Int> = index.get(key);
            if (i != null) {
                out[i] = ev;
            } else {
                index.set(key, out.length);
                out.push(ev);
            }
        }
        return out;
    }

    static function addPsychEvents(out:Array<Dynamic>, list:Array<Dynamic>):Void {
        for (ev in list) {
            if (ev == null || ev.length < 2 || !Std.isOfType(ev[1], Array)) continue;
            var time:Float = Std.parseFloat(Std.string(ev[0]));
            var sub:Array<Dynamic> = cast ev[1];
            for (e in sub) {
                if (e == null || e.length < 1) continue;
                out.push([time, -1, str(e[0]), str(e.length > 1 ? e[1] : null), str(e.length > 2 ? e[2] : null)]);
            }
        }
    }
}
