#include <addresstype.h>
#include <key_io.h>
#include <script/descriptor.h>
#include <script/script.h>
#include <script/signingprovider.h>
#include <test/util/setup_common.h>
#include <boost/test/unit_test.hpp>

#include <string>
#include <vector>

BOOST_FIXTURE_TEST_SUITE(infer_non_top_addr_tests, BasicTestingSetup)

BOOST_AUTO_TEST_CASE(p2sh_wrapped_p2mr_infers_parseable_top_level_addr)
{
    for (unsigned char seed : {uint8_t{0x00}, uint8_t{0x42}, uint8_t{0xff}}) {
        std::vector<unsigned char> prog(32, seed);
        CScript redeem = CScript() << OP_2 << prog;
        CScript spk = GetScriptForDestination(ScriptHash(redeem));
        FlatSigningProvider provider;
        provider.scripts[CScriptID(redeem)] = redeem;

        auto desc = InferDescriptor(spk, provider);
        BOOST_REQUIRE(desc);
        const std::string s = desc->ToString();
        BOOST_TEST_MESSAGE("InferDescriptor result: " + s);
        BOOST_CHECK_MESSAGE(s.rfind("sh(addr(", 0) == std::string::npos && s.rfind("addr(", 0) == 0,
                            "expected top-level addr() for P2SH-wrapped OP_2 32B, got: " + s);

        FlatSigningProvider parsed_keys;
        std::string parse_error;
        auto parsed = Parse(s, parsed_keys, parse_error, true);
        BOOST_CHECK_MESSAGE(!parsed.empty() && parse_error.empty(),
                            "InferDescriptor output did not re-parse with Parse(): error=" + parse_error + " string=" + s);
        if (!parsed.empty()) {
            BOOST_CHECK_EQUAL(parsed[0]->ToString(), s);
        }
    }

    std::vector<unsigned char> prog(32, 0x42);
    CScript redeem = CScript() << OP_2 << prog;
    const std::string literal = "sh(addr(" + EncodeDestination(ScriptHash(redeem)) + "))";
    FlatSigningProvider pk2;
    std::string err2;
    auto badp = Parse(literal, pk2, err2, false);
    BOOST_CHECK(badp.empty());
    BOOST_CHECK_MESSAGE(err2.find("top level") != std::string::npos, "unexpected parser error: " + err2);
}

BOOST_AUTO_TEST_SUITE_END()
