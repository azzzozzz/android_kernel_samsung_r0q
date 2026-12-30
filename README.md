# Galaxy S22 Snapdragon r0q

Linux 5.10.276 for SM-S901E, with BakaSU and built-in SUSFS 2.4.0. The configuration targets the existing Android 17 port and preserves the close-range behavior used by the hotspot fix.

The Samsung source was updated using Google's Android 12 / Linux 5.10 branch. Android 17 userspace does not change the kernel's Android common base. Upstream Linux 5.10.276 is the final 5.10 stable release and is end-of-life. This project makes no claim that all known vulnerabilities are fixed.

## Checkout and build

```sh
git clone --branch codex/r0q-bakasu-susfs-5.10.276 --recurse-submodules https://github.com/azzzozzz/android_kernel_samsung_r0q.git
cd android_kernel_samsung_r0q
git switch codex/r0q-bakasu-susfs-5.10.276
git submodule update --init -- BakaSU
bash build.sh prepare
bash ci/clang.sh "$PWD/work/toolchain"
CLANG_BIN="$PWD/work/toolchain/clang-r416183b/bin" bash build.sh
bash ci/package.sh
```

The full kernel source lives in `linux/`. `linux/drivers/kernelsu` links to the pinned `BakaSU/kernel` submodule. Use BakaSU's manager with this build. The previous KernelSU Next manager is not the selected manager for this integration.

GitHub Actions provides the manual **r0q BakaSU SUSFS kernel** workflow. Select this branch when running it. Build dependencies are listed in the workflow. The output is `work/out/arch/arm64/boot/Image`.

The build requires Android Clang r416183b. It checks the resolved configuration, runs 4,116 mocked close-range regression cases, and compares 403 kernel symbol versions against the saved WLAN reference. A failed comparison prevents packaging. Passing these checks does not establish boot compatibility or validate every vendor module.

## Pinned inputs

`provenance.json` records the exact Samsung, Android common, BakaSU and SUSFS commits. BakaSU is pinned to `177b01445693d697d8d0bfb03b9a07debbdd9053`. SUSFS is pinned to `276b2328194da6700bf4df0475d9a6ea76032934` from `gki-android12-5.10`.

The inherited SUSFS 2.0 patch was removed using its original source commit before applying and adapting SUSFS 2.4. The Samsung-specific merge resolutions preserve the IPC structure layout, USB changes, filesystem statistics and platform code. The current upstream close-range implementation supersedes the old standalone hotspot patch and is covered by the existing regression cases.

The old `close-range.patch` and `ipc-layout.patch` files are historical references. They are already represented in the source and must not be applied again.

## Source import

The `source-import` directory reproduces the initial source update. It combines pinned Android common revisions with the original r0q tree, applies the reviewed resolution patch, and verifies the exact final Git tree. The preparation workflow commits that complete source to the integration branch. Once the source is materialized, regular builds do not need to repeat the import.

## Validation

The local build completed successfully and all 403 WLAN checksums matched. See `VALIDATION.md` for checks performed and their limits.

## Validation limits

The output is a development ARM64 kernel Image. It is not a boot image or recovery installer. Device boot, encrypted data, Wi-Fi, hotspot, Bluetooth, camera, BakaSU privileges and SUSFS runtime behavior require testing on the target phone. Preserve a matching working boot and vendor set before device testing.

The kernel and imported changes retain their original licenses in `linux/COPYING`, `linux/LICENSES` and the BakaSU submodule.
