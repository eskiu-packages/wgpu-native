// wgpuDeviceCreateTextureFromMetal: a Metal texture made outside wgpu, cleared to red by a wgpu
// render pass, reads back red through Metal.
#import <Metal/Metal.h>
#include <stdio.h>
#include "webgpu.h"
#include "wgpu.h"

static WGPUAdapter adapter;
static WGPUDevice device;

static void onAdapter(WGPURequestAdapterStatus s, WGPUAdapter a, WGPUStringView m, void *u1, void *u2) { adapter = a; }
static void onDevice(WGPURequestDeviceStatus s, WGPUDevice d, WGPUStringView m, void *u1, void *u2) { device = d; }

int main(void) {
    WGPUInstance instance = wgpuCreateInstance(NULL);
    WGPURequestAdapterCallbackInfo ac = {.mode = WGPUCallbackMode_AllowSpontaneous, .callback = onAdapter};
    wgpuInstanceRequestAdapter(instance, NULL, ac);
    WGPURequestDeviceCallbackInfo dc = {.mode = WGPUCallbackMode_AllowSpontaneous, .callback = onDevice};
    wgpuAdapterRequestDevice(adapter, NULL, dc);
    if (!device) { printf("FAIL no device\n"); return 1; }
    id<MTLDevice> mtl = MTLCreateSystemDefaultDevice();
    MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:4 height:4 mipmapped:NO];
    td.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
    td.storageMode = MTLStorageModeShared;
    id<MTLTexture> tex = [mtl newTextureWithDescriptor:td];
    WGPUTextureDescriptor desc = {.usage = WGPUTextureUsage_RenderAttachment | WGPUTextureUsage_TextureBinding, .dimension = WGPUTextureDimension_2D,
        .size = {4, 4, 1}, .format = WGPUTextureFormat_RGBA8Unorm, .mipLevelCount = 1, .sampleCount = 1};
    WGPUTexture wt = wgpuDeviceCreateTextureFromMetal(device, (__bridge void *)tex, &desc);
    WGPUTextureView view = wgpuTextureCreateView(wt, NULL);
    WGPUCommandEncoder enc = wgpuDeviceCreateCommandEncoder(device, NULL);
    WGPURenderPassColorAttachment ca = {.view = view, .depthSlice = WGPU_DEPTH_SLICE_UNDEFINED, .loadOp = WGPULoadOp_Clear,
        .storeOp = WGPUStoreOp_Store, .clearValue = {1, 0, 0, 1}};
    WGPURenderPassDescriptor rp = {.colorAttachmentCount = 1, .colorAttachments = &ca};
    WGPURenderPassEncoder pass = wgpuCommandEncoderBeginRenderPass(enc, &rp);
    wgpuRenderPassEncoderEnd(pass);
    WGPUCommandBuffer cb = wgpuCommandEncoderFinish(enc, NULL);
    wgpuQueueSubmit(wgpuDeviceGetQueue(device), 1, &cb);
    wgpuDevicePoll(device, 1, NULL);
    uint8_t px[4 * 4 * 4] = {0};
    [tex getBytes:px bytesPerRow:16 fromRegion:MTLRegionMake2D(0, 0, 4, 4) mipmapLevel:0];
    printf("pixel %d %d %d %d\n", px[0], px[1], px[2], px[3]);
    if (px[0] != 255 || px[1] != 0 || px[3] != 255) { printf("FAIL\n"); return 1; }
    printf("metal texture: ok\n");
    return 0;
}
