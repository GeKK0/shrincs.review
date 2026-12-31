// The registration called twice on one manager with nothing cleared between,
// which is what the test harness does to the global manager after a constructor
// throws. It ends the process, so each case here is meant to be run alone and
// judged by that run's own exit status.
//
// Copied into src/test/ for the run and removed afterwards.

#include <chainparams.h>
#include <chainparamsbase.h>
#include <common/args.h>
#include <init.h>
#include <test/util/setup_common.h>
#include <util/chaintype.h>

#include <boost/test/unit_test.hpp>

#include <cstdio>
#include <string>

BOOST_AUTO_TEST_SUITE(registration_reuse_tests)

// Run alone: it is expected to end the process at the duplicate-registration
// assertion, so there is nothing after it to check.
BOOST_AUTO_TEST_CASE(registration_twice_with_nothing_cleared)
{
    ArgsManager args;
    std::printf("\n=== the registration called twice on one manager, nothing cleared between ===\n");
    std::printf("  first call: ");
    std::fflush(stdout);
    SetupServerArgs(args);
    std::printf("returned\n  second call: ");
    std::fflush(stdout);
    SetupServerArgs(args);
    std::printf("returned (so the registration tolerates it)\n");
    std::fflush(stdout);
}

// The same two calls with the clear the harness's destructor would have done.
BOOST_AUTO_TEST_CASE(registration_twice_with_a_clear_between)
{
    ArgsManager args;
    std::printf("\n=== the same two calls with a clear between them ===\n");
    SetupServerArgs(args);
    args.ClearArgs();
    SetupServerArgs(args);
    std::printf("  both returned\n");
    std::fflush(stdout);
    BOOST_CHECK(true);
}

// What a manager keeps after the registration, and what the clear takes away:
// the two counts the cascade turns on.
BOOST_AUTO_TEST_CASE(what_the_clear_takes_away)
{
    ArgsManager args;
    std::printf("\n=== what the manager holds before and after the clear ===\n");
    // An accepted pair, so that the registration returns and the two counts
    // below can be printed; a refused one throws before the first of them.
    args.ForceSetArg("-signetchallenge", "51");
    args.ForceSetArg("-signetblocktime", "150");
    SetupServerArgs(args);
    std::printf("  after the registration: -signetblocktime set? %s, the option known? %s\n",
                args.IsArgSet("-signetblocktime") ? "yes" : "no",
                args.GetHelpMessage().find("-signetblocktime") != std::string::npos ? "yes" : "no");
    args.ClearArgs();
    std::printf("  after the clear:        -signetblocktime set? %s, the option known? %s\n",
                args.IsArgSet("-signetblocktime") ? "yes" : "no",
                args.GetHelpMessage().find("-signetblocktime") != std::string::npos ? "yes" : "no");
    BOOST_CHECK(!args.IsArgSet("-signetblocktime"));
}

BOOST_AUTO_TEST_SUITE_END()
