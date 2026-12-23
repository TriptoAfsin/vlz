#!/bin/sh
# Pack the complete corresponding source of a VLZ release (GPL section 3 / GPLv3 section 6): this repository plus the
# source archive of every dependency the prebuilt contribs were made from. Their patches are in contrib/src.
#   source-bundle.sh <version> <output folder>     (Linux, needs curl, make, git and a mingw toolchain on PATH)
set -e
version=$1; out=$(mkdir -p "$2" && cd "$2" && pwd)
root=$(cd "$(dirname "$0")/../../.." && pwd)
work=$(mktemp -d)
for host in x86_64-w64-mingw32 aarch64-w64-mingw32; do
    # each architecture enables a slightly different set of libraries
    mkdir -p "$work/$host" && cd "$work/$host"
    "$root/contrib/bootstrap" --host="$host" --prefix="$work/prefix-$host"
    # dozens of servers: retry, keeping what's already here; the last try has to succeed
    make -j8 -k fetch || make -j4 -k fetch || make fetch
done
cd "$root"
git archive --prefix="vlz-$version/" -o "$work/vlz.tar" HEAD
mkdir -p "$work/add/vlz-$version/contrib"
cp -r contrib/tarballs "$work/add/vlz-$version/contrib/"
rm -f "$work/add/vlz-$version/contrib/tarballs/"libdvdcss* # not in VLZ
tar -rf "$work/vlz.tar" -C "$work/add" "vlz-$version"
mv "$work/vlz.tar" "$out/VLZ-$version-source.tar"
ls -la "$out/VLZ-$version-source.tar"
rm -rf "$work"
