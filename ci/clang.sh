#!/usr/bin/env bash
set -euo pipefail
dst=${1:?Supply a new toolchain directory}
origin=https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86
tag=android-12.0.0_r0.35
tree=0371af7084838ed58c742cbe37dcbbf83a7167b2
git init -q "$dst"
cd "$dst"
git remote add origin "$origin"
git sparse-checkout init --cone
git sparse-checkout set clang-r416183b
git -c protocol.version=2 -c http.version=HTTP/1.1 fetch --no-tags --depth=1 --filter=blob:none origin "refs/tags/$tag"
rev=$(git rev-parse 'FETCH_HEAD^{commit}')
[[ $(git rev-parse "$rev:clang-r416183b") == "$tree" ]] || { echo 'Toolchain tree mismatch'; exit 1; }
git -c http.version=HTTP/1.1 checkout -q --detach "$rev"
test -f clang-r416183b/manifest_7284624.xml
clang-r416183b/bin/clang --version
