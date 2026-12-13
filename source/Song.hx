package;

import JsonUtil;
import Section.SwagSection;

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

    public static function loadFromJson(jsonInput:String, ?folder:String):Song {
        var lowerName = jsonInput.toLowerCase();
        var path = 'romfs:/assets/data/' + lowerName + '/' + lowerName + '.json';
        var data = JsonUtil.loadJson(path);
        
        var bpm:Float = 150;
        var notes:Array<SwagSection> = [];
        var p1:String = "bf", p2:String = "dad", gf:String = "gf", stg:String = "stage", skin:String = "";
        var needsVocals:Bool = true;
        var evts:Array<Dynamic> = [];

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
            }
        }

        var eventsPath = 'romfs:/assets/data/' + lowerName + '/events.json';
        var eventsData = JsonUtil.loadJson(eventsPath);
        if (eventsData != null) {
            var eSongData = JsonUtil.getFieldTrimmed(eventsData, "song");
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
                                    evts.push(n);
                                }
                            }
                        }
                    }
                }
            }
        }

        return new Song(bpm, notes, p1, p2, gf, stg, skin, needsVocals, evts, lowerName);
    }
}