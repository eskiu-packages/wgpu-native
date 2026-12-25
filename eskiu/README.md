# wgpu-native, Eskiu's branch

wgpu-native v29.0.1.1 with a few calls more (ffi/wgpu.h) for eskiu-packages/gpu: drawing into the
textures a headset's system hands over each frame, and a pipeline cache. gpu links this build on
Android (the releases of this repository); elsewhere it links upstream's, except a program that
imports `<gpu/external>`.

- `wgpuDeviceCreateTextureFromMetal` wraps a Metal texture made outside wgpu as a `WGPUTexture`
  (CompositorServices' drawables on visionOS).
- `wgpuDeviceCreateTextureFromVulkan` does the same with a `VkImage` (an OpenXR swapchain image, on
  Quest), and never destroys it (the runtime hands the same images over again);
  `wgpuDeviceGetVulkanHandles` gives the device's Vulkan instance, physical device, device and
  queue, which an OpenXR session binds to; `wgpuSetVulkanDeviceExtensions` adds device extensions
  to the next devices (what `xrGetVulkanDeviceExtensionsKHR` asks for: Quest's runtime wants
  `VK_ANDROID_external_memory_android_hardware_buffer`, `VK_EXT_queue_family_foreign` and
  `VK_KHR_external_memory_fd` besides wgpu's).

Both wrap through wgpu-core's `create_texture_from_hal`.

- `wgpuDeviceCreatePipelineCache` makes a pipeline cache from the bytes an earlier run saved (an
  empty one for null data, or for data from another adapter or driver, which wgpu-core's header
  check rejects), `wgpuPipelineCacheGetData` reads its bytes back, `wgpuPipelineCacheRelease`
  frees it, and `wgpuDeviceSetPipelineCache` makes every later render and compute pipeline of the
  device use it. Upstream passes no cache, so the Vulkan driver compiles every pipeline again at
  each start. The device needs `WGPUNativeFeature_PipelineCache` (Vulkan only).

`vendor/wgpu-core` is wgpu-core 29.0.3 from crates.io (`[patch.crates-io]` in `Cargo.toml`) without
the two fields that kept a pipeline's shader modules alive (`_shader_module` and
`_shader_modules`). Nothing reads them, and a module holds its whole parsed shader: once the caller
releases it, a pipeline costs only the driver's objects.

`eskiu/build_android.sh` builds Android arm64 and x86-64, packed as upstream packs its release
archives (`eskiu/out/wgpu-android-ARCH-release.zip`), with upstream's Android features. `eskiu/build_apple.sh` builds the static library for visionOS (device and
simulator), iOS and macOS; `eskiu/metal_texture_test.m` checks the call on macOS (a Metal texture
cleared to red by a wgpu render pass reads back red).
