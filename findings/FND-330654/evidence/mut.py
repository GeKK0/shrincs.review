# Write a mutant of the pinned src/crypto/shrincs.cpp (blob 50daa127) to the target path.
# kind=drop <pos> <bit>: ignore one pubkey bit (the mutant never sees it set).
# kind=trunc: bind only the first 201 message bytes.
# kind=len: bind the 8-byte big-endian message length instead of the message content.
import sys
kind = sys.argv[1]
src = open("/work/hs/src/crypto/shrincs.cpp").read()
anchor = "    if (pubkey.size() != PUBKEY_SIZE) return false;\n"
assert src.count(anchor) == 1, "anchor not unique"
if kind == "len":
    out = src.replace(
        "    inner_hasher.Write(sf_root.data(), N).Write(message.data(), message.size()).Finalize(inner);",
        "    unsigned char mlen[8]; WriteBE64(mlen, message.size());\n"
        "    inner_hasher.Write(sf_root.data(), N).Write(mlen, sizeof(mlen)).Finalize(inner);")
    assert out != src, "stateless message write not found"
    out = out.replace(
        "    inner_hasher.Write(sl_root.data(), N).Write(message.data(), message.size()).Finalize(inner);",
        "    unsigned char mlen[8]; WriteBE64(mlen, message.size());\n"
        "    inner_hasher.Write(sl_root.data(), N).Write(mlen, sizeof(mlen)).Finalize(inner);")
    assert out != src, "stateful message write not found"
    open(sys.argv[2], "w").write(out)
    sys.exit(0)
if kind == "drop":
    pos, bit = int(sys.argv[2]), int(sys.argv[3])
    ins = ("    unsigned char pm[PUBKEY_SIZE];\n"
           "    std::copy(pubkey.begin(), pubkey.end(), pm);\n"
           "    pm[%d] &= ~static_cast<unsigned char>(1u << %d);\n"
           "    pubkey = std::span<const unsigned char>(pm, PUBKEY_SIZE);\n" % (pos, bit))
elif kind == "trunc":
    ins = "    if (message.size() > 201) message = message.first(201);\n"
else:
    raise SystemExit("unknown kind " + kind)
open(sys.argv[-1], "w").write(src.replace(anchor, anchor + ins))
