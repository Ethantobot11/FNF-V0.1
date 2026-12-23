package states;

import citro.CitroG;
import citro.object.CitroAnimate;
import citro.object.CitroText;
import citro.object.CitroObject;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import backend.GlitchEffect;

private typedef CharDemo = {
    var parts:Array<CitroAnimate>;
    var baseX:Float;
    var baseY:Float;
    var effect:String;
    var timer:Float;
}

/**
 * Small on-device lab for fixed-function approximations of the .frag effects.
 * Open it from the main menu with L.
 *   LEFT/RIGHT : page
 *   X          : arrows <-> BF character demos
 *   B          : back
 */
class ShaderTestState extends MusicBeatState {
    static inline var COLS:Int = 2;
    static inline var ROWS:Int = 3;
    static inline var CARD_W:Float = 190;
    static inline var CARD_H:Float = 72;

    static var demos:Array<String> = [
        'greyscale', 'invert', 'multiply', 'add',
        'subtract', 'one-minus-add', 'chroma', 'blur',
        'glitch', 'palette', 'alpha-flicker', 'plain'
    ];

    static var bfAnims:Array<String> = [
        'BF idle dance', 'BF NOTE LEFT', 'BF NOTE DOWN', 'BF NOTE UP',
        'BF NOTE RIGHT', 'BF HEY!!', 'BF hit'
    ];

    var page:Int = 0;
    var pageCount:Int = 1;
    var objects:Array<CitroObject> = [];
    var glitchTargets:Array<CitroAnimate> = [];
    var flickerTargets:Array<CitroAnimate> = [];
    var charDemos:Array<CharDemo> = [];
    var characterMode:Bool = false;
    var time:Float = 0;
    var pageText:CitroText;
    var hintText:CitroText;

    override public function create():Void {
        super.create();
        CitroG.sound.stopMusic();

        pageCount = Std.int(Math.ceil(demos.length / (COLS * ROWS)));
        if (pageCount < 1) pageCount = 1;
        pageText = new CitroText(0, 8, '');
        pageText.bottom = true;
        pageText.alignment = CENTER;
        pageText.scale.set(0.6, 0.6);
        pageText.loadFont(Paths.font('vcr.bcfnt'));
        add(pageText);

        hintText = new CitroText(0, 30, 'LEFT/RIGHT page   X arrows/characters   B back');
        hintText.bottom = true;
        hintText.alignment = CENTER;
        hintText.scale.set(0.45, 0.45);
        hintText.loadFont(Paths.font('vcr.bcfnt'));
        add(hintText);

        buildPage();
    }

    function track<T:CitroObject>(o:T):T {
        add(o);
        objects.push(o);
        return o;
    }

    function clearPage():Void {
        for (o in objects) {
            remove(o);
            o.destroy();
        }
        objects = [];
        glitchTargets = [];
        flickerTargets = [];
        charDemos = [];
    }

    function label(x:Float, y:Float, text:String):Void {
        var t:CitroText = new CitroText(x, y, text);
        t.scale.set(0.35, 0.35);
        t.loadFont(Paths.font('vcr.bcfnt'));
        track(t);
    }

    // ---------------------------------------------------------------- arrows

    function arrow(x:Float, y:Float):CitroAnimate {
        var a:CitroAnimate = new CitroAnimate(Paths.cea('NOTE_assets'));
        a.scale.set(0.55, 0.55);
        a.x = x;
        a.y = y;
        a.play('arrowLEFT', true);
        return a;
    }

    function buildArrowPage():Void {
        var first:Int = page * COLS * ROWS;
        for (i in 0...COLS * ROWS) {
            var idx:Int = first + i;
            if (idx >= demos.length) break;
            var col:Int = i % COLS;
            var row:Int = Std.int(i / COLS);
            var cx:Float = 20 + col * CARD_W;
            var cy:Float = 22 + row * CARD_H;
            var name:String = demos[idx];

            label(cx, cy + 48, name);

            switch (name) {
                case 'greyscale':
                    var a = track(arrow(cx, cy));
                    a.tintMode = 2;
                    a.tintStrength = 1;
                case 'invert':
                    var a = track(arrow(cx, cy));
                    a.tintMode = 6;
                    a.tintStrength = 1;
                    a.color = cast 0xFF000000;
                case 'multiply':
                    var a = track(arrow(cx, cy));
                    a.tintMode = 1;
                    a.tintStrength = 1;
                    a.color = cast 0xFFFF7777;
                case 'add':
                    var a = track(arrow(cx, cy));
                    a.tintMode = 3;
                    a.tintStrength = 1;
                    a.color = cast 0xFF335533;
                case 'subtract':
                    var a = track(arrow(cx, cy));
                    a.tintMode = 4;
                    a.tintStrength = 1;
                    a.color = cast 0xFF335533;
                case 'one-minus-add':
                    var a = track(arrow(cx, cy));
                    a.tintMode = 5;
                    a.tintStrength = 1;
                    a.color = cast 0xFF224466;
                case 'chroma':
                    var base = track(arrow(cx, cy));
                    base.alpha = 0.8;
                    var r = track(arrow(cx + 2, cy));
                    r.tintMode = 3;
                    r.tintStrength = 1;
                    r.color = cast 0xFFFF0000;
                    r.alpha = 0.6;
                    var b = track(arrow(cx - 2, cy));
                    b.tintMode = 3;
                    b.tintStrength = 1;
                    b.color = cast 0xFF0000FF;
                    b.alpha = 0.6;
                case 'blur':
                    for (dx in [-3, 0, 3]) {
                        for (dy in [-3, 0, 3]) {
                            if (dx == 0 && dy == 0) continue;
                            var a = track(arrow(cx + dx, cy + dy));
                            a.alpha = 0.16;
                        }
                    }
                    var c = track(arrow(cx, cy));
                    c.alpha = 0.3;
                case 'glitch':
                    var a = track(arrow(cx, cy));
                    glitchTargets.push(a);
                case 'palette':
                    var a = track(arrow(cx, cy));
                    a.tintMode = 1;
                    a.tintStrength = 1;
                    a.color = cast 0xFF00FF00;
                case 'alpha-flicker':
                    var a = track(arrow(cx, cy));
                    flickerTargets.push(a);
                default:
                    track(arrow(cx, cy));
            }
        }
        pageText.text = 'SHADER TEST  ' + (page + 1) + '/' + pageCount;
    }

