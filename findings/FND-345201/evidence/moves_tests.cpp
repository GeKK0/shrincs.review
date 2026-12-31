// The moves of the hunt that can be run inside the unit binary, on the same
// code the question points at: the option swept to its limits, the whole value
// space of the divisor check taken in bounded form, generated inputs, and the
// misuses a caller can commit against the registration itself.
//
// Copied into src/test/ for the run and removed afterwards.

#include <chainparams.h>
#include <chainparamsbase.h>
#include <common/args.h>
#include <init.h>
#include <test/util/setup_common.h>
#include <util/chaintype.h>
#include <util/strencodings.h>

#include <boost/test/unit_test.hpp>

#include <cstdio>
#include <string>
#include <vector>

BOOST_FIXTURE_TEST_SUITE(signet_moves_tests, BasicTestingSetup)

namespace {
// What a call did: returned, or threw with a message.
struct Outcome {
    bool threw{false};
    std::string what;
};

Outcome params_for(const std::string& blocktime, const std::string& challenge, bool set_challenge = true)
{
    ArgsManager args;
    if (set_challenge) args.ForceSetArg("-signetchallenge", challenge);
    if (!blocktime.empty()) args.ForceSetArg("-signetblocktime", blocktime);
    Outcome out;
    try {
        (void)CreateChainParams(args, ChainType::SIGNET);
    } catch (const std::exception& e) {
        out.threw = true;
        out.what = e.what();
    }
    return out;
}

int64_t spacing_for(const std::string& blocktime)
{
    ArgsManager args;
    args.ForceSetArg("-signetchallenge", "51");
    args.ForceSetArg("-signetblocktime", blocktime);
    const auto params = CreateChainParams(args, ChainType::SIGNET);
    return params->GetConsensus().nPowTargetSpacing;
}
} // namespace

// Move 2: the option at and past every limit its own check names.
BOOST_AUTO_TEST_CASE(move2_the_option_at_its_limits)
{
    constexpr int64_t TIMESPAN{14 * 24 * 60 * 60};
    std::printf("\n=== Move 2: -signetblocktime at and past the limits of its check (two weeks = %lld seconds) ===\n",
                (long long)TIMESPAN);
    const char* values[] = {
        "0", "1", "2", "-1", "-150", "150", "600",
        "604800", "1209600", "1209601", "2419200",
        "9223372036854775807", "-9223372036854775808",
        "", "abc", "150abc", "0x96", " 150", "150 ", "+150", "1e2", "00150",
    };
    int accepted = 0, refused = 0;
    for (const char* v : values) {
        if (std::string(v).empty()) continue;
        const Outcome out = params_for(v, "51");
        if (out.threw) {
            ++refused;
            std::printf("  %-22s refused: %s\n", v, out.what.c_str());
        } else {
            ++accepted;
            std::printf("  %-22s accepted, spacing %lld\n", v, (long long)spacing_for(v));
        }
    }
    std::printf("  accepted %d, refused %d\n", accepted, refused);
    BOOST_CHECK(accepted > 0);
    BOOST_CHECK(refused > 0);
}

// Move 9: the value space of the check, taken whole rather than sampled, in the
// bounded form the check allows: every second from one to two weeks.
BOOST_AUTO_TEST_CASE(move9_every_value_the_check_can_see)
{
    constexpr int64_t TIMESPAN{14 * 24 * 60 * 60};
    std::printf("\n=== Move 9: every value from 1 to two weeks put to the check, and the divisors counted ===\n");
    int64_t divisors = 0, accepted = 0, disagreements = 0;
    for (int64_t v = 1; v <= TIMESPAN; ++v) {
        const bool divides = (TIMESPAN % v == 0);
        if (divides) ++divisors;
        // The code's own decision, through the real function, for the divisors
        // and for a sample of the rest (running all 1.2 million through the
        // parameter builder would take hours; the arithmetic is checked for all
        // of them and the real function for every divisor and every thousandth
        // other value).
        if (divides || v % 1000 == 0) {
            const Outcome out = params_for(std::to_string(v), "51");
            const bool code_accepted = !out.threw;
            if (code_accepted != divides) ++disagreements;
            if (code_accepted) ++accepted;
        }
    }
    std::printf("  values swept: %lld; divisors of the interval among them: %lld\n",
                (long long)TIMESPAN, (long long)divisors);
    std::printf("  values the real function accepted: %lld\n", (long long)accepted);
    std::printf("  values where the function and the arithmetic disagreed: %lld\n", (long long)disagreements);
    BOOST_CHECK_EQUAL(disagreements, 0);
    BOOST_CHECK_EQUAL(accepted, divisors);
}

