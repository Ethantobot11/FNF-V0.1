package states;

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
static C3D_Tex vtest_tex;
static Tex3DS_SubTexture vtest_sub;
static u32 vtest_w = 0;
static u32 vtest_h = 0;
static u32 vtest_out_size = 0;
static u8* vtest_out = NULL;
static u8* vtex_buf = NULL;
static u8* vtex_swizzled = NULL;
static u32 vtex_stride = 0;
static u32 vtex_size = 0;

static MVDSTD_Config vtest_cfg;
static u8* vtest_in = NULL;
static u8* vtest_file = NULL;
static u32 vtest_file_size = 0;
static u32 vtest_pos = 0;

static u8* vseq_file = NULL;
static u32 vseq_size = 0;
static u32 vseq_pos = 0;
static u32 vseq_data = 0;
static u32 vseq_count = 0;
static u32 vseq_frame = 0;
static u32 vseq_fps = 30;

static u32 vtest_find_start(u32 from) {
    u32 i = from;
    while (i + 2 < vtest_file_size) {
        if (vtest_file[i] == 0 && vtest_file[i + 1] == 0 && vtest_file[i + 2] == 1) return i;
        i++;
    }
    return vtest_file_size;
}

static u16 vseq_read16(u8* p) {
    return (u16)(p[0] | (p[1] << 8));
}

static u32 vseq_read32(u8* p) {
    return (u32)p[0] | ((u32)p[1] << 8) | ((u32)p[2] << 16) | ((u32)p[3] << 24);
}

static bool vtest_init_common(int w, int h) {
    if (vtest_out != NULL) return true;
    vtest_w = (u32)w;
    vtest_h = (u32)h;
    vtest_out_size = vtest_w * vtest_h * 2;
    vtest_out = (u8*)linearAlloc(vtest_out_size);
    if (!vtest_out) return false;

    u32 tw = 1;
    while (tw < vtest_w) tw <<= 1;
    u32 th = 1;
    while (th < vtest_h) th <<= 1;
    vtex_stride = tw;
    vtex_size = tw * th * 2;
    vtex_buf = (u8*)malloc(vtex_size);
    vtex_swizzled = (u8*)malloc(vtex_size);
    if (!vtex_buf || !vtex_swizzled) {
        linearFree(vtest_out);
        vtest_out = NULL;
        return false;
    }
    memset(vtex_buf, 0, vtex_size);
    memset(vtex_swizzled, 0, vtex_size);
    if (!C3D_TexInit(&vtest_tex, (u16)tw, (u16)th, GPU_RGB565)) {
        linearFree(vtest_out);
        vtest_out = NULL;
        return false;
    }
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
    return true;
}

extern "C" bool vtest_is_new_model() {
    if (R_FAILED(cfguInit())) return false;
    u8 model = 0;
    Result r = CFGU_GetSystemModel(&model);
    cfguExit();
    if (R_FAILED(r)) return false;
    return model == CFG_MODEL_N3DS || model == CFG_MODEL_N3DSXL || model == CFG_MODEL_N2DSXL;
}

extern "C" bool vtest_mvd_load(const char* path, int w, int h) {
    if (vtest_ready) return true;
    if (!vtest_is_new_model()) return false;

    FILE* f = fopen(path, "rb");
    if (!f) return false;
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    fseek(f, 0, SEEK_SET);
    if (size <= 0) { fclose(f); return false; }
    vtest_file = (u8*)malloc(size);
    if (!vtest_file) { fclose(f); return false; }
    if (fread(vtest_file, 1, size, f) != (size_t)size) { fclose(f); return false; }
    fclose(f);
    vtest_file_size = (u32)size;

    if (!vtest_init_common(w, h)) return false;
    vtest_in = (u8*)linearAlloc(512 * 1024);
    if (!vtest_in) return false;

    Result r = mvdstdInit(MVDMODE_VIDEOPROCESSING, MVD_INPUT_H264, MVD_OUTPUT_BGR565, MVD_DEFAULT_WORKBUF_SIZE, NULL);
    if (r != 0) return false;
    vtest_mvd = true;

    memset(&vtest_cfg, 0, sizeof(vtest_cfg));
    mvdstdGenerateDefaultConfig(&vtest_cfg, vtest_w, vtest_h, vtest_w, vtest_h, NULL, NULL, NULL);
    vtest_cfg.physaddr_outdata0 = osConvertVirtToPhys(vtest_out);
    if (MVDSTD_SetConfig(&vtest_cfg) != 0) return false;

    vtest_pos = 0;
    vtest_ready = true;
    return true;
}

