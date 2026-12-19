package editors;

import citro.CitroG;
import citro.object.CitroAnimate;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

using StringTools;

/**
 * Previewer/editor for the CEA-based note assets.
 * mode 0 = noteskin (NOTE_assets), mode 1 = note splash (noteSplashes).
 */
class AssetEditorState extends MusicBeatState {
    static inline var ROWS:Int = 10;

    var mode:Int;
    var title:String;
    var asset:String;
    var anim:CitroAnimate;
    var names:Array<String> = [];
    var cur:Int = 0;
    var top:Int = 0;
    var previewScale:Float = 1.0;
    var rows:Array<CitroText> = [];
    var titleText:CitroText;
    var statusText:CitroText;

    public function new(mode:Int) {
        super();
        this.mode = mode;
        this.title = mode == 0 ? 'NOTESKIN EDITOR' : 'NOTE SPLASH EDITOR';
        this.asset = mode == 0 ? 'NOTE_assets' : 'noteSplashes';
    }

    function label(x:Float, y:Float, t:String, scale:Float, bottomScreen:Bool):CitroText {
        final label:CitroText = new CitroText(x, y, t);
        label.alignment = LEFT;
        label.scale.set(scale, scale);
        label.bottom = bottomScreen;
        add(label);
        return label;
    }

    override public function create():Void {
        super.create();

        final bg:CitroSprite = new CitroSprite(0, 0);
        bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF16161E);
        bg.bottom = false;
        add(bg);

        titleText = label(10, 8, title, 0.5, false);
        statusText = label(10, 220, '', 0.35, false);

        anim = new CitroAnimate(Paths.cea(asset));
        anim.scale.set(1.2, 1.2);
        anim.bottom = false;
        anim.x = 140;
        anim.y = 90;
        add(anim);

        collectNames();
        for (i in 0...ROWS) rows.push(label(10, 20 + i * 20, '', 0.36, true));
        label(10, 210, 'UP/DOWN select   A replay   L/R scale   B back', 0.3, true);

        playCurrent();
        refresh();
    }

    function collectNames():Void {
        final seen:Map<String, Bool> = new Map();
        for (key in anim.frames.keys()) {
            var name:String = key;
            final dash:Int = name.lastIndexOf('-');
            if (dash > 0) name = name.substr(0, dash);
            if (!seen.exists(name)) {
                seen.set(name, true);
                names.push(name);
            }
        }
        names.sort(function(a, b) return a.toLowerCase() < b.toLowerCase() ? -1 : 1);
    }

    function playCurrent():Void {
        if (names.length == 0) return;
        anim.play(names[cur]);
        statusText.text = names[cur] + '  (x' + Std.int(previewScale * 100) / 100 + ')';
    }

    function refresh():Void {
        if (cur < top) top = cur;
        if (cur >= top + ROWS) top = cur - ROWS + 1;
        for (i in 0...ROWS) {
            final idx:Int = top + i;
            if (idx < names.length) {
                rows[i].text = (idx == cur ? '> ' : '  ') + names[idx];
                rows[i].alpha = idx == cur ? 1.0 : 0.55;
            } else {
                rows[i].text = '';
            }
        }
    }

    override public function update(delta:Int):Void {
        super.update(delta);
        if (CitroG.substate != null) return;

        if (HID.keyPressed(HIDKey.B)) {
            CitroG.switchState(new EditorMenuState());
            return;
        }
        if (names.length == 0) return;

        if (HID.keyPressed(HIDKey.UP)) {
            cur = (cur + names.length - 1) % names.length;
            playCurrent();
            refresh();
        }
        if (HID.keyPressed(HIDKey.DOWN)) {
            cur = (cur + 1) % names.length;
            playCurrent();
            refresh();
        }
        if (HID.keyPressed(HIDKey.A)) playCurrent();
        if (HID.keyPressed(HIDKey.L)) {
            previewScale = Math.max(0.2, previewScale - 0.1);
            anim.scale.set(1.2 * previewScale, 1.2 * previewScale);
            statusText.text = names[cur] + '  (x' + Std.int(previewScale * 100) / 100 + ')';
        }
        if (HID.keyPressed(HIDKey.R)) {
            previewScale = Math.min(4.0, previewScale + 0.1);
            anim.scale.set(1.2 * previewScale, 1.2 * previewScale);
            statusText.text = names[cur] + '  (x' + Std.int(previewScale * 100) / 100 + ')';
        }
    }
}
