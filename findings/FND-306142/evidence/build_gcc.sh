#!/bin/bash
# usage: build.sh target...
S=/work/vein3/b/gcc-14.2.0
export CC="ccache gcc" CXX="ccache g++" CFLAGS="-O1" CXXFLAGS="-O1"
for t in "$@"; do
  mkdir -p /work/vein3/b/o-$t && cd /work/vein3/b/o-$t || exit 1
  [ -f Makefile ] || $S/configure --target=$t --enable-languages=c --disable-nls --disable-shared --disable-threads --disable-libssp --disable-libquadmath --disable-libgomp --disable-bootstrap --without-headers --with-newlib --enable-obsolete --disable-lto --prefix=/work/vein3/b/i-$t > cfg.log 2>&1
  make -j3 all-gcc > mk.log 2>&1; echo "$t rc=$? $(date +%H:%M)" >> ../built.txt
done
