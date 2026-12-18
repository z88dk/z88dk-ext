#!/bin/sh
# Build host z88dk-ticks and z88dk-z80asm from the commit in
# z88dk-host.commit (next to this script).
#
# Adapted from zlfn/z80-bench tools/build-ticks.sh (3307ac3f): that script
# builds only z88dk-ticks, sparse-checks out src/ticks, src/common and
# ext/uthash, and reads tools/ticks.commit at the repository root. This
# copy also builds z88dk-z80asm, so the sparse checkout adds src/z80asm
# and the ext/lua, ext/optparse and ext/regex submodules, and the pin
# file sits beside this script. z80asm needs src/config.h; this script
# writes that header instead of running z88dk's top-level Makefile.
#
# z80-bench pins c16b712625c3379b168409a3eb003220b2a7563b (2026-10-09),
# which was 1445 commits behind z88dk master. z88dk-host.commit is
# e6a7463ff69fe7b03bc7caa6c8d8af140b4730c7, z88dk master on 2026-12-18.
#
# Usage: build-ticks.sh [PREFIX]
# PREFIX defaults to <repo>/.optshape-tools. Binaries land in PREFIX/bin.
set -eu
export GIT_TERMINAL_PROMPT=0

tool_dir=$(cd "$(dirname "$0")" && pwd)
repo=$(git -C "$tool_dir" rev-parse --show-toplevel)
prefix=${1:-${OPTSHAPE_TOOLS:-$repo/.optshape-tools}}
commit=$(tr -d '[:space:]' < "$tool_dir/z88dk-host.commit")
if ! printf '%s\n' "$commit" | grep -Eq '^[0-9a-f]{40}$'; then
	echo "build-ticks: z88dk-host.commit is not a 40-hex sha" >&2
	exit 1
fi

patches=$(ls "$tool_dir"/host-patches/*.patch 2>/dev/null || true)
stamp=$(cat "$tool_dir/z88dk-host.commit" $patches | sha256sum | cut -d' ' -f1)
bin="$prefix/bin"
if [ -x "$bin/z88dk-ticks" ] && [ -x "$bin/z88dk-z80asm" ] \
	&& [ "$(cat "$bin/.host-stamp" 2>/dev/null || true)" = "$stamp" ]; then
	echo "build-ticks: $commit already built"
	exit 0
fi

src=${OPTSHAPE_HOST_SRC:-$prefix/src/z88dk}
if [ ! -d "$src/.git" ]; then
	rm -rf "$src"
	git clone -q --filter=blob:none --no-checkout https://github.com/z88dk/z88dk "$src"
fi
git -C "$src" sparse-checkout set src/ticks src/common src/z80asm \
	ext/uthash ext/lua ext/optparse ext/regex
git -C "$src" fetch -q origin "$commit"
git -C "$src" checkout -q -f "$commit"
if [ -n "$patches" ]; then
	for patch in $patches; do
		git -C "$src" apply "$patch"
	done
fi
git -C "$src" submodule update -q --init -- \
	ext/uthash ext/lua ext/optparse ext/regex

make -C "$src/src/ticks" -j"$(nproc)" z88dk-ticks
short=$(git -C "$src" rev-parse --short=10 HEAD)
count=$(git -C "$src" rev-list --count HEAD)
day=$(date -u +%Y%m%d)
cat > "$src/src/config.h" << EOF
#define PREFIX "/usr/local/share/z88dk"
#define BINDIR "/usr/local/bin"
#define UNIX 1
#define Z88DK_VERSION "${count}-${short}-${day}"
EOF
make -C "$src/src/z80asm" -j"$(nproc)" z88dk-z80asm

mkdir -p "$bin"
cp "$src/src/ticks/z88dk-ticks" "$bin/z88dk-ticks"
cp "$src/src/z80asm/z88dk-z80asm" "$bin/z88dk-z80asm"
echo "$stamp" > "$bin/.host-stamp"
echo "build-ticks: built z88dk-ticks and z88dk-z80asm from $commit"
