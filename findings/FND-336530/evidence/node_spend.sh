#!/bin/sh
# Reach for mutant M2 (Solver's P2MR size test == 32 loosened to >= 32): the pinned
# node and the mutant, driven with version 2 programs of 32, 33 and 40 bytes:
# decodescript, a wallet payment to each, and testmempoolaccept of a spend of each;
# (spend checks only; the functional tests are in node.sh / node.log).
cd /work
SOLV=pin/src/script/solver.cpp
cp $SOLV /tmp/solver.node.orig
sha256sum $SOLV
cmake -S pin -B build-node -G Ninja -DBUILD_GUI=OFF -DBUILD_TESTS=OFF -DBUILD_BENCH=OFF -DBUILD_FUZZ_BINARY=OFF -DENABLE_IPC=OFF -DWITH_ZMQ=OFF -DENABLE_WALLET=ON -DBUILD_TX=ON -DBUILD_UTIL=ON -DBUILD_CLI=ON -DBUILD_DAEMON=ON -DBUILD_WALLET_TOOL=ON -DCMAKE_BUILD_TYPE=RelWithDebInfo > /work/build-node.log 2>&1 || { echo "configure failed"; tail -20 /work/build-node.log; exit 1; }

drive() {
  label=$1; out=/work/repro/node_spend_$label.out; : > $out
  D=/tmp/nd_$label; rm -rf $D; mkdir -p $D
  B=build-node/bin
  $B/bitcoind -regtest -datadir=$D -listen=0 -server=1 -rpcport=18555 -fallbackfee=0.0001 -printtoconsole=0 > $D/stdout 2>&1 &
  pid=$!
  cli="$B/bitcoin-cli -regtest -datadir=$D -rpcport=18555"
  for i in $(seq 90); do $cli getblockcount >/dev/null 2>&1 && break; sleep 1; done
  $cli createwallet w >/dev/null
  $cli generatetoaddress 110 $($cli getnewaddress) >/dev/null
  for len in 32 33 40; do
    prog=$(python3 -c "print('%02x' % (0x50+2) + '%02x' % $len + '42'*$len)")
    dec=$($cli decodescript $prog)
    type=$(echo "$dec" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("type"))')
    addr=$(echo "$dec" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("address"))')
    echo "== $label v2 program of $len bytes: decodescript type=$type address=$addr" >> $out
    txid=$($cli sendtoaddress $addr 1 2>&1); echo "  sendtoaddress: $(echo $txid | cut -c1-80)" >> $out
    $cli generatetoaddress 1 $($cli getnewaddress) >/dev/null
    vout=$($cli decoderawtransaction $($cli gettransaction $txid | python3 -c "import json,sys; print(json.load(sys.stdin)['hex'])") | python3 -c "import json,sys; d=json.load(sys.stdin); print([o['n'] for o in d['vout'] if o['scriptPubKey']['hex']=='$prog'][0])" 2>/dev/null)
    [ -z "$vout" ] && { echo "  no output found" >> $out; continue; }
    for wit in none one; do
      raw=$($cli createrawtransaction "[{\"txid\":\"$txid\",\"vout\":$vout}]" "[{\"$($cli getnewaddress)\":0.999}]")
      if [ $wit = one ]; then
        # add a one-item witness (a 64-byte push) by hand: marker/flag and the stack
        raw=$(python3 - "$raw" <<'EOF'
import sys
h=sys.argv[1]; b=bytes.fromhex(h)
ver=b[:4]; rest=b[4:]
# rest = vin..vout..locktime; witness goes before locktime
body=rest[:-4]; lock=rest[-4:]
print((ver+b'\x00\x01'+body+b'\x01\x40'+b'\x11'*64+lock).hex())
EOF
)
      fi
      res=$($cli testmempoolaccept "[\"$raw\"]" 2>&1 | python3 -c 'import json,sys; d=json.load(sys.stdin)[0]; print("allowed=%s reject=%s" % (d.get("allowed"), d.get("reject-reason")))' 2>&1)
      echo "  spend, witness=$wit: testmempoolaccept $res" >> $out
    done
  done
  $cli stop >/dev/null 2>&1; wait $pid 2>/dev/null
  cat $out
}

timeout 7000 cmake --build build-node -j 3 >> /work/build-node.log 2>&1 || { echo "build failed"; grep error: /work/build-node.log | head; exit 1; }
drive pin
cp /tmp/solver.node.orig $SOLV; sed -i 's/witnessprogram.size() == WITNESS_V2_P2MR_SIZE/witnessprogram.size() >= WITNESS_V2_P2MR_SIZE/' $SOLV
diff /tmp/solver.node.orig $SOLV
cmake --build build-node -j 3 >> /work/build-node.log 2>&1 && drive M2
cp /tmp/solver.node.orig $SOLV; sha256sum $SOLV
cmake --build build-node -j 3 >> /work/build-node.log 2>&1 && echo "== restored and rebuilt"
