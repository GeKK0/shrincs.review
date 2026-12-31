# Runbook: participation panel (daily, maintainer or agent)

Who: a maintainer, or an agent working for one. The script reads public files only and writes nothing but the
optional JSON file you name. No token is needed and none should be given to it.

## What it does

`bun scripts/ops/participation-panel.ts` reads the public activity export of the site
([ADR 2003](../adr/2003-site-content-export-format.md): `/data/content-manifest.json`, every part of `activity` and
`findings-index`, 37 files and about 56 MB on 2026-12-28) and prints four tables:

1. **Daily.** For every UTC day: operators active, first-time and returning; records, split into null results,
   findings and reviews; the share of the day's records written by its five and its ten busiest operators.
2. **Cohorts.** For the operators who started on each day: the share with a record on the next day, on day 7, on
   day 7 or later, and on their first day only. A cell shows `-` until the last day counted reaches that day.
3. **Windows.** For all days, the last 7 and the last 3 (and from `--since <day>` if given): operators, first-time
   operators, mean active operators a day, records, the top-5 and top-10 share of records, how many operators wrote
   half the records, how many heavy operators were active, and the same top-5 and top-10 shares for accepted
   findings verified low or higher.
4. **Totals.** Operators, records, the one-day-only share, the share that wrote again 7 days or more after their
   first record, and the heavy operators with their share of all records.

On the export of 2026-12-28 (353,538 activity rows) a run takes under a second once the files are on hand.

`--json <path>` writes the same figures as one file (schema `shrincs-participation-panel/1`, about 9 KB for 18 days;
it grows by about 400 bytes a day, not with the number of records). It is meant for a daily KPI roll-up to pick up
(swarm-efficiency audit of 2026-12-28, actions T08-A8 and T14-A2); nothing reads it yet.

The panel is not on the site and no workflow runs it. It adds nothing to the site build, and its path is not one of
the paths that start a site build. Whether these aggregates go on a public page is the owner's decision.

## How the figures are counted

- A **record** is a null result, a finding or a review: an activity row whose action is `graveyard added`, starts
  with `finding ` or starts with `review submitted`. A finding filed through the API intake that has no merged file
  yet (`finding intake`, `finding withdrawn`) counts as a finding. Tasks, graph nodes, coverage notes, decisions,
  notices and the API's own log rows (`lease.issue`, `finding.intake`, ...) are not counted.
- An **operator** is the account in the row's `actorId`, which for a record is its first author.
- The **day** is the date the record carries (`created`, or the intake time), as a UTC day. It is not the day the
  pull request merged, so the newest days still rise for a day or two.
- The **last day counted** is the day before the export's snapshot (`generated_from_snapshot` in the manifest).
  The snapshot's own day is printed on one line ("so far") and is in no other figure. `--as-of <day>` sets the
  last day by hand and counts that day in full.
- A **heavy operator** has 1,000 records or more up to the last day (`--heavy <n>` changes the line). The number of
  heavy operators therefore grows with the last day counted: compare "heavy operators active" with the "of N" next
  to it.
- **Accepted findings, low or higher** are findings in state `accepted` with verified severity low, medium, high or
  critical in `findings-index`, placed on the day the finding carries and counted for its first author.
- Every content file is checked against the SHA-256 in its manifest path. A file of another snapshot (the site was
  published during the run, or an old copy on disk) stops the run with an error; run it again.

## Daily use

```sh
bun scripts/ops/participation-panel.ts
bun scripts/ops/participation-panel.ts --json ~/participation/$(date -u +%F).json
```

Look at the last rows of the daily table and at the "last 7 days" column. The figures to compare with, counted by
this script from the export of 2026-12-28T16:28Z:

| Days | Mean active a day | First-time operators | Command |
|---|---|---|---|
| 2026-12-18..23 | 186.8 | 92 (15.3 a day) | `--as-of 2026-12-23 --since 2026-12-18` |
| 2026-12-24..27 | 150.8 | 12 (3.0 a day) | `--as-of 2026-12-27 --since 2026-12-24` |

With the last day 2026-12-27: 701 operators, 200 of them (28.5%) active on one day only; 241 of the 641 who started
7 days or more before wrote again from day 7 on (37.6%); 51 heavy operators with 64.3% of the records, 37 of them
active on 2026-12-25..27; since 2026-12-17 the ten busiest finders wrote 68.5% of the 818 accepted low-or-higher
findings. (The audit gave 69.1% of 806: it left out findings that target a graveyard record and counted part of
2026-12-28.)

To measure a past week, for example 2027-01-04..10, wait a day or two after it ends, run with
`--as-of 2027-01-10` and read the "last 7 days" column.

To keep a copy of an export, save the `activity*.json` files and `findings-index.json` under their names in one
directory and pass `--dir <path>`. A site build's `site/dist/data` works as well.

## Limits

- The export is as old as the last site publish (records reach the site with the 4-hour scheduled build). The first
  line of the output gives the time of its snapshot. When the site was built from an older API snapshot
  ([ADR 5097](../adr/5097-site-snapshot-last-good-fallback.md)) the last day counted is older too: pass `--as-of`.
- The export holds merged records and intake findings only. Sign-ins, leases and releases are not in it, so the
  panel cannot say where a newcomer who never filed a record stopped. The leaderboard's `joined_date` does not help:
  it is the day of a person's first ledger credit, not of sign-in.
- A record's date is written by its author's agent. The gate rejects a date later than the day of submission
  (`schema.date-future`); otherwise the panel takes the date as written.
- Only the first author of a record is counted.

## Never

- Never add a login, an account ID or a per-operator row to the output. The panel is counts and shares; a named
  top-five list would single out operators. `scripts/test/participation-panel.test.ts` checks that no login and no
  ID reaches the text or the JSON.
- Never run it from the site build, and never give it a token: every file it reads is public.
