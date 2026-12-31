# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
#!/bin/sh
# feature_tapscript_c2.py and pq_script_assets.json at the pin and at later heads of bitcoin-hashstone/bitcoin.
cd "$1" || exit 1
for b in hashstone-rest hashstone-c2 hashstone; do
  git fetch -q --depth 1 https://github.com/bitcoin-hashstone/bitcoin "refs/heads/${b}:refs/remotes/o/${b}" 2>&1 | tail -1
done
echo "# feature_tapscript_c2.py and pq_script_assets.json at later heads of bitcoin-hashstone/bitcoin, against the pin b469e9c9"
for r in HEAD o/hashstone-rest o/hashstone-c2 o/hashstone; do
  sha=$(git rev-parse --short "${r}" 2>/dev/null) || { echo "${r}: not fetched"; continue; }
  f=$(git rev-parse "${r}:test/functional/feature_tapscript_c2.py" 2>/dev/null) || { echo "${r} (${sha}): no feature_tapscript_c2.py"; continue; }
  v=$(git rev-parse "${r}:src/test/data/pq_script_assets.json" 2>/dev/null || echo none)
  t=$(git show "${r}:test/functional/feature_tapscript_c2.py")
  rows=$(printf '%s\n' "$t" | grep -c -E 'attempt\("minimal(not)?if"')
  pos=$(printf '%s\n' "$t" | grep -E 'attempt\("minimal(not)?if"' | grep -c -E '\[b"\\x01"\], None|\[b""\], None')
  notif=$(printf '%s\n' "$t" | grep -c -E 'OP_NOTIF|0x64\)')
  echo "${r} (${sha}): test blob ${f}, vectors blob ${v}; minimal-IF rows ${rows}, of them succeeding with 0x01 or empty ${pos}; lines naming OP_NOTIF ${notif}"
done
