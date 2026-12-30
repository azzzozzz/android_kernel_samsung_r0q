#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
src=${1:-../overlay}
sed -n '/^static inline unsigned last_fd(/,/^int __close_fd_get_file/{ /^int __close_fd_get_file/!p; }' "$src/fs/file.c" >"$temp/function.inc"
test -s "$temp/function.inc"
cc -std=gnu11 -O1 -Wall -Wextra -Werror -fsanitize=undefined -fno-sanitize-recover=all \
 -I"$temp" -I"$src/include/uapi" host.c -o "$temp/test"
"$temp/test"
