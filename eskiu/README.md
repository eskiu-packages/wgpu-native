# wgpu-native, Eskiu's branch

wgpu-native v29.0.1.1 with one call more, `wgpuDeviceCreateTextureFromMetal` (ffi/wgpu.h): it wraps a
Metal texture made outside wgpu as a `WGPUTexture`, through wgpu-core's `create_texture_from_hal`.
eskiu-lang/gpu needs it to draw into the textures a system hands over each frame: CompositorServices'
drawables on visionOS. `eskiu/build_apple.sh` builds the static library for visionOS (device and
simulator), iOS and macOS; `eskiu/metal_texture_test.m` checks the call on macOS (a Metal texture
cleared to red by a wgpu render pass reads back red).
