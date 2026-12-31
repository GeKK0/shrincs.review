# Runbook: wave yield report (maintainers, by hand)

Who: a **maintainer**, on a full clone. Never a CI job, a page of the site or an input to the Task API
(see [Limits of use](#limits-of-use)).

## What it is for

Question tasks are seeded in waves of 1,000 to 20,000 files, and a wave is answered fast: on 2026-12-28, 76% of the
90,468 answers to the 13 waves of 1,000 tasks or more that began by 2026-12-24 and had 1,000 dated linked answers were
dated in the first three days of their wave. This report shows what each wave, and each origin of questions, has
returned so far. Read it before more question tasks are seeded.

`bun scripts/ops/wave-yield.ts` reads the front matter of every task file, graveyard record and finding from the Git
object store at one commit, and joins it with two families of the site's static export
([ADR 2003](../adr/2003-site-content-export-format.md)): `tasks` for task states and fulfilled slots, `findings-index`
for outcomes. It only reads. On 2026-12-28 it took 9 to 18 seconds for 142,967 task files, 165,093 graveyard records
and 10,147 findings on a 16-core machine, and 33 to 71 seconds while other builds held every core of that machine.

## Run it

```sh
git fetch origin
bun scripts/ops/wave-yield.ts --rev origin/main --export ~/wave-yield-export --fetch
```

- `--export <dir>` names a local directory for the export files. `--fetch` downloads the ones the report needs into
  it (every part of `tasks` and `findings-index`: 26 files and 86 MB on 2026-12-28; a file that has not changed is
  kept) and checks each against the hash in the manifest. Without `--fetch` the directory is read as it is.
- `--rev <commit>` is the commit to read (default `HEAD`). The clone must hold the record blobs: a full clone, not a
  `--filter=blob:none` one.
- `--tranches` gives one row per exact `created_by_pr` label instead of one per wave. Use it to read one tranche
  of a wave.
- `--json <file>` also writes the whole report to a local file. `--help` lists the other options.

## Read it

The report has three tables: yield per wave, yield per origin, and stock. A wave is the `created_by_pr` label of its
task files without the tranche counter, so "wave 2 of 5" and "wave 3 of 5" of one seeding are one row. An origin is
where a question came from: a task file, a follow-up to an answer, an asked question, and so on.

| Column | Meaning |
|---|---|
| `tasks`, `prio` | question tasks in the row and the range of their priorities |
| `answers` | null results and findings that name a task of the row, plus fulfilled slots with no such record (`no rec`) |
| `filed`, `acc`, `low+`, `med+`, `pend` | findings filed; accepted; accepted at low or above; at medium or above; not yet decided |
| `low+/1k` | accepted low-or-above findings per 1,000 answers |
| `ord low+/1k` | the same without the ten accounts that have the most accepted low-or-above findings |
| `ord cand/1k` | `ord low+/1k` plus pending findings that claim low or above |
| `answers/day`, `days of stock` | answers dated in the last two days and today so far; open tasks divided by that rate; open counts the export's states `open` and `full` (every slot leased) |

Four things to keep in mind:

1. **Compare waves on `ord low+/1k`.** On 2026-12-28 ten accounts held 452 of the 1,018 accepted low-or-above
   findings on question tasks, so a wave's plain rate mostly says whether they worked it. One wave stood at 13.5 per
   1,000 with them and at 3.9 without.
2. **Accepted counts are lower bounds.** On 2026-12-28, 889 findings on question tasks were pending beside 2,967
   accepted, and one large wave had 16 findings filed, all of them pending. Look at `pend` and `ord cand/1k` before
   calling a wave empty.
3. **Do not rank work by the plain rate.** A wave can show a high rate because a few accounts filed many findings of
   one kind on it. Ranking it up pays for more of the same.
4. **No rate is printed under 200 answers.** Three findings in 150 answers is 20 per 1,000 by chance.

Answers under `no rec` have no author. For the `ord` columns the report takes the same share of them as ordinary as
among the row's linked records. Where `no rec` is a large part of `answers`, as on the first waves, read those
columns as an estimate: on one early wave it came out about 2 per 1,000 above the figure with the authors known.

## Limits of use

The owner decided on 2026-12-17 (issue #63702, closed as not planned) against public or automatic steering by
null-result counts and against saturation figures per target. A null result needs no review, so anyone can make them
in bulk to pull scrutiny away from a target, and a public list of exhausted targets tells a contributor where not to
look. So:

- The report is per wave and per origin. It reads no target field of a record, and it must not grow a table per
  target.
- It prints to the terminal or to a local file. Do not publish its output on the site or in the export, and do not
  serve it from the Task API.
- Until the owner decides otherwise, keep the rows of single waves out of public text: an issue, a pull request, a
  commit message, a runbook. That holds for a row retold in a sentence (a wave's label, size or seeding date beside
  its counts) as much as for a pasted table. A wave label can itself name a repository, and a wave can be told from
  its size, so a wave's row can say nearly as much as a figure per target. Totals over all question tasks name no
  target.
- Nothing may read it to pause, retire, rank or dispatch tasks. A maintainer reads it and decides.

`scripts/test/wave-yield.test.ts` checks that no target field is read and that the site, the Task API, the
infrastructure, the workflows and the policy files do not mention the script. It cannot check what is written in
public text.
