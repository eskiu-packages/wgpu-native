#!/bin/sh
# Builds this fork's static library for the Apple targets eskiu-packages/gpu does not get from
# upstream (visionOS device and simulator; iOS and macOS too, with the external texture call),
# into eskiu/out/<target>/libwgpu_native.a. visionOS is a tier 3 Rust target: nightly with
# -Zbuild-std (rustup component add rust-src --toolchain nightly). Only what eskiu-packages/gpu uses:
# WGSL shaders and Metal (FEATURES overrides), whole-program optimized, without debug info.
#
#     eskiu/build_apple.sh [target ...]
set -eu
cd "$(dirname "$0")/.."
FEATURES=${FEATURES:-wgsl,metal}
export CARGO_PROFILE_RELEASE_LTO=true CARGO_PROFILE_RELEASE_CODEGEN_UNITS=1
targets=${*:-"aarch64-apple-visionos aarch64-apple-visionos-sim aarch64-apple-ios aarch64-apple-ios-sim aarch64-apple-darwin"}
for t in $targets; do
    case $t in
        *visionos-sim) sdk=xrsimulator ;;
        *visionos) sdk=xros ;;
        *ios-sim) sdk=iphonesimulator ;;
        *ios) sdk=iphoneos ;;
        *) sdk=macosx ;;
    esac
    case $t in
        *visionos*) SDKROOT=$(xcrun --sdk $sdk --show-sdk-path) nice -n 15 cargo +nightly build -Zbuild-std --release --target "$t" -j 4 --no-default-features --features "$FEATURES" ;;
        *) SDKROOT=$(xcrun --sdk $sdk --show-sdk-path) nice -n 15 cargo build --release --target "$t" -j 4 --no-default-features --features "$FEATURES" ;;
    esac
    mkdir -p "eskiu/out/$t"
    xcrun strip -S -o "eskiu/out/$t/libwgpu_native.a" "target/$t/release/libwgpu_native.a"
done
