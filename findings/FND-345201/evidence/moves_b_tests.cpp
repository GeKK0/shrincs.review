// The rest of the hunt that runs inside the unit binary: the same question put
// to the other four chains' readers, the registration under threads, and the
// ported findings looked for in this tree.
//
// Copied into src/test/ for the run and removed afterwards.

#include <chainparams.h>
#include <chainparamsbase.h>
#include <common/args.h>
#include <init.h>
#include <test/util/setup_common.h>
#include <util/chaintype.h>

#include <boost/test/unit_test.hpp>

#include <atomic>
#include <cstdio>
#include <string>
#include <thread>
#include <vector>

BOOST_FIXTURE_TEST_SUITE(signet_moves_b_tests, BasicTestingSetup)

namespace {
struct Outcome {
    bool threw{false};
    std::string what;
};

Outcome params_on(ArgsManager& args, ChainType chain)
{
    Outcome out;
    try {
        (void)CreateChainParams(args, chain);
    } catch (const std::exception& e) {
        out.threw = true;
        out.what = e.what();
    }
    return out;
}

const char* chain_name(ChainType c)
{
    switch (c) {
    case ChainType::MAIN: return "main";
    case ChainType::TESTNET: return "testnet";
    case ChainType::TESTNET4: return "testnet4";
    case ChainType::SIGNET: return "signet";
    case ChainType::REGTEST: return "regtest";
    }
    return "?";
}
} // namespace

// Move 5: the same question asked of the four other readers in the same tree,
// which are the other implementations of "read the options for a chain".
BOOST_AUTO_TEST_CASE(move5_the_same_question_of_every_chain)
{
    std::printf("\n=== Move 5: a reused manager put to each chain's own reader ===\n");
    const ChainType chains[] = {ChainType::MAIN, ChainType::TESTNET, ChainType::TESTNET4,
                                ChainType::SIGNET, ChainType::REGTEST};

    std::printf("  with a malformed deployment option, which every reader reads:\n");
    for (ChainType c : chains) {
        ArgsManager args;
        args.ForceSetArg("-vbparams", "nonsense");
        const Outcome out = params_on(args, c);
        std::printf("    %-9s %s%s\n", chain_name(c), out.threw ? "threw: " : "returned", out.what.c_str());
        BOOST_CHECK(out.threw);
    }

    std::printf("  with the signet options, which only one reader reads:\n");
    for (ChainType c : chains) {
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "11");
        const Outcome out = params_on(args, c);
        std::printf("    %-9s %s%s\n", chain_name(c), out.threw ? "threw: " : "returned", out.what.c_str());
    }

    std::printf("  control, a manager with nothing set:\n");
    for (ChainType c : chains) {
        ArgsManager args;
        const Outcome out = params_on(args, c);
        std::printf("    %-9s %s%s\n", chain_name(c), out.threw ? "threw: " : "returned", out.what.c_str());
        BOOST_CHECK(!out.threw);
    }
}

// Move 10: the registration and the reader under threads. The manager has a
// mutex of its own; the question is whether reading it from several threads at
// once gives every thread the same answer.
BOOST_AUTO_TEST_CASE(move10_under_threads)
{
    std::printf("\n=== Move 10: the reader called from eight threads at once on one manager ===\n");
    constexpr int kThreads = 8;
    constexpr int kRounds = 200;

    {   // an accepted value: every thread must get the same spacing
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "150");
        std::atomic<int> agreed{0}, disagreed{0}, threw{0};
        std::vector<std::thread> threads;
        for (int t = 0; t < kThreads; ++t) {
            threads.emplace_back([&]() {
                for (int i = 0; i < kRounds; ++i) {
                    try {
                        const auto params = CreateChainParams(args, ChainType::SIGNET);
                        if (params->GetConsensus().nPowTargetSpacing == 150) ++agreed;
                        else ++disagreed;
                    } catch (const std::exception&) {
                        ++threw;
                    }
                }
            });
        }
        for (auto& th : threads) th.join();
        std::printf("  an accepted spacing: %d threads x %d rounds, agreed %d, disagreed %d, threw %d\n",
                    kThreads, kRounds, agreed.load(), disagreed.load(), threw.load());
        BOOST_CHECK_EQUAL(disagreed.load(), 0);
        BOOST_CHECK_EQUAL(threw.load(), 0);
        BOOST_CHECK_EQUAL(agreed.load(), kThreads * kRounds);
    }

    {   // the control: a refused value, where every thread must throw
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "11");
        std::atomic<int> returned{0}, threw{0};
        std::vector<std::thread> threads;
        for (int t = 0; t < kThreads; ++t) {
            threads.emplace_back([&]() {
                for (int i = 0; i < kRounds; ++i) {
                    try {
                        (void)CreateChainParams(args, ChainType::SIGNET);
                        ++returned;
                    } catch (const std::exception&) {
                        ++threw;
                    }
                }
            });
        }
        for (auto& th : threads) th.join();
        std::printf("  control, a refused spacing: returned %d, threw %d\n", returned.load(), threw.load());
        BOOST_CHECK_EQUAL(returned.load(), 0);
        BOOST_CHECK_EQUAL(threw.load(), kThreads * kRounds);
    }

    {   // one thread writing the option while others read it, which is what a
        // caller sharing a manager between threads would do
        ArgsManager args;
        args.ForceSetArg("-signetchallenge", "51");
        args.ForceSetArg("-signetblocktime", "150");
        std::atomic<bool> stop{false};
        std::atomic<int> seen_150{0}, seen_600{0}, seen_other{0}, threw{0};
        std::thread writer([&]() {
            for (int i = 0; i < 2000 && !stop; ++i) {
                args.ForceSetArg("-signetblocktime", (i % 2) ? "150" : "600");
            }
            stop = true;
        });
        std::vector<std::thread> readers;
        for (int t = 0; t < 4; ++t) {
            readers.emplace_back([&]() {
                while (!stop) {
                    try {
                        const auto params = CreateChainParams(args, ChainType::SIGNET);
                        const int64_t s = params->GetConsensus().nPowTargetSpacing;
                        if (s == 150) ++seen_150;
                        else if (s == 600) ++seen_600;
                        else ++seen_other;
                    } catch (const std::exception&) {
                        ++threw;
                    }
                }
            });
        }
        writer.join();
        for (auto& th : readers) th.join();
        std::printf("  one writer and four readers: saw 150 in %d, 600 in %d, something else in %d, threw %d\n",
                    seen_150.load(), seen_600.load(), seen_other.load(), threw.load());
        BOOST_CHECK_EQUAL(seen_other.load(), 0);
        BOOST_CHECK_EQUAL(threw.load(), 0);
    }
}

BOOST_AUTO_TEST_SUITE_END()