extern "C" bool vseq_load(const char* path) {
    if (vtest_ready) return true;

    FILE* f = fopen(path, "rb");
    if (!f) return false;
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    fseek(f, 0, SEEK_SET);
    if (size < 16) { fclose(f); return false; }
    vseq_file = (u8*)malloc(size);
    if (!vseq_file) { fclose(f); return false; }
    if (fread(vseq_file, 1, size, f) != (size_t)size) { fclose(f); return false; }
    fclose(f);
    vseq_size = (u32)size;
    if (memcmp(vseq_file, "VSEQ", 4) != 0) return false;

    u32 w = vseq_read16(vseq_file + 4);
    u32 h = vseq_read16(vseq_file + 6);
    vseq_fps = vseq_read16(vseq_file + 8);
    vseq_count = vseq_read32(vseq_file + 12);
    if (w == 0 || h == 0 || vseq_count == 0 || vseq_fps == 0) return false;
    if (!vtest_init_common((int)w, (int)h)) return false;

    vseq_data = 16;
    vseq_pos = vseq_data;
    vseq_frame = 0;
    vtest_ready = true;
    return true;
}

extern "C" void vtest_attach(C2D_Image* img) {
    if (!vtest_ready) return;
    img->tex = &vtest_tex;
    img->subtex = &vtest_sub;
}extern "C" int vtest_width() {
    return (int)vtest_w;
}

extern "C" int vtest_height() {
    return (int)vtest_h;
}

extern "C" int vseq_get_fps() {
    return (int)vseq_fps;
}

extern "C" int vseq_advance();

extern "C" int vseq_get_frame() {
    return (int)vseq_frame;
}

extern "C" int vseq_get_count() {
    return (int)vseq_count;
}

/** Jumps to a frame by replaying the RLE stream (software mode only). */
extern "C" int vseq_seek(int target) {
    if (!vtest_ready || vseq_file == NULL) return -1;
    if (target < 0) target = 0;
    if (target >= (int)vseq_count) target = (int)vseq_count - 1;
    if (target < (int)vseq_frame) {
        vseq_pos = vseq_data;
        vseq_frame = 0;
    }
    while ((int)vseq_frame < target) {
        if (vseq_advance() != 1) break;
    }
    return (int)vseq_frame;
}

// PICA200 textures are stored as row-major 8x8 tiles with Morton (Z) order
// inside each tile. C3D_TexUpload copies raw bytes, so the linear video image
// has to be swizzled first or the screen shows scrambled color stripes.
static void vtex_swizzle(u16* src) {
    static const u8 mx[8] = { 0, 1, 4, 5, 16, 17, 20, 21 };
    static const u8 my[8] = { 0, 2, 8, 10, 32, 34, 40, 42 };
    u16* dst = (u16*)vtex_swizzled;
    u32 tilesX = vtex_stride >> 3;
    for (u32 y = 0; y < vtest_h; y++) {
        u32 row = y * vtex_stride;
        u32 tileRow = (y >> 3) * tilesX;
        u32 sy = my[y & 7];
        for (u32 x = 0; x < vtest_w; x++) {
            u32 tile = (tileRow + (x >> 3)) << 6;
            dst[tile + mx[x & 7] + sy] = src[row + x];
        }
    }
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
            u16* src = (u16*)vtest_out;
            u16* dst = (u16*)vtex_buf;
            for (u32 y = 0; y < vtest_h; y++) {
                u32 srow = y * vtest_w;
                u32 drow = y * vtex_stride;
                for (u32 x = 0; x < vtest_w; x++) {
                    u16 v = src[srow + x];
                    dst[drow + x] = (v & 0x07E0) | ((v & 0x001F) << 11) | ((v & 0xF800) >> 11);
                }
            }
            vtex_swizzle((u16*)vtex_buf);
            GSPGPU_FlushDataCache(vtex_swizzled, vtex_size);
            C3D_TexUpload(&vtest_tex, vtex_swizzled);
            C3D_TexFlush(&vtest_tex);
            return 1;
        }
        if (r == MVD_STATUS_BUSY) return 0;
        if (MVD_CHECKNALUPROC_SUCCESS(r)) continue;
        return -1;
    }
    return 0;
}

extern "C" int vseq_advance() {
    if (!vtest_ready || vseq_file == NULL) return -1;
    if (vseq_frame >= vseq_count) {
        vseq_pos = vseq_data;
        vseq_frame = 0;
    }
    if (vseq_pos + 4 > vseq_size) return -1;
    u32 fsize = vseq_read32(vseq_file + vseq_pos);
    vseq_pos += 4;
    if (vseq_pos + fsize > vseq_size) return -1;

    u8* src = vseq_file + vseq_pos;
    u8* end = src + fsize;
    vseq_pos += fsize;

    u16* dst = (u16*)vtex_buf;
    u32 total = vtest_w * vtest_h;
    u32 pos = 0;
    u32 col = 0;
    u32 row = 0;
    while (pos < total && src < end) {
        u8 ctrl = *src++;
        if (ctrl & 0x80) {
            u32 count = (ctrl & 0x7F) + 1;
            if (src + 2 > end) break;
            u16 c = vseq_read16(src);
            src += 2;
            while (count-- > 0 && pos < total) {
                dst[row * vtex_stride + col] = c;
                pos++;
                if (++col >= vtest_w) { col = 0; row++; }
            }
        } else {
            u32 count = ctrl + 1;
            while (count-- > 0 && pos < total) {
                if (src + 2 > end) break;
                dst[row * vtex_stride + col] = vseq_read16(src);
                src += 2;
                pos++;
                if (++col >= vtest_w) { col = 0; row++; }
            }
        }
    }
    while (pos < total) {
        dst[row * vtex_stride + col] = 0;
        pos++;
        if (++col >= vtest_w) { col = 0; row++; }
    }

    vtex_swizzle((u16*)vtex_buf);
    GSPGPU_FlushDataCache(vtex_swizzled, vtex_size);
    C3D_TexUpload(&vtest_tex, vtex_swizzled);
    C3D_TexFlush(&vtest_tex);
    vseq_frame++;
    return 1;
}

