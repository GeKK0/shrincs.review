#!/bin/sh
# Move 4: mutants of the lines the question points at, each built and put to the
# tests the pinned tree has, so that what those tests hold about the reader is
# measured rather than assumed.
#
#   m1  the guard that requires a challenge beside the spacing is dropped
#   m2  the divisibility clause is dropped, so any positive value is accepted
#   m3  the spacing is read but never stored
#   m4  the control: the challenge is refused whatever it is, which the tests
#       must notice
#
# Each round restores the file first, and the end of the run prints the file's
# hash so the host check can confirm it is the pinned one.
#
#   run inside the task's container, in a build slot: sh /work/scripts/mutants.sh
set -u
PIN=/work/pin
BUILD=/work/build
UNIT=$BUILD/bin/test_bitcoin
FUNC=$PIN/test/functional
ORIG=/work/harness/orig
JOBS=${JOBS:-2}
FILE=$PIN/src/chainparams.cpp

mkdir -p "$ORIG"
[ -f "$ORIG/chainparams.cpp" ] || cp "$FILE" "$ORIG/chainparams.cpp"

build() {
    cmake --build "$BUILD" -j "$JOBS" --target test_bitcoin bitcoind bitcoin-cli > /work/repro/mut4-build.log 2>&1
    echo "$?"
}

suites() {
    label="$1"
    for suite in validation_tests pow_tests versionbits_tests p2mr_tests getarg_tests argsman_tests; do
        timeout 1800 "$UNIT" --run_test="$suite" > "/work/repro/mut4-$label-$suite.log" 2>&1
        code=$?
        if [ $code -eq 0 ]; then printf '    %-20s pass\n' "$suite"
        else printf '    %-20s FAIL (exit %s): %s\n' "$suite" "$code" \
             "$(grep -m1 -i 'error\|exception' "/work/repro/mut4-$label-$suite.log" | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-90)"; fi
    done
}

functional() {
    label="$1"
    for t in feature_signet.py feature_config_args.py; do
        if [ ! -f "$FUNC/$t" ]; then printf '    %-24s not in this tree\n' "$t"; continue; fi
        timeout 2400 python3 "$FUNC/$t" --configfile "$BUILD/test/config.ini" --tmpdir "/tmp/m4-$label-$t" \
            > "/work/repro/mut4-func-$label-$t.log" 2>&1
        code=$?
        rm -rf "/tmp/m4-$label-$t"
        if [ $code -eq 0 ]; then printf '    %-24s pass\n' "$t"
        else printf '    %-24s FAIL (exit %s): %s\n' "$t" "$code" "$(tail -3 "/work/repro/mut4-func-$label-$t.log" | head -1 | cut -c1-90)"; fi
    done
}

round() {
    name="$1"
    cp "$ORIG/chainparams.cpp" "$FILE"
    python3 -I - "$FILE" "$name" <<'PY'
import io, sys
p, which = sys.argv[1], sys.argv[2]
t = io.open(p).read()
before = t
if which == "m1":
    t = t.replace("""        if (!args.IsArgSet("-signetchallenge")) {
            throw std::runtime_error("-signetblocktime needs a custom signet: set -signetchallenge.");
        }
""", "")
elif which == "m2":
    t = t.replace("if (*value <= 0 || *value > TIMESPAN || TIMESPAN % *value != 0) {",
                  "if (*value <= 0 || *value > TIMESPAN) {")
elif which == "m3":
    t = t.replace("        options.pow_target_spacing = *value;\n", "")
elif which == "m4":
    t = t.replace("""        const auto val{TryParseHex<uint8_t>(signet_challenge[0])};
        if (!val) {""", """        const auto val{TryParseHex<uint8_t>(signet_challenge[0])};
        if (true) {""")
if t == before:
    print("  the mutation did not apply")
    sys.exit(1)
io.open(p, "w").write(t)
print("  the file was changed")
PY
    [ $? -eq 0 ] || return 1
    code=$(build)
    echo "  build exit: $code"
    if [ "$code" = "0" ]; then suites "$name"; functional "$name"; else grep -m3 "error:" /work/repro/mut4-build.log | sed 's/^/    /'; fi
}

echo "=============================================================="
echo "the pinned tree, as the control"
echo "=============================================================="
cp "$ORIG/chainparams.cpp" "$FILE"
echo "  build exit: $(build)"
suites pin
functional pin

for m in m1 m2 m3 m4; do
    echo
    echo "=============================================================="
    case $m in
        m1) echo "m1: the guard requiring a challenge beside the spacing, dropped";;
        m2) echo "m2: the divisibility clause, dropped";;
        m3) echo "m3: the accepted value read but never stored";;
        m4) echo "m4: the control, a challenge refused whatever it is";;
    esac
    echo "=============================================================="
    round "$m"
done

echo
echo "=============================================================="
echo "restored"
echo "=============================================================="
cp "$ORIG/chainparams.cpp" "$FILE"
echo "  build exit after the restore: $(build)"
cd "$PIN" && echo "  src/chainparams.cpp now hashes to $(git hash-object src/chainparams.cpp 2>/dev/null || sha256sum src/chainparams.cpp | cut -c1-40)"
