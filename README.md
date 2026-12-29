# Galaxy S22 Snapdragon · r0q

Linux 5.10.226 for SM-S901E with Android 17 compatibility patches and built-in KernelSU Next v3.4.2. This is a source project. No device partitions are written.

## Checkout

```sh
git clone --recurse-submodules https://github.com/azzzozzz/android_kernel_samsung_r0q.git
cd android_kernel_samsung_r0q
bash build.sh prepare
```

The kernel lives in linux/. The drivers/kernelsu link inside it points to the pinned KernelSU-Next submodule. Use Git to include the submodule. GitHub ZIP downloads omit its contents.

## Provenance

* [FYG1 source](https://github.com/BruhDudeWew/android_kernel_samsung_r0q/tree/496f23f93e29591439fa4ca087b1011bb143cae2)
* [KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next/tree/4c706b5938665866ebe16944a481a7b91e3396af)
* [Original r0q build recipe](https://github.com/azzzozzz/r0q-kernel/tree/1f27312fcf58c38b1927f33865ac3f7d3eedcab0)

The close_range and IPC layout patches are already applied. The r0q_a17_defconfig selects KSU. The kernel retains its original licensing under linux/COPYING and linux/LICENSES. The scripts and Android compatibility patches are GPL-2.0-only.