extern "C" void vtest_shutdown() {
    vtest_ready = false;
    if (vtest_tex_ready) { C3D_TexDelete(&vtest_tex); vtest_tex_ready = false; }
    if (vtest_mvd) { mvdstdExit(); vtest_mvd = false; }
    if (vtest_in) { linearFree(vtest_in); vtest_in = NULL; }
    if (vtest_out) { linearFree(vtest_out); vtest_out = NULL; }
    if (vtex_buf) { free(vtex_buf); vtex_buf = NULL; }
    if (vtex_swizzled) { free(vtex_swizzled); vtex_swizzled = NULL; }
    if (vtest_file) { free(vtest_file); vtest_file = NULL; }
    if (vseq_file) { free(vseq_file); vseq_file = NULL; }
    vtest_file_size = 0;
    vtest_pos = 0;
    vseq_size = 0;
    vseq_pos = 0;
    vseq_count = 0;
    vseq_frame = 0;
}
')
class VideoTestState extends MusicBeatState {
    static inline var MVD_W:Int = 320;
    static inline var MVD_H:Int = 240;

    var videoSprite:CitroSprite;
    var statusText:CitroText;
    var failed:Bool = false;
    var mode:Int = 0;
    var fps:Float = 30;
    var frameTimer:Float = 0;

    public function new() {
        super();
    }

    override public function create():Void {
        super.create();
        CitroG.sound.stopMusic();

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

        var h264:Null<String> = Paths.resolve('videos/test.h264');
        var vseq:Null<String> = Paths.resolve('videos/test.vseq');

        var ok:Bool = false;
        if (h264 != null && untyped __cpp__('vtest_is_new_model()')) {
            ok = untyped __cpp__('vtest_mvd_load({0}.c_str(), {1}, {2})', h264, MVD_W, MVD_H);
            if (ok) mode = 1;
            else untyped __cpp__('vtest_shutdown()');
        }
        if (!ok && vseq != null) {
            ok = untyped __cpp__('vseq_load({0}.c_str())', vseq);
            if (ok) {
                mode = 2;
                var fpsInt:Int = untyped __cpp__('vseq_get_fps()');
                fps = fpsInt;
            }
        }
        if (!ok) {
            untyped __cpp__('vtest_shutdown()');
            statusText.text = 'no playable video found';
            failed = true;
            return;
        }

        var vw:Int = untyped __cpp__('vtest_width()');
        var vh:Int = untyped __cpp__('vtest_height()');
        if (vw <= 0 || vh <= 0) {
            untyped __cpp__('vtest_shutdown()');
            statusText.text = 'invalid video';
            failed = true;
            return;
        }

        videoSprite = new CitroSprite(0, 0);
        videoSprite.bottom = false;
        videoSprite.makeGraphic(1, 1, 0xFF000000);
        add(videoSprite);
        untyped __cpp__('vtest_attach(&{0}->image)', videoSprite);

        var s:Float = Math.min(CitroG.WIDTH / vw, CitroG.HEIGHT / vh);
        videoSprite.scale.set(s, s);
        videoSprite.x = (CitroG.WIDTH - vw * s) / 2;
        videoSprite.y = (CitroG.HEIGHT - vh * s) / 2;
        statusText.text = mode == 1 ? 'MVD H.264' : 'software playback';
    }

    override public function update(delta:Int):Void {
        super.update(delta);

        if (HID.keyPressed(HIDKey.B)) {
            untyped __cpp__('vtest_shutdown()');
            CitroG.switchState(new MainMenuState());
            return;
        }
        if (failed) return;

        if (mode == 2) {
            if (HID.keyPressed(HIDKey.LEFT)) untyped __cpp__('vseq_seek(vseq_get_frame() - 15)');
            if (HID.keyPressed(HIDKey.RIGHT)) untyped __cpp__('vseq_seek(vseq_get_frame() + 15)');
            statusText.text = 'software playback  ' + untyped __cpp__('vseq_get_frame()') + '/' + untyped __cpp__('vseq_get_count()') + '  LEFT/RIGHT seek';
        }

        frameTimer += delta / 1000.0;
        var frameDuration:Float = 1 / fps;
        if (frameTimer >= frameDuration) {
            frameTimer -= frameDuration;
            if (frameTimer > frameDuration) frameTimer = 0;
            var result:Int = mode == 1 ? untyped __cpp__('vtest_advance()') : untyped __cpp__('vseq_advance()');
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
