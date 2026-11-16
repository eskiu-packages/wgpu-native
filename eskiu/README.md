# wgpu-native, Eskiu's branch

wgpu-native v29.0.1.1 with three calls more (ffi/wgpu.h), for eskiu-packages/gpu to draw into the textures
a headset's system hands over each frame:

- `wgpuDeviceCreateTextureFromMetal` wraps a Metal texture made outside wgpu as a `WGPUTexture`
  (CompositorServices' drawables on visionOS).
- `wgpuDeviceCreateTextureFromVulkan` does the same with a `VkImage` (an OpenXR swapchain image, on
  Quest), and never destroys it (the runtime hands the same images over again);
  `wgpuDeviceGetVulkanHandles` gives the device's Vulkan instance, physical device, device and
  queue, which an OpenXR session binds to; `wgpuSetVulkanDeviceExtensions` adds device extensions
  to the next devices (what `xrGetVulkanDeviceExtensionsKHR` asks for: Quest's runtime wants
  `VK_ANDROID_external_memory_android_hardware_buffer`, `VK_EXT_queue_family_foreign` and
  `VK_KHR_external_memory_fd` besides wgpu's).

Both wrap through wgpu-core's `create_texture_from_hal`. `eskiu/build_android.sh` builds Android arm64.
 `eskiu/build_apple.sh` builds the static library for visionOS (device and
simulator), iOS and macOS; `eskiu/metal_texture_test.m` checks the call on macOS (a Metal texture
cleared to red by a wgpu render pass reads back red).
