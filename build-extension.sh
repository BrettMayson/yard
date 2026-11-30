#!/usr/bin/env bash
# Builds the extension on Linux and copies it to the repo root for `hemtt release`:
#   yard_x64.dll         Windows clients and servers (cross-compiled with mingw)
#   yard_x64.so          Linux dedicated servers (no audio devices)
#   extras/wav2b64.exe   the sound conversion tool (with windows)
#
# Usage: ./build-extension.sh [windows|linux|all]   (default: all)
#
# Needs: rustup with the x86_64-pc-windows-gnu target, mingw-w64-gcc, and CMake (libopus is
# compiled in). Linux also needs cargo-zigbuild and zig (cargo install cargo-zigbuild;
# pip install --user ziglang): the .so is linked against an old glibc (LINUX_GLIBC) so it loads
# on older server distros, not against this machine's.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target="${1:-all}"
# Oldest glibc the Linux server extension supports (Debian 10, Ubuntu 18.10, RHEL 8).
LINUX_GLIBC="2.28"

need() {
    command -v "$1" >/dev/null 2>&1 || { echo "error: $1 not found. $2" >&2; exit 1; }
}

need cargo "Install Rust from https://rustup.rs"
need cmake "Install it with your package manager (e.g. sudo dnf install cmake) or pip install --user cmake"

build_windows() {
    need x86_64-w64-mingw32-gcc "Install mingw (e.g. sudo dnf install mingw64-gcc)"
    rustup target list --installed | grep -qx x86_64-pc-windows-gnu ||
        rustup target add x86_64-pc-windows-gnu
    echo "==> Building yard_x64.dll (Windows)"
    (cd "$root/rust" && cargo build --release -p acre2_ext -p acre2_tools \
        --target x86_64-pc-windows-gnu --features acre2_voice_codec/bundled)
    cp "$root/rust/target/x86_64-pc-windows-gnu/release/yard.dll" "$root/yard_x64.dll"
    cp "$root/rust/target/x86_64-pc-windows-gnu/release/wav2b64.exe" "$root/extras/wav2b64.exe"
}

build_linux() {
    need cargo-zigbuild "Install it with: cargo install cargo-zigbuild (and zig: pip install --user ziglang)"
    echo "==> Building yard_x64.so (Linux server, glibc $LINUX_GLIBC)"
    (cd "$root/rust" && cargo zigbuild --release -p acre2_ext \
        --target "x86_64-unknown-linux-gnu.$LINUX_GLIBC" \
        --no-default-features --features acre2_voice_codec/bundled)
    cp "$root/rust/target/x86_64-unknown-linux-gnu/release/libyard.so" "$root/yard_x64.so"
}

case "$target" in
    windows) build_windows ;;
    linux) build_linux ;;
    all) build_windows; build_linux ;;
    *) echo "usage: $0 [windows|linux|all]" >&2; exit 1 ;;
esac

echo "==> Done:"
ls -l "$root"/yard_x64.* 2>/dev/null
echo "Now run: hemtt release"
