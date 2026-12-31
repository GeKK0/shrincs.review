#!/bin/bash
# Constrói o banco de testes Verilator do Hazard3 para uma configuração, sem ccache.
set -euo pipefail
CFG=$1; DIR=$2
cd /w/hazard3/test/sim/$DIR
make -j6 CONFIG=$CFG OBJCACHE= CCACHE_DISABLE=1 > /w/build_$CFG.log 2>&1
echo "rc_$CFG=$?"
ls -la | grep -E '^-..x'
