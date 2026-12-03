#!/bin/sh
# Static aarch64-musl client from MRTT sources. Needs Rust 1.97.1, zig 0.13, cargo-zigbuild.
set -e
WORK="$(mktemp -d)"
git clone --depth 1 -b mrtt-v2 https://github.com/Infinity2346/MRTT-V2 "$WORK/src"
cd "$WORK/src"
command -v cargo-zigbuild >/dev/null || cargo install cargo-zigbuild --locked
bash rust-client/build_linux_exit.sh
install -Dm755 app/src/main/assets/mrtt-exit-client-arm64 "$OLDPWD/mrtt-client-aarch64"
gzip -kf "$OLDPWD/mrtt-client-aarch64"
sha256sum "$OLDPWD/mrtt-client-aarch64" "$OLDPWD/mrtt-client-aarch64.gz"
rm -rf "$WORK"
