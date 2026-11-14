#!/bin/sh
# Builds this fork's static library for Android arm64 (Quest and phones) into
# eskiu/out/aarch64-linux-android/libwgpu_native.a, with the NDK from ANDROID_NDK_HOME (else
# the SDK's newest ndk/).
set -eu
cd "$(dirname "$0")/.."
ndk=${ANDROID_NDK_HOME:-$(ls -d "$HOME/Library/Android/sdk/ndk/"* | sort -V | tail -1)}
tc=$(ls -d "$ndk/toolchains/llvm/prebuilt/"*/bin | head -1)
export CC_aarch64_linux_android="$tc/aarch64-linux-android29-clang"
export AR_aarch64_linux_android="$tc/llvm-ar"
export CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER="$tc/aarch64-linux-android29-clang"
export BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$tc/../sysroot --target=aarch64-linux-android29"
rustup target add aarch64-linux-android >/dev/null
nice -n 15 cargo build --release --target aarch64-linux-android -j 4
mkdir -p eskiu/out/aarch64-linux-android
cp target/aarch64-linux-android/release/libwgpu_native.a eskiu/out/aarch64-linux-android/
