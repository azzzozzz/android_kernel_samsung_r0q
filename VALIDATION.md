# r0q integration validation

Validated in the build workspace on 2026-12-30.

- Kernel: `5.10.276-r0q-a17`, ARM64.
- BakaSU: `177b01445693d697d8d0bfb03b9a07debbdd9053`.
- SUSFS: 2.4.0, `276b2328194da6700bf4df0475d9a6ea76032934`.
- Android Clang: r416183b, build 7284624, version 12.0.5.
- `Image` and configured in-tree modules compiled successfully with ThinLTO and CFI enabled.
- All 4,116 host close-range regression cases passed using mocked kernel primitives and UBSan.
- All 403 saved WLAN kernel-import checksums matched `Module.symvers`.
- Resolved configuration checks passed, including BakaSU, SUSFS, SELinux, encryption, module versioning and vendor hooks.
- ARM64 Image magic and embedded release validated by `ci/package.sh`.
- SUSFS implementation and BakaSU initialization symbols present in the linked kernel.
- Source hash checks passed. Local conflict-resolution changes passed `git diff --check`; imported upstream whitespace was retained.

The build was incremental after resolving Samsung/Android merge conflicts in F2FS, mremap, Binder and the Samsung verity debug counter. An empty generated firmware-loader checksum file caused one link failure; recompiling that object regenerated the checksums and the final link succeeded. No checksum reference or module version enforcement was changed to pass validation.

The source-import script verifies the complete final Linux tree against `source-import/linux-tree.txt`. The normal GitHub Actions build starts from a fresh checkout.

No target device was connected. Boot, encrypted data, Wi-Fi operation, hotspot, Bluetooth, camera, all other vendor modules, BakaSU privilege management and SUSFS runtime behavior remain untested. A matching WLAN checksum is necessary for those imports but does not prove ABI compatibility for every driver or runtime correctness.

The packaged Image is a development artifact, not a boot image or flashable recovery ZIP. Do not substitute it for a complete, device-matched installer.
