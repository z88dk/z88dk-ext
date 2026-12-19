#!/bin/sh
# Lay out a z88dk root inside the workspace so optshape can call zcc
# without a host build of the whole tree.
#
#   <root>/bin/{zcc,z88dk-sccz80,z88dk-80cc,z88dk-zsdcc}
#       shell shims: docker run --rm -u uid:gid -v <workspace>:<workspace>
#       -w "$PWD" "$Z88DK_IMAGE" <tool> "$@"
#
# z88dk_root() is the parent of the directory that contains zcc, so this
# layout satisfies z88dk_root() with no runner change.
# The three backends are the same image entry points. prove probes them
# by name, and they are not installed on the host.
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

mkdir -p "$root/bin"

# The workspace path and the default image are fixed into each shim. A
# later Z88DK_IMAGE in the environment still overrides the image name.
for tool in zcc z88dk-sccz80 z88dk-80cc z88dk-zsdcc; do
	cat > "$root/bin/$tool" << EOF
#!/bin/sh
set -eu
ws='$ws'
exec docker run --rm -u "\$(id -u):\$(id -g)" -v "\$ws:\$ws" -w "\$PWD" "\${Z88DK_IMAGE:-$image}" $tool "\$@"
EOF
	chmod +x "$root/bin/$tool"
done

echo "setup-z88dk: compiler shims in $root"
