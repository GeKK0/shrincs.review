// The question of this lease, asked of the running code: is the argument
// manager handed to SetupServerArgs guaranteed to carry no signet options, or
// can a caller that reuses one make the registration throw?
//
// Each case here builds an argument manager the way some caller could, calls
// SetupServerArgs on it, and reports what came back. The cases with no signet
// option are the controls: they must not throw, or a throw would say nothing
// about the signet options.
//
// This file is copied into src/test/ for the run and removed afterwards; the
// pinned tree is restored and its bytes checked.

#include <common/args.h>
#include <init.h>
#include <util/chaintype.h>
#include <chainparams.h>
#include <chainparamsbase.h>

#include <boost/test/unit_test.hpp>

#include <cstdio>
#include <string>

BOOST_AUTO_TEST_SUITE(signet_reuse_tests)

namespace {
// What a call to SetupServerArgs on this manager did: either it returned, or it
// threw, and then with what message.
struct Outcome {
    bool threw{false};
    std::string what;
};

Outcome setup_on(ArgsManager& args)
{
    Outcome out;
    try {
        SetupServerArgs(args, /*can_listen_ipc=*/false);
    } catch (const std::exception& e) {
        out.threw = true;
        out.what = e.what();
    }
    return out;
}

void report(const char* name, const Outcome& out)
{
    std::printf("  %-54s %s%s%s\n", name,
                out.threw ? "threw: " : "returned",
                out.threw ? out.what.c_str() : "",
                "");
}
} // namespace

BOOST_AUTO_TEST_CASE(setup_server_args_on_a_reused_manager)
{
    std::printf("\n=== SetupServerArgs on argument managers a caller could hand it ===\n");

    {   // 1. the control: nothing set, which is what the three callers in the
        // tree pass today
        ArgsManager args;
        const Outcome out = setup_on(args);
        report("1. a fresh manager (control)", out);
        BOOST_CHECK(!out.threw);
    }

    {   // 2. the control for the shape: a manager carrying options that are not
        // signet options, as the GUI test main forces before its fixtures run
        ArgsManager args;
        args.ForceSetArg("-listen", "0");
        args.ForceSetArg("-discover", "0");
        args.ForceSetArg("-datadir", "/tmp");
        const Outcome out = setup_on(args);
        report("2. non-signet options forced (control)", out);
        BOOST_CHECK(!out.threw);
    }

    {   // 3. a spacing the divisibility check accepts, with the challenge the
        // option requires
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "150");
        const Outcome out = setup_on(args);
        report("3. -signetchallenge=51 with -signetblocktime=150", out);
        BOOST_CHECK(!out.threw);
    }

    {   // 3b. the same spacing with no challenge, which the option refuses
        ArgsManager args;
        args.ForceSetArg("-signetblocktime", "150");
        const Outcome out = setup_on(args);
        report("3b. -signetblocktime=150 with no challenge", out);
        BOOST_CHECK(out.threw);
    }

    {   // 4. the question's own case: a spacing the check refuses
        ArgsManager args;
        args.ForceSetArg("-signetblocktime", "11");
        const Outcome out = setup_on(args);
        report("4. -signetblocktime=11, which does not divide it", out);
        BOOST_CHECK(out.threw);
    }

    {   // 5. the same with a challenge beside it, since the challenge is read first
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "11");
        const Outcome out = setup_on(args);
        report("5. -signetchallenge=51 with -signetblocktime=11", out);
        BOOST_CHECK(out.threw);
    }

    {   // 6. a challenge that is not hex
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "zz");
        const Outcome out = setup_on(args);
        report("6. -signetchallenge=zz, which is not hex", out);
        BOOST_CHECK(out.threw);
    }

    {   // 7. zero, which the check divides by
        ArgsManager args;
        args.ForceSetArg("-signetblocktime", "0");
        const Outcome out = setup_on(args);
        report("7. -signetblocktime=0", out);
    }

    {   // 8. a negative spacing
        ArgsManager args;
        args.ForceSetArg("-signetblocktime", "-1");
        const Outcome out = setup_on(args);
        report("8. -signetblocktime=-1", out);
    }

    {   // 9. the option set but with no signet selected at all: the registration
        // builds the signet parameters whatever chain the caller is on
        ArgsManager args;
        args.ForceSetArg("-chain", "main");
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "11");
        const Outcome out = setup_on(args);
        report("9. -chain=main with a custom signet that is refused", out);
        BOOST_CHECK(out.threw);
    }

    {   // 9b. not a signet option at all: the first of the five calls is for
        // mainnet and reads the deployment options, so a reused manager can
        // throw there too
        ArgsManager args;
        args.ForceSetArg("-vbparams", "nonsense");
        const Outcome out = setup_on(args);
        report("9b. -vbparams=nonsense, read by the mainnet call", out);
        BOOST_CHECK(out.threw);
    }

    {   // 9c. the fork's own deployment option, same path
        ArgsManager args;
        args.ForceSetArg("-testp2mrtripwirekey", "ff");
        const Outcome out = setup_on(args);
        report("9c. -testp2mrtripwirekey=ff, two bytes short of 66", out);
        BOOST_CHECK(out.threw);
    }

    {   // 9d. a height option of the same family
        ArgsManager args;
        args.ForceSetArg("-testactivationheight", "segwit@notanumber");
        const Outcome out = setup_on(args);
        report("9d. -testactivationheight=segwit@notanumber", out);
        BOOST_CHECK(out.threw);
    }

    {   // 10. what the same manager does if the caller clears it first, which is
        // what the unit-test fixture's destructor does
        ArgsManager args;
        args.ForceSetArg("-signetblocktime", "11");
        args.ClearArgs();
        const Outcome out = setup_on(args);
        report("10. the same manager cleared before the call", out);
        BOOST_CHECK(!out.threw);
    }

    std::printf("\n=== and what CreateChainParams(SIGNET) alone does with the same managers ===\n");
    {
        ArgsManager args;
        bool threw = false;
        std::string what;
        try {
            (void)CreateChainParams(args, ChainType::SIGNET);
        } catch (const std::exception& e) { threw = true; what = e.what(); }
        std::printf("  %-54s %s%s\n", "a fresh manager (control)", threw ? "threw: " : "returned", what.c_str());
        BOOST_CHECK(!threw);
    }
    {
        ArgsManager args;
        args.ForceSetArg("-signetblocktime", "11");
        bool threw = false;
        std::string what;
        try {
            (void)CreateChainParams(args, ChainType::SIGNET);
        } catch (const std::exception& e) { threw = true; what = e.what(); }
        std::printf("  %-54s %s%s\n", "-signetblocktime=11", threw ? "threw: " : "returned", what.c_str());
        BOOST_CHECK(threw);
    }
}

BOOST_AUTO_TEST_SUITE_END()