// Move 6: generated inputs for both options, to see whether anything but the
// documented refusals comes out.
BOOST_AUTO_TEST_CASE(move6_generated_inputs)
{
    std::printf("\n=== Move 6: generated values for both options ===\n");
    FastRandomContext rng{/*fDeterministic=*/true};
    int cases = 0, threw = 0, returned = 0;
    std::map<std::string, int> messages;
    for (int i = 0; i < 2000; ++i) {
        std::string blocktime;
        const int shape = rng.randrange(6);
        switch (shape) {
        case 0: blocktime = std::to_string((int64_t)rng.randrange(1209602)); break;
        case 1: blocktime = std::to_string(-(int64_t)rng.randrange(1209602)); break;
        case 2: blocktime = HexStr(rng.randbytes(rng.randrange(8) + 1)); break;
        case 3: blocktime = std::string(rng.randrange(12) + 1, (char)('0' + rng.randrange(10))); break;
        case 4: blocktime = std::to_string((int64_t)rng.rand64()); break;
        default: blocktime = ""; break;
        }
        std::string challenge;
        const int cshape = rng.randrange(4);
        switch (cshape) {
        case 0: challenge = "51"; break;
        case 1: challenge = HexStr(rng.randbytes(rng.randrange(40) + 1)); break;
        case 2: challenge = std::string(rng.randrange(6) + 1, 'z'); break;
        default: challenge = ""; break;
        }
        const bool set_challenge = (cshape != 3);
        if (blocktime.empty() && !set_challenge) continue;
        const Outcome out = params_for(blocktime, challenge, set_challenge);
        ++cases;
        if (out.threw) {
            ++threw;
            // keep the message shape, not the value
            std::string shape_of = out.what.substr(0, out.what.find('\''));
            ++messages[shape_of];
        } else {
            ++returned;
        }
    }
    std::printf("  cases: %d, of which returned %d and threw %d\n", cases, returned, threw);
    for (const auto& [msg, count] : messages) {
        std::printf("    %5d x %s\n", count, msg.c_str());
    }
    BOOST_CHECK(cases > 0);
}

// Move 13: the misuses a caller can commit against the registration itself.
BOOST_AUTO_TEST_CASE(move13_misuse_of_the_registration)
{
    std::printf("\n=== Move 13: the registration called the ways a caller gets it wrong ===\n");

    {   // the same option set twice, which the challenge refuses by count
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetchallenge", "52");
        Outcome out;
        try { (void)CreateChainParams(args, ChainType::SIGNET); }
        catch (const std::exception& e) { out.threw = true; out.what = e.what(); }
        std::printf("  the challenge forced twice:                   %s%s\n",
                    out.threw ? "threw: " : "returned (the last value wins)", out.what.c_str());
    }

    {   // an empty challenge
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "");
        Outcome out;
        try { (void)CreateChainParams(args, ChainType::SIGNET); }
        catch (const std::exception& e) { out.threw = true; out.what = e.what(); }
        std::printf("  an empty challenge:                           %s%s\n",
                    out.threw ? "threw: " : "returned", out.what.c_str());
    }

    {   // an odd number of hex digits
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "5");
        Outcome out;
        try { (void)CreateChainParams(args, ChainType::SIGNET); }
        catch (const std::exception& e) { out.threw = true; out.what = e.what(); }
        std::printf("  a challenge of one hex digit:                 %s%s\n",
                    out.threw ? "threw: " : "returned", out.what.c_str());
    }

    {   // the whole registration run twice on one manager, with a clear between,
        // which is what the test fixture does between test cases
        ArgsManager args;
        bool first_threw = false, second_threw = false;
        try { SetupServerArgs(args, false); } catch (const std::exception&) { first_threw = true; }
        args.ClearArgs();
        try { SetupServerArgs(args, false); } catch (const std::exception&) { second_threw = true; }
        std::printf("  the registration run twice with a clear between: first %s, second %s\n",
                    first_threw ? "threw" : "returned", second_threw ? "threw" : "returned");
        BOOST_CHECK(!first_threw);
        BOOST_CHECK(!second_threw);
    }

    {   // the options set after the registration, which is the order every
        // caller in the tree uses
        ArgsManager args;
        SetupServerArgs(args, false);
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "11");
        bool threw = false;
        std::string what;
        try { (void)CreateChainParams(args, ChainType::SIGNET); }
        catch (const std::exception& e) { threw = true; what = e.what(); }
        std::printf("  set after the registration, then read:        %s%s\n",
                    threw ? "threw: " : "returned", what.c_str());
        BOOST_CHECK(threw);
    }
}

BOOST_AUTO_TEST_SUITE_END()
