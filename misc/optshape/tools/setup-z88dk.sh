#!/bin/sh
# Lay out a z88dk root inside the workspace so optshape can call zcc and
# link math32 without a host build of the whole tree.
#
#   <root>/bin/zcc
#       shell shim: docker run --rm -u uid:gid -v <workspace>:<workspace>
#       -w "$PWD" "$Z88DK_IMAGE" zcc "$@"
#   <root>/lib/clibs/math32*.lib
#       copied out of the image (object libraries, not host executables)
#   <root>/libsrc/math/float/math32/newlibfiles_*.lst
#       copied when the image still ships those lists
#
# z88dk_root() is the parent of the directory that contains zcc, so this
# layout satisfies z88dk_root() and has_math32() with no runner change.
# z88dk-ticks and z88dk-z80asm are host binaries from build-ticks.sh and
# are expected in the same bin directory; this script does not build them.
#
# Usage: setup-z88dk.sh [TOOLS_ROOT]
set -eu

tool_dir=$(cd "$(dirname "$0")" && pwd)
repo=$(git -C "$tool_dir" rev-parse --show-toplevel)
ws=${GITHUB_WORKSPACE:-$repo}
image=${Z88DK_IMAGE:-z88dk/z88dk:latest}
root=${1:-${OPTSHAPE_TOOLS:-$ws/.optshape-tools}}

mkdir -p "$root/bin" "$root/lib/clibs"

# The workspace path and the default image are fixed into the shim. A
# later Z88DK_IMAGE in the environment still overrides the image name.
cat > "$root/bin/zcc" << EOF
#!/bin/sh
set -eu
ws='$ws'
exec docker run --rm -u "\$(id -u):\$(id -g)" -v "\$ws:\$ws" -w "\$PWD" "\${Z88DK_IMAGE:-$image}" zcc "\$@"
EOF
chmod +x "$root/bin/zcc"

if ! command -v docker >/dev/null 2>&1; then
	echo "setup-z88dk: docker is not available; the zcc shim was written but math32 libraries were not extracted" >&2
	exit 1
fi

docker run --rm -u "$(id -u):$(id -g)" -v "$ws:$ws" "$image" \
	sh -c 'cp -a /opt/z88dk/lib/clibs/math32*.lib "$1/lib/clibs/"
		if ls /opt/z88dk/libsrc/math/float/math32/newlibfiles_*.lst >/dev/null 2>&1; then
			mkdir -p "$1/libsrc/math/float/math32"
			cp -a /opt/z88dk/libsrc/math/float/math32/newlibfiles_*.lst "$1/libsrc/math/float/math32/"
		fi' sh "$root"

found=0
for lib in "$root/lib/clibs"/math32*.lib; do
	if [ -f "$lib" ]; then
		found=1
	fi
done
if [ "$found" -ne 1 ]; then
	echo "setup-z88dk: $image has no /opt/z88dk/lib/clibs/math32*.lib" >&2
	exit 1
fi

echo "setup-z88dk: zcc shim and math32 libraries in $root"
