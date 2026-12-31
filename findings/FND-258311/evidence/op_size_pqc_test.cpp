
// Added by this investigation (not part of the pin): does OP_SIZE report the true
// length of a stack element larger than MAX_SCRIPT_ELEMENT_SIZE inside a 0xc2
// (P2MR_PQC) leaf, the pattern the pinned channel notes use to bound a signature's
// length?  Runs EvalScript directly, so no signature and no Merkle proof is needed.
BOOST_AUTO_TEST_CASE(op_size_over_520_in_pqc_leaf)
{
    const BaseSignatureChecker checker;
    const auto run{[&checker](size_t len, SigVersion sigversion) {
        std::vector<std::vector<unsigned char>> stack{std::vector<unsigned char>(len, 0x11)};
        const CScript script{CScript() << OP_SIZE << static_cast<int64_t>(len) << OP_EQUALVERIFY};
        ScriptExecutionData execdata;
        execdata.m_tapleaf_hash_init = true;
        execdata.m_validation_weight_left_init = true;
        execdata.m_validation_weight_left = 100000;
        ScriptError err{SCRIPT_ERR_UNKNOWN_ERROR};
        const bool ok{EvalScript(stack, script, SCRIPT_VERIFY_P2MR, checker, sigversion, execdata, &err)};
        BOOST_TEST_MESSAGE("len=" << len << " ok=" << ok << " err=" << ScriptErrorString(err));
        return ok;
    }};

    // Control: at and below the legacy 520-byte element limit OP_SIZE is right.
    BOOST_CHECK(run(1, SigVersion::P2MR_PQC));
    BOOST_CHECK(run(519, SigVersion::P2MR_PQC));
    BOOST_CHECK(run(520, SigVersion::P2MR_PQC));
    // The case the notes rely on: lengths above 520, up to the PQC ceiling.
    BOOST_CHECK(run(521, SigVersion::P2MR_PQC));
    BOOST_CHECK(run(549, SigVersion::P2MR_PQC));   // derived-key signature, one_time_key.py
    BOOST_CHECK(run(660, SigVersion::P2MR_PQC));   // K in the channel notes
    BOOST_CHECK(run(854, SigVersion::P2MR_PQC));   // U in the channel notes
    BOOST_CHECK(run(5777, SigVersion::P2MR_PQC));  // stateless SHRINCS signature
    BOOST_CHECK(run(MAX_P2MR_PQC_SCRIPT_ELEMENT_SIZE, SigVersion::P2MR_PQC));
}
