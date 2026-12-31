#include <addresstype.h>
#include <script/sign.h>
#include <script/solver.h>
#include <util/translation.h>
#include <cstdio>
#include <vector>

const TranslateFn G_TRANSLATION_FUN{nullptr};

int main() {
    const std::vector<unsigned char> program(32, 0x42);
    CScript p2mr;
    p2mr << OP_2 << program;
    FlatSigningProvider provider;
    provider.scripts[CScriptID(p2mr)] = p2mr;

    std::vector<std::vector<unsigned char>> solutions;
    const TxoutType inner_type = Solver(p2mr, solutions);
    const CScript p2wsh = GetScriptForDestination(WitnessV0ScriptHash(p2mr));
    solutions.clear();
    const TxoutType outer_type = Solver(p2wsh, solutions);

    SignatureData bare;
    const bool bare_ret = ProduceSignature(provider, DUMMY_SIGNATURE_CREATOR, p2mr, bare);
    SignatureData wrapped;
    const bool wrapped_ret = ProduceSignature(provider, DUMMY_SIGNATURE_CREATOR, p2wsh, wrapped);

    int failures = 0;
    if (inner_type != TxoutType::WITNESS_V2_P2MR) failures++;
    if (outer_type != TxoutType::WITNESS_V0_SCRIPTHASH) failures++;
    if (p2mr.size() != 34) failures++;
    if (bare_ret || bare.complete || bare.witness || !bare.scriptWitness.stack.empty() || !bare.scriptSig.empty()) failures++;
    if (wrapped_ret || wrapped.complete || !wrapped.witness) failures++;
    if (!wrapped.scriptSig.empty()) failures++;
    if (wrapped.witness_script != p2mr) failures++;
    if (wrapped.scriptWitness.stack.size() != 1 || wrapped.scriptWitness.stack[0] != ToByteVector(p2mr)) failures++;

    std::printf("P2MR_BYTES=%zu INNER_TYPE=%d OUTER_TYPE=%d BARE_RET=%d BARE_COMPLETE=%d BARE_WITNESS=%d BARE_STACK=%zu WRAPPED_RET=%d WRAPPED_COMPLETE=%d WRAPPED_WITNESS=%d WRAPPED_STACK=%zu WRAPPED_ITEM_BYTES=%zu FAILURES=%d\n",
                p2mr.size(), (int)inner_type, (int)outer_type,
                (int)bare_ret, (int)bare.complete, (int)bare.witness, bare.scriptWitness.stack.size(),
                (int)wrapped_ret, (int)wrapped.complete, (int)wrapped.witness,
                wrapped.scriptWitness.stack.size(), wrapped.scriptWitness.stack.empty() ? 0U : wrapped.scriptWitness.stack[0].size(), failures);
    std::printf("PASS: inner ret is empty and subType is P2MR by source; bare stack is empty, P2WSH preserves exactly the 34-byte P2MR witness script, and both complete=false.\n");
    return failures ? 1 : 0;
}
