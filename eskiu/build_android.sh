#!/bin/sh
# Builds this fork for Android arm64 and x86-64 (TARGETS overrides) into
# eskiu/out/TARGET/libwgpu_native.a and .so, and packs eskiu/out/wgpu-android-ARCH-release.zip
# as gfx-rs packs theirs (include/webgpu/, lib/), with the NDK from ANDROID_NDK_HOME (else the
# SDK's newest ndk/). The features are upstream's Android ones (FEATURES overrides), whole-program
# optimized, without debug info: eskiu-packages/gpu links this build on Android.
set -eu
FEATURES=${FEATURES:-wgsl,spirv,glsl,vulkan,gles}
TARGETS=${TARGETS:-aarch64-linux-android x86_64-linux-android}
export CARGO_PROFILE_RELEASE_LTO=true CARGO_PROFILE_RELEASE_CODEGEN_UNITS=1
cd "$(dirname "$0")/.."
ndk=${ANDROID_NDK_HOME:-$(ls -d "$HOME/Library/Android/sdk/ndk/"* | sort -V | tail -1)}
tc=$(ls -d "$ndk/toolchains/llvm/prebuilt/"*/bin | head -1)
for target in $TARGETS; do
    var=$(echo "$target" | tr 'a-z-' 'A-Z_')
    low=$(echo "$target" | tr '-' '_')
    export "CC_$low=$tc/${target}29-clang" "AR_$low=$tc/llvm-ar"
    export "CARGO_TARGET_${var}_LINKER=$tc/${target}29-clang"
    export BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$tc/../sysroot --target=${target}29"
    rustup target add "$target" >/dev/null
    nice -n 15 cargo build --release --target "$target" -j 4 --no-default-features --features "$FEATURES"
    out=eskiu/out/$target
    mkdir -p "$out"
    "$tc/llvm-strip" --strip-debug -o "$out/libwgpu_native.a" "target/$target/release/libwgpu_native.a"
    "$tc/llvm-strip" --strip-unneeded -o "$out/libwgpu_native.so" "target/$target/release/libwgpu_native.so"
    arch=${target%%-*}
    pkg=$(mktemp -d)
    mkdir -p "$pkg/include/webgpu" "$pkg/lib"
    cp ffi/wgpu.h ffi/webgpu-headers/webgpu.h "$pkg/include/webgpu/"
    cp "$out/libwgpu_native.a" "$out/libwgpu_native.so" "$pkg/lib/"
    rm -f "eskiu/out/wgpu-android-$arch-release.zip"
    (cd "$pkg" && zip -qr - include lib) > "eskiu/out/wgpu-android-$arch-release.zip"
    rm -rf "$pkg"
done