    // ------------------------------------------------------------ characters

    function bf(x:Float, y:Float):CitroAnimate {
        var a:CitroAnimate = new CitroAnimate(Paths.cea('characters/BOYFRIEND'));
        a.scale.set(0.5, 0.5);
        a.x = x;
        a.y = y;
        a.play('BF idle dance', true);
        track(a);
        return a;
    }

    function buildCharacterPage():Void {
        var effects:Array<String> = ['normal', 'invert', 'glitch', 'slice', 'chroma', 'blur'];
        for (i in 0...effects.length) {
            var col:Int = i % COLS;
            var row:Int = Std.int(i / COLS);
            var cx:Float = 20 + col * CARD_W;
            var cy:Float = 18 + row * CARD_H;
            label(cx, cy + 56, effects[i]);

            var parts:Array<CitroAnimate> = [];
            switch (effects[i]) {
                case 'normal':
                    parts.push(bf(cx, cy));
                case 'invert':
                    var a = bf(cx, cy);
                    a.tintMode = 6;
                    a.tintStrength = 1;
                    a.color = cast 0xFF000000;
                    parts.push(a);
                case 'glitch':
                    parts.push(bf(cx, cy));
                case 'slice':
                    // The atlas is drawn as horizontal bands, each offset on
                    // its own: a cheap imitation of the distort shader.
                    for (s in 0...8) {
                        var a = bf(cx, cy);
                        a.sliceY = s * 20;
                        a.sliceH = 20;
                        parts.push(a);
                    }
                case 'chroma':
                    var base = bf(cx, cy);
                    base.alpha = 0.8;
                    parts.push(base);
                    var r = bf(cx + 2, cy);
                    r.tintMode = 3;
                    r.tintStrength = 1;
                    r.color = cast 0xFFFF0000;
                    r.alpha = 0.5;
                    parts.push(r);
                    var b = bf(cx - 2, cy);
                    b.tintMode = 3;
                    b.tintStrength = 1;
                    b.color = cast 0xFF0000FF;
                    b.alpha = 0.5;
                    parts.push(b);
                case 'blur':
                    for (dx in [-2, 0, 2]) {
                        for (dy in [-2, 0, 2]) {
                            if (dx == 0 && dy == 0) continue;
                            var a = bf(cx + dx, cy + dy);
                            a.alpha = 0.14;
                            parts.push(a);
                        }
                    }
                    var c = bf(cx, cy);
                    c.alpha = 0.3;
                    parts.push(c);
            }
            charDemos.push({parts: parts, baseX: cx, baseY: cy, effect: effects[i], timer: 0});
        }
        pageText.text = 'SHADER TEST  characters  (X to go back)';
    }

    // ---------------------------------------------------------------- update

    function buildPage():Void {
        clearPage();
        if (characterMode) buildCharacterPage();
        else buildArrowPage();
    }

    override public function update(delta:Int):Void {
        super.update(delta);
        var elapsed:Float = delta / 1000.0;
        time += elapsed;

        if (controls.BACK) {
            MusicBeatState.switchState(new MainMenuState());
            return;
        }
        if (HID.keyPressed(HIDKey.X)) {
            characterMode = !characterMode;
            page = 0;
            buildPage();
        }
        if (controls.UI_LEFT_P && !characterMode) {
            page = (page + pageCount - 1) % pageCount;
            buildPage();
        }
        if (controls.UI_RIGHT_P && !characterMode) {
            page = (page + 1) % pageCount;
            buildPage();
        }

        for (a in glitchTargets) {
            var ox:Float = a.x;
            var oy:Float = a.y;
            GlitchEffect.apply(a, time * 1000);
            a.x = ox;
            a.y = oy;
        }
        for (a in flickerTargets) {
            a.alpha = 0.3 + 0.7 * Math.abs(Math.sin(time * 5));
        }

        for (demo in charDemos) {
            demo.timer -= elapsed;
            if (demo.timer <= 0) {
                demo.timer = 0.7 + Std.random(80) / 100.0;
                var anim:String = bfAnims[Std.random(bfAnims.length)];
                for (p in demo.parts) {
                    if (p.frames.exists(anim + '-0')) p.play(anim, true);
                }
            }
            switch (demo.effect) {
                case 'glitch':
                    for (p in demo.parts) {
                        var ox:Float = p.x;
                        var oy:Float = p.y;
                        GlitchEffect.apply(p, time * 1000);
                        p.x = ox;
                        p.y = oy;
                    }
                case 'slice':
                    for (k in 0...demo.parts.length) {
                        var p = demo.parts[k];
                        p.x = demo.baseX + Math.sin(time * 9 + k * 0.8) * 7;
                        var invert:Bool = ((k + Std.int(time * 8)) % 4) == 0;
                        p.tintMode = invert ? 6 : 0;
                        p.tintStrength = invert ? 1 : -1;
                        p.color = cast (invert ? 0xFF000000 : 0xFFFFFFFF);
                    }
                default:
            }
        }
    }
}
