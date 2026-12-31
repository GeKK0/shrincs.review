cd /work/vein3/b; export CC="ccache gcc" CXX="ccache g++"
[ -d binutils-2.42 ] || tar xf /usr/src/binutils/binutils-2.42.tar.xz
[ -d gdbsrc ] || { mkdir gdbsrc; tar xf /usr/src/gdb.tar.xz -C gdbsrc --strip-components=1; }
t=msp430-elf; P=/work/vein3/b/i-$t
mkdir -p bu-$t && cd bu-$t && ../binutils-2.42/configure --target=$t --prefix=$P --disable-nls --disable-gprof --disable-gprofng --disable-gdb --disable-sim > c.log 2>&1 && make -j2 MAKEINFO=true all-gas all-ld all-binutils > m.log 2>&1 && make MAKEINFO=true install-gas install-ld install-binutils > i.log 2>&1; echo binutils $? $(date +%H:%M) >> ../built.txt
cd ../o-$t; ln -sf $P/bin/$t-as gcc/as; PATH=$P/bin:$PATH make -j2 all-target-libgcc > lg.log 2>&1; echo libgcc $? $(date +%H:%M) >> ../built.txt
cd ..; mkdir -p sim-$t && cd sim-$t && ../gdbsrc/configure --target=$t --disable-gdb --disable-nls --disable-gdbserver --disable-werror > c.log 2>&1 && make -j2 MAKEINFO=true all-sim > m.log 2>&1; echo sim $? $(date +%H:%M) >> ../built.txt
