#!/usr/bin/env bash
set -euo pipefail
base=$(cd "$(dirname "$0")" && pwd)
cd "$base"
die(){ echo "$*" >&2; exit 1; }
[[ ${1:-build} == prepare || ${1:-build} == build ]] || die 'Use prepare or build'
[[ ${TARGET_CODENAME:-r0q} == r0q ]] || die 'Only r0q is supported'
src="$base/linux"
out="$base/work/out"
root_commit=177b01445693d697d8d0bfb03b9a07debbdd9053
if [[ ! -e BakaSU/.git ]]; then git submodule update --init -- BakaSU; fi
[[ $(git -C BakaSU rev-parse HEAD) == "$root_commit" ]] || die 'BakaSU pin mismatch'
[[ "$src/drivers/kernelsu" -ef "$base/BakaSU/kernel" && -f "$src/drivers/kernelsu/Kconfig" ]] || die 'Invalid driver link'
grep -q '^CONFIG_KSU=y$' "$src/arch/arm64/configs/r0q_a17_defconfig"
python3 verify.py source "$src"
bash tests/check.sh "$src"
if [[ ${1:-build} == prepare ]]; then echo "Ready: $src"; exit 0; fi
if [[ -n ${CLANG_BIN:-} ]]; then export PATH="$CLANG_BIN:$PATH"; fi
for bin in clang ld.lld llvm-ar llvm-nm llvm-objcopy aarch64-linux-gnu-as flex bison bc; do
    command -v "$bin" >/dev/null || die "Missing tool: $bin"
done
ccver=$(clang --version)
[[ $ccver == *r416183b* ]] || die 'Use Android clang r416183b from the working build.'
export ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu-
export VARIANTS=gki MSM_ARCH=waipio ANDROID_MAJOR_VERSION=s PLATFORM_VERSION=12
export LOCALVERSION=''
unset KBUILD_MIXED_TREE KCONFIG_CONFIG GOOGLE_BRANCH KMI_GENERATION
mkdir -p "$out"
runmake(){ make -C "$src" O="$out" -j"${JOBS:-4}" "$@"; }
runmake r0q_a17_defconfig
python3 verify.py config "$out/.config"
runmake Image modules 2>&1 | tee "$base/work/build.log"
test -s "$out/arch/arm64/boot/Image"
grep -q '^5\.10\.276-r0q-a17' "$out/include/config/kernel.release"
python3 verify.py crc "$out/Module.symvers" | tee "$base/work/wlan-check.log"
echo 'Development Image only. No vendor compatibility or boot validation.'
