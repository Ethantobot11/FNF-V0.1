package;

import citro.CitroG;
import citro.object.CitroSprite;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

@:cppFileCode('
#include <3ds.h>
#include <citro3d.h>
#include <citro2d.h>
#include <malloc.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static bool vtest_ready = false;
static bool vtest_mvd = false;
static bool vtest_tex_ready = false;
static bool vtest_first_frame = true;
static C3D_Tex vtest_tex;
static Tex3DS_SubTexture vtest_sub;
static MVDSTD_Config vtest_cfg;
static u8* vtest_in = NULL;
static u8* vtest_out = NULL;
static u8* vtest_file = NULL;
static u32 vtest_file_size = 0;
static u32 vtest_pos = 0;
static u32 vtest_w = 0;
static u32 vtest_h = 0;
static u32 vtest_out_size = 0;

static u32 vtest_find_start(u32 from) {
    u32 i = from;
    while (i + 2 < vtest_file_size) {
        if (vtest_file[i] == 0 && vtest_file[i + 1] == 0 && vtest_file[i + 2] == 1) return i;
        i++;
    }
    return vtest_file_size;
}

static void vtest_free() {
    if (vtest_tex_ready) { C3D_TexDelete(&vtest_tex); vtest_tex_ready = false; }
    if (vtest_mvd) { mvdstdExit(); vtest_mvd = false; }
    if (vtest_in) { linearFree(vtest_in); vtest_in = NULL; }
    if (vtest_out) { linearFree(vtest_out); vtest_out = NULL; }
    if (vtest_file) { free(vtest_file); vtest_file = NULL; }
    vtest_file_size = 0;
    vtest_pos = 0;
}

extern "C" bool vtest_load(const char* path, int w, int h) {
    if (vtest_ready) return true;
    FILE* f = fopen(path, "rb");
    if (!f) return false;
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    fseek(f, 0, SEEK_SET);
    if (size <= 0) { fclose(f); return false; }
    vtest_file = (u8*)malloc(size);
    if (!vtest_file) { fclose(f); return false; }
    if (fread(vtest_file, 1, size, f) != (size_t)size) { fclose(f); vtest_free(); return false; }
    fclose(f);
    vtest_file_size = (u32)size;
    vtest_w = (u32)w;
    vtest_h = (u32)h;
    vtest_out_size = vtest_w * vtest_h * 2;
    vtest_in = (u8*)linearAlloc(512 * 1024);
    vtest_out = (u8*)linearAlloc(vtest_out_size);
    if (!vtest_in || !vtest_out) { vtest_free(); return false; }

    Result r = mvdstdInit(MVDMODE_VIDEOPROCESSING, MVD_INPUT_H264, MVD_OUTPUT_BGR565, MVD_DEFAULT_WORKBUF_SIZE, NULL);
    if (r != 0) { vtest_free(); return false; }
    vtest_mvd = true;

    memset(&vtest_cfg, 0, sizeof(vtest_cfg));
    mvdstdGenerateDefaultConfig(&vtest_cfg, vtest_w, vtest_h, vtest_w, vtest_h, NULL, NULL, NULL);
    vtest_cfg.physaddr_outdata0 = osConvertVirtToPhys(vtest_out);
    if (MVDSTD_SetConfig(&vtest_cfg) != 0) { vtest_free(); return false; }

    u32 tw = 1;
    while (tw < vtest_w) tw <<= 1;
    u32 th = 1;
    while (th < vtest_h) th <<= 1;
    if (!C3D_TexInit(&vtest_tex, (u16)tw, (u16)th, GPU_RGB565)) { vtest_free(); return false; }
    vtest_tex_ready = true;
    C3D_TexSetFilter(&vtest_tex, GPU_LINEAR, GPU_LINEAR);
    C3D_TexSetWrap(&vtest_tex, GPU_CLAMP_TO_EDGE, GPU_CLAMP_TO_EDGE);

    memset(&vtest_sub, 0, sizeof(vtest_sub));
    vtest_sub.width = (u16)vtest_w;
    vtest_sub.height = (u16)vtest_h;
    vtest_sub.left = 0.0f;
    vtest_sub.top = 0.0f;
    vtest_sub.right = (float)vtest_w / (float)tw;
    vtest_sub.bottom = (float)vtest_h / (float)th;

    vtest_pos = 0;
    vtest_first_frame = true;
    vtest_ready = true;
    return true;
}

extern "C" void vtest_attach(C2D_Image* img) {
    if (!vtest_ready) return;
    img->tex = &vtest_tex;
    img->subtex = &vtest_sub;
}

extern "C" int vtest_advance() {
    if (!vtest_ready) return -1;
    int guard = 0;
    while (guard++ < 300) {
        if (vtest_pos >= vtest_file_size) vtest_pos = 0;
        u32 start = vtest_find_start(vtest_pos);
        if (start >= vtest_file_size) { vtest_pos = 0; return 2; }
        u32 end = vtest_find_start(start + 3);
        if (end >= vtest_file_size) end = vtest_file_size;
        vtest_pos = end;
        u32 nal_size = end - start;
        if (nal_size == 0 || nal_size > 512 * 1024) return -1;

        memcpy(vtest_in, &vtest_file[start], nal_size);
        GSPGPU_FlushDataCache(vtest_in, nal_size);
        Result r = mvdstdProcessVideoFrame(vtest_in, nal_size, 0, NULL);

        if (r == MVD_STATUS_FRAMEREADY) {
            int tries = 0;
            Result rr = MVD_STATUS_BUSY;
            while (tries++ < 200) {
                rr = mvdstdRenderVideoFrame(&vtest_cfg, false);
                if (rr != MVD_STATUS_BUSY) break;
            }
            if (rr != MVD_STATUS_OK && rr != MVD_STATUS_FRAMEREADY) return -1;

            GSPGPU_FlushDataCache(vtest_out, vtest_out_size);
            u16* px = (u16*)vtest_out;
            u32 count = vtest_w * vtest_h;
            for (u32 i = 0; i < count; i++) {
                u16 v = px[i];
                px[i] = (v & 0x07E0) | ((v & 0x001F) << 11) | ((v & 0xF800) >> 11);
            }
            C3D_TexUpload(&vtest_tex, vtest_out);
            C3D_TexFlush(&vtest_tex);
            vtest_first_frame = false;
            return 1;
        }
        if (r == MVD_STATUS_BUSY) return 0;
        if (MVD_CHECKNALUPROC_SUCCESS(r)) continue;
        return -1;
    }
    return 0;
}

extern "C" void vtest_shutdown() {
    if (!vtest_ready) return;
    vtest_ready = false;
    vtest_free();
}
')
class VideoTestState extends MusicBeatState {
    static inline var VIDEO_W:Int = 320;
    static inline var VIDEO_H:Int = 240;
    static inline var VIDEO_FPS:Float = 30;

    var videoSprite:CitroSprite;
    var statusText:CitroText;
    var failed:Bool = false;
    var frameTimer:Float = 0;

    public function new() {
        super();
    }

    override public function create():Void {
        super.create();

        statusText = new CitroText(10, 10, '');
        statusText.bottom = false;
        statusText.scale.set(0.6, 0.6);
        statusText.loadFont(Paths.font('vcr.bcfnt'));
        add(statusText);

        var hint:CitroText = new CitroText(10, 100, 'B: back');
        hint.bottom = true;
        hint.scale.set(0.6, 0.6);
        hint.loadFont(Paths.font('vcr.bcfnt'));
        add(hint);

        var path:Null<String> = Paths.resolve('videos/test.h264');
        if (path == null) {
            statusText.text = 'videos/test.h264 not found';
            failed = true;
            return;
        }

        videoSprite = new CitroSprite((CitroG.WIDTH - VIDEO_W) / 2, 0);
        videoSprite.bottom = false;
        videoSprite.makeGraphic(1, 1, 0xFF000000);
        add(videoSprite);

        var ok:Bool = untyped __cpp__('vtest_load({0}.c_str(), {1}, {2})', path, VIDEO_W, VIDEO_H);
        if (!ok) {
            videoSprite.visible = false;
            statusText.text = 'MVD init failed (needs a New 3DS)';
            failed = true;
            return;
        }
        untyped __cpp__('vtest_attach(&{0}->image)', videoSprite);
    }

    override public function update(delta:Int):Void {
        super.update(delta);

        if (HID.keyPressed(HIDKey.B)) {
            untyped __cpp__('vtest_shutdown()');
            CitroG.switchState(new MainMenuState());
            return;
        }
        if (failed) return;

        frameTimer += delta / 1000.0;
        if (frameTimer >= 1 / VIDEO_FPS) {
            frameTimer = 0;
            var result:Int = untyped __cpp__('vtest_advance()');
            if (result < 0) {
                statusText.text = 'video decode error';
                failed = true;
            }
        }
    }

    override public function destroy():Void {
        untyped __cpp__('vtest_shutdown()');
        super.destroy();
    }
}
