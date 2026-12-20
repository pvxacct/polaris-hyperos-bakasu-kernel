#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
BAKASU_REPO="${BAKASU_REPO:-https://github.com/Baka-SU/BakaSU.git}"
BAKASU_REF="${BAKASU_REF:-main}"
NDK_DIR="${NDK_DIR:-/home/codex/kernel-work/toolchain/ndk-r21e}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/out}"

export KBUILD_BUILD_USER="${KBUILD_BUILD_USER:-builder}"
export KBUILD_BUILD_HOST="${KBUILD_BUILD_HOST:-mi-server}"
export KBUILD_BUILD_TIMESTAMP="${KBUILD_BUILD_TIMESTAMP:-Thu Nov 2 16:15:51 CST 2023}"
export KBUILD_BUILD_VERSION="${KBUILD_BUILD_VERSION:-1}"

CLANG_BIN="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/bin"
GCC64_BIN="$NDK_DIR/toolchains/aarch64-linux-android-4.9/prebuilt/linux-x86_64/bin"
GCC32_BIN="$NDK_DIR/toolchains/arm-linux-androideabi-4.9/prebuilt/linux-x86_64/bin"

if [ ! -x "$CLANG_BIN/clang" ]; then
    echo "ERROR: Android NDK r21e clang not found at $CLANG_BIN" >&2
    exit 1
fi

cd "$ROOT_DIR"

echo "==> Syncing BakaSU ($BAKASU_REF)..."
rm -rf KernelSU drivers/kernelsu
git clone --depth 50 --branch "$BAKASU_REF" "$BAKASU_REPO" KernelSU || {
    git clone "$BAKASU_REPO" KernelSU
    git -C KernelSU checkout "$BAKASU_REF"
}
BAKASU_SHA="$(git -C KernelSU rev-parse --short=8 HEAD)"
echo "==> Applying polaris/patches/bakasu-polaris.patch on BakaSU@$BAKASU_SHA..."
git -C KernelSU apply --check "$ROOT_DIR/polaris/patches/bakasu-polaris.patch"
git -C KernelSU apply "$ROOT_DIR/polaris/patches/bakasu-polaris.patch"
ln -s ../KernelSU/kernel drivers/kernelsu

echo "==> Configuring kernel..."
mkdir -p "$OUT_DIR"
cp arch/arm64/configs/polaris_hyperos_bakasu_defconfig "$OUT_DIR/.config"
export PATH="$CLANG_BIN:$GCC64_BIN:$GCC32_BIN:$PATH"

MAKE_ARGS=(
    O="$OUT_DIR"
    ARCH=arm64
    SUBARCH=arm64
    CC=clang
    CLANG_TRIPLE=aarch64-linux-gnu-
    CROSS_COMPILE=aarch64-linux-android-
    CROSS_COMPILE_ARM32=arm-linux-androideabi-
    HOSTCC=gcc
    HOSTCXX=g++
)

make "${MAKE_ARGS[@]}" olddefconfig
echo "==> Building Image.gz ($(nproc) jobs)..."
make -j"$(nproc)" "${MAKE_ARGS[@]}" Image.gz

echo "==> Assembling Image.gz-dtb..."
cat "$OUT_DIR/arch/arm64/boot/Image.gz" "$ROOT_DIR/polaris/dtb/polaris-hyperos-clean.dtb" > "$OUT_DIR/Image.gz-dtb"

echo "==> Building prio-uid-ctl..."
"$CLANG_BIN/aarch64-linux-android29-clang" -O2 -static -Wall -Wextra \
    "$ROOT_DIR/polaris/tools/prio-uid-ctl.c" -o "$OUT_DIR/prio-uid-ctl"

echo "==> Packaging AnyKernel3..."
AK3_DIR="$OUT_DIR/ak3"
rm -rf "$AK3_DIR"
git clone --depth 1 https://github.com/osm0sis/AnyKernel3.git "$AK3_DIR"
rm -rf "$AK3_DIR/.git"
cp "$ROOT_DIR/polaris/anykernel/anykernel.sh" "$AK3_DIR/anykernel.sh"
cp "$OUT_DIR/Image.gz-dtb" "$AK3_DIR/Image.gz-dtb"

DATE_TAG="$(date +%Y%m%d)"
ZIP_NAME="AK3-polaris-hyperos-4.9.276-perf-bakasu-${BAKASU_SHA}-${DATE_TAG}.zip"
(cd "$AK3_DIR" && zip -r9 "$OUT_DIR/$ZIP_NAME" ./* >/dev/null)
(cd "$OUT_DIR" && sha256sum "$ZIP_NAME" Image.gz-dtb prio-uid-ctl > SHA256SUMS.txt)

echo "==> Done! Output:"
ls -lh "$OUT_DIR/$ZIP_NAME" "$OUT_DIR/prio-uid-ctl" "$OUT_DIR/SHA256SUMS.txt"
