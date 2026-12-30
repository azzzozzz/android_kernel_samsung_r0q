#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
base_linux=87f68066c4b9f840a5a123dffa3f3d613fcf96a9
android_base=bfa0f472d51916b6c6b6e06afb0293fcbe807fcb
android_target=1a83dacb829f807df81b2883709da2005a4d72e5
expected=$(cat source-import/linux-tree.txt)
actual=$(git rev-parse HEAD:linux)
if [[ "$actual" == "$expected" ]]; then
    echo 'Updated source is already materialized.'
    exit 0
fi
[[ "$actual" == "$base_linux" ]] || { echo 'Source changed since this update was prepared.'; exit 1; }
[[ -z $(git status --porcelain --untracked-files=no) ]] || { echo 'Commit or preserve local changes first.'; exit 1; }
for rev in "$android_base" "$android_target"; do
    if ! git cat-file -e "$rev^{commit}" 2>/dev/null; then
        git fetch --no-tags --depth=1 https://android.googlesource.com/kernel/common "$rev"
    fi
done
wrap_tree() {
    local tree=$1 ref=$2 root commit
    root=$(printf '040000 tree %s\tlinux\n' "$tree" | git mktree)
    commit=$(printf '%s\n' "$ref" | git -c user.name='Source import' -c user.email='source-import@users.noreply.github.com' commit-tree "$root")
    git update-ref "refs/heads/$ref" "$commit"
}
wrap_tree "$base_linux" r0q-base
wrap_tree "$(git rev-parse "$android_base^{tree}")" android-base
wrap_tree "$(git rev-parse "$android_target^{tree}")" android-target
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
status=0
git -c merge.conflictStyle=merge merge-tree --write-tree --merge-base=android-base r0q-base android-target > "$temp/merge.txt" || status=$?
[[ $status -eq 0 || $status -eq 1 ]] || { cat "$temp/merge.txt"; exit "$status"; }
merged=$(head -n 1 "$temp/merge.txt")
[[ "$merged" == "$(cat source-import/merge-tree.txt)" ]] || { echo 'Unexpected merge output. No source files were replaced.'; exit 1; }
git restore --source="$merged" --staged --worktree -- linux
gzip -dc source-import/resolution.patch.gz > "$temp/resolution.patch"
git apply --index "$temp/resolution.patch"
result=$(git write-tree)
[[ $(git rev-parse "$result:linux") == "$expected" ]] || { echo 'Updated source tree did not match the reviewed result.'; exit 1; }
echo 'Materialized and verified the complete updated kernel source.'
