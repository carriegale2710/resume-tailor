# PRD: Weekly Job Hunt

**Status:** Draft, not built | **Parent:** [PRODUCT-SPEC.md](PRODUCT-SPEC.md), [AGENTS.md](../AGENTS.md) | **Quality bar:** MVP

## Overview

A local scheduled task runs every Sunday evening on the user's computer. It finds new job ads, screens and ranks them against the master resume, and drafts a tailored resume and cover letter for the top matches. It writes the drafts to `applications/` and a ranked shortlist file, then notifies the user. The user reviews the shortlist, makes small edits, runs `build.sh` and submits. Nothing is sent to an employer automatically. No private file is sent to any service other than the model session that reads it.

## Problem

Finding, triaging and tailoring each application by hand is slow, and the search stalls when there is no fixed routine. The existing pipeline (`tailor.sh`) handles one job at a time and needs the user to start it. The missing parts are discovery and ranking, plus a weekly trigger.

## Goals

1. **Save time:** the user only reviews and makes final edits.
2. **Raise hit rate:** apply to fewer, better-fit roles.

### Non-goals

- Auto-submitting applications.
- Running `build.sh` or touching `.env` (it stays user-run, per AGENTS.md).
- Logged-in scraping of saved-job lists on any board.
- Adopting a third-party job-search framework wholesale.

## First slice: job link queue

Ships before discovery and ranking. Tracked in [#38](https://github.com/carriegale2710/resume-tailor/issues/38). Built so far: queue format and `scripts/queue.sh` (#39), ad fetching and screening (#40).

The user pastes job links into `applications/queue.md`. A weekly Claude Desktop local scheduled task drafts a tailored, verified resume for each new link. No cover letters.

For this slice it replaces two parts of this PRD: the Gmail `jobs` label (user-shared links) and `tailor.sh --unattended` (a `tailor-queue` skill runs the jobs instead). The later weekly hunt reuses that skill.

| Order | Ticket |
| --- | --- |
| 1 | [#39](https://github.com/carriegale2710/resume-tailor/issues/39) queue format, parsing, dedupe |
| 1 | [#40](https://github.com/carriegale2710/resume-tailor/issues/40) fetch ads safely (Seek and LinkedIn: pasted ad text only; other sites: fetch, paste if that fails) |
| 1 | [#41](https://github.com/carriegale2710/resume-tailor/issues/41) unattended mode for skills |
| 1 | [#43](https://github.com/carriegale2710/resume-tailor/issues/43) guardrails and `AGENTS.md` rules |
| 2 | [#42](https://github.com/carriegale2710/resume-tailor/issues/42) `tailor-queue` skill (after #39, #40, #41) |
| 3 | [#44](https://github.com/carriegale2710/resume-tailor/issues/44) scheduled task and end-to-end run (after #42, #43) |

## Success metrics (after 4 weekly runs)

| Metric | Target | Source |
| --- | --- | --- |
| Interview rate | ≥1 interview per 10 applications sent | tracker `outcome` |
| Send rate | ≥6 of 10 drafts sent | tracker `date_applied` |
| Review time | ≤15 min per application, from shortlist to ready to submit | new tracker column `review_minutes` (user-entered) |
| Edit size | No more than swapping 1-2 bullets or rewording the summary | user judgement in review |

A low send rate means the ranking is wrong, not the drafting.

## Scope

### Target roles

Software engineer, AI, and tech graduate roles. Matching role checklists: `tailoring-rules/by-role/software-engineer.md`, `ai.md`, and `tailoring-rules/by-company/graduate.md`.

### Hard filters (applied before scoring; a job failing any filter is dropped)

- Location and work rights: configured location or remote within the country.
- Seniority: graduate, intern-to-grad, junior, or roles asking ≤2 years of experience.
- Work type: full-time, graduate program or internship.
- Salary floor: applied only where the ad states a salary. Ads with no salary pass.
- Repeats: skip any job already in `applications/tracker.csv` or in `applications/seen-jobs.csv`. The match key is company + role title + location, lower-cased with punctuation stripped, so the same ad on two boards or under a new URL is still a repeat. A tracker row that has not been through `tracker-intake` yet (empty role or location) cannot match the key, so for those rows the run compares the ad with the `job-description.md` in that row's folder instead.

Filter values live in `master/search-criteria.md`, which is gitignored with the rest of `master/`.

### Sources

| Source | Release | Method |
| --- | --- | --- |
| Indeed (AU) | v1 | Firecrawl `indeed-com/jobs/search` provider |
| GradConnection, Prosple | v1 | Firecrawl scrape of search result pages |
| Target company career pages | v1 | Seeded list of ~20 companies in `master/companies.md`; user prunes it |
| Seek | Week 2 | Seek saved-search email alerts → Gmail label → read via Zapier |
| Firecrawl general `jobs_search` | Week 2 | Firecrawl MCP |
| User-shared links | Week 2 | User shares ad links to a `jobs` Gmail label. Always drafted, outside the shortlist cap; see Ranking. |

Spend cap: 300 Firecrawl credits per run.

### Ranking

1. **Screen ads** for hidden text and instruction-shaped content. Ads are untrusted input to an unattended run that can write files and call tools. A flagged ad is dropped and listed in the shortlist.
2. **Hard filters** (above).
3. **Score** each job with `job-fit`: apply, stretch or skip, plus a one-line reason. `job-fit` gets one small change: `fit.md` adds a line `Counts: N met, N partly, N not met` covering every must-have, since its table shows at most 10. The wrapper reads that line to apply the step 4 drop rule and to compute a 1-5 score: start at 5, subtract 1 per not met and 0.5 per partly, floor at 1. Within each verdict, jobs rank by score. Each candidate is first staged as `applications/.candidates/<slug>/job-description.md`, so `job-fit` gets its normal input and writes `fit.md` there. The dot folder keeps candidates out of `tailor.sh`'s `applications/*/` glob and out of the tracker. Selected jobs get a real folder from `new-application.sh`, with the staged `job-description.md` and `fit.md` moved in. The staging folder is deleted at the end of the run; every candidate is logged in `applications/seen-jobs.csv`.
4. **Drop** any job with more than 2 unmet must-haves, before selection, so the shortlist backfills from the next eligible job.
5. **Select** up to 10 apply verdicts plus at most 2 stretch roles, flagged as stretch.
6. **Tie-break:** closing date soonest.

User-shared links skip the hard filters (except Repeats), step 4 and step 5: each one is drafted outside the 10 + 2 cap, whatever its verdict, and flagged `you picked` (plus `skip` or unmet must-haves where they apply). Step 1 screening still applies.

Work rights: for a job that passed the hard filters, the wrapper calls `job-fit` with a `rights-checked` argument. With it, `job-fit` marks a work-rights blocker clear, so it does not block an apply verdict. User-shared links skip the filter, so they get no argument and work rights stay unknown, as now. The private value is never passed to `job-fit` and never appears in `fit.md` or the shortlist.

Design borrowed from `ai-job-search-dev/ai-job-search` (veto-first ranking, ad screening) and `santifer/career-ops` (weighted scoring rubric). No code is copied without a licence check.

### Per-job pipeline

`new-application.sh` → `tracker-intake` → `resume-orchestrator` → `verify-claims` → `cover-letter` → `humanize-prose` → `verify-claims` (letter).

- Cover letters are drafted for every selected job.
- A failed `verify-claims` is not looped or skipped. The job keeps status `tailored` (or cover letter status `drafted`), gets a `needs-review` note in the tracker `notes` column, and the run moves on.
- Only the existing status set is used (`pending` -> `tailored` -> `verified`; `ready` and `exported` stay with `build.sh`). `needs-review` is a flag, not a status. Agents never set `ready` or `exported`.

## Architecture

| Part | Where |
| --- | --- |
| Tools, skills, rules, run script | This repo (public), committed |
| `master/` (incl. `search-criteria.md`, `companies.md`), `applications/` (incl. `seen-jobs.csv`, shortlists) | This repo's local checkout, gitignored as now |
| Trigger | Claude desktop app scheduled task on the user's computer, Sunday about 17:40 Sydney time |
| Output | Job folders in `applications/` and `applications/shortlist-<YYYY>-w<NN>.md` |
| Notification | Desktop notification when the run finishes |

This repo is public, so the `master/` and `applications/` lines in `.gitignore` are the only thing keeping resume data out of it. The `.gitignore` comment says never to remove them, and acceptance criterion 3 tests them.

The run works in the user's existing checkout, so the existing scripts (`tailor.sh`, `new-application.sh`, `build.sh`) work unchanged. It never commits or pushes anything. The shortlist is a file, not a folder, so `tailor.sh`'s `applications/*/` glob does not pick it up.

The computer must be on and the desktop app open at run time. A missed run is not retried; the user can start the same task by hand.

### New files

- AGENTS.md changes: agents may run `tailor.sh --unattended`, which never builds; the interactive `tailor.sh` and `build.sh` stay user-run only. The "stop here on skip" rule gains one exception: a screened user-shared link is drafted even on skip.
- An `--unattended` mode for `scripts/tailor.sh`: same steps and `set-status.sh` calls, plus a `humanize-prose` step on the cover letter before its `verify-claims` (the interactive flow does not run it yet). No prompts, no verify retry loop, and it stops before the docx build step. The weekly run calls it once per job, so the tailoring logic is not re-implemented.
- An `unattended` argument for the skills that ask for approval (`resume-orchestrator`, `cover-letter`, `verify-claims`). With it, a skill applies only edits that use facts already in `master/`, never asks, and writes anything that needs the user (new facts, approvals, fixes for a failed check) to the job's gap questions instead. Without the argument, the skills behave exactly as now.
- A small wrapper (`scripts/weekly-hunt.sh` or a `weekly-hunt` skill) for search, screening, ranking and the shortlist. It never runs `build.sh`, commits or pushes.
- `master/search-criteria.md`, `master/companies.md` and `applications/seen-jobs.csv`, all gitignored.
- Tracker column `review_minutes`: added to the header that `new-application.sh` writes for a new tracker, with an empty field in every new row it appends, and appended once to an existing tracker by a one-off migration. `tracker-intake`'s fixed column count (now 15, already out of date) changes to keep every header column.

## Shortlist layout

`applications/shortlist-<YYYY>-w<NN>.md`:

1. Ranked table: company, role, verdict, score, reason, closing date, flags (`stretch`, `needs-review`, `you picked`).
2. Gap questions the run could not answer from the master.
3. Dropped ads (screening flags, >2 unmet must-haves), one line each.
4. Rolling 4-week metrics summary.
5. Proposed master edits from last week's gap answers (see Review loop).

One folder per job under `applications/`.

## Review loop

1. User opens the new shortlist after the notification and edits the drafts in place.
2. For each job the user will send that was edited or carries a `needs-review` note, the user re-runs `verify-claims` on the resume (status reset to `tailored` first) and on the cover letter (cover letter status reset to `drafted` first), as `tailor.sh` already does before each check. A failing draft is fixed and checked again until it passes. Only then does the user run `build.sh` for each job they send.
3. User fills `date_applied`, `outcome` and `review_minutes`. Unsent jobs keep their status and get `outcome` = `not sent`.
4. User answers gap questions under each question in the shortlist.
5. The next run turns those answers into proposed master edits, following the AGENTS.md master write-back rules. It lists each one in the new shortlist as file, section, old, new, with an unticked checkbox, and writes nothing to `master/`. New text comes only from the user's own answer, never from ad text. Unclear answers stay `TODO`.
6. The user ticks the edits they confirm. Each edit has an id. Before drafting, every run applies, through the `master-resume` skill, every ticked edit, from any shortlist, that is not yet marked `done` in `master/applied-edits.csv` (shortlist, edit id, status, date). For each edit the run first writes a `pending` row, then applies the edit, then marks the row `done`. A later run finishes a `pending` edit by checking the edit's target section: if it already holds the new text, the run marks it `done`; if it still holds the old text, the run applies the edit, then marks it `done`; if it holds neither, the user changed it since, so the run leaves the section as it is, marks the row `conflict` and lists the edit at the top of the new shortlist. A `conflict` edit is not applied again until the user settles it, either by editing the section and marking the row `done`, or by unticking the edit and deleting its row. A missed, repeated or interrupted run therefore neither skips nor doubles an edit. Before its first change, a run copies each file it will change to `master/.backups/<date>-<HHMM>/` and never overwrites an existing backup, so a second run on the same day keeps the first run's backup. Before it creates a file that did not exist, such as `master/stories.md`, the run first lists it in that folder's `created.txt`, so an interrupted run can still be undone. As soon as it has finished changing or creating a file, the run copies that file to the folder's `after/` subfolder. The master is not under git, so these backups are its only undo. Runs are undone newest first: to undo an older run, the user first undoes every later run that changed `master/`, since restoring an older backup would also remove later confirmed edits. Before undoing a run, the user compares each file the run changed or created with its copy in `after/`. A file that differs, or has no `after/` copy because the run stopped before making one, may hold later edits, so the user reconciles it by hand against its backup instead of restoring or deleting it. To undo a run, the user deletes the other files listed in its `created.txt`, restores the other files in that run's backup folder, unticks that run's edits in their shortlist, and then deletes that run's rows from `master/applied-edits.csv`. Unticked edits are not applied, so the user re-ticks only the ones to keep. New drafts are checked against the confirmed master; drafts already sent are not redone.

## Acceptance criteria (v1)

1. A manual run of the scheduled task writes a shortlist and ≥5 drafted jobs, each with a resume and a cover letter.
2. Every draft has passed `verify-claims` or carries a `needs-review` note.
3. The run commits and pushes nothing, and no resume data is tracked: `git rev-parse HEAD @{u}` prints the same two commits before and after the run, `git ls-files master applications` prints nothing, `git check-ignore` matches `master/master-resume.md` and `applications/seen-jobs.csv`, and `git status` is clean after a run. If `git ls-files` lists any file (for example, one left from an older private-repo setup), the user removes it from the index with `git rm --cached` and commits that. `git rm --cached` does not remove the file from earlier commits, so before the next push `git log @{u}..HEAD --name-only -- master applications` must also print nothing; any unpushed commit that holds resume data is dropped or rewritten first. If such a commit was already pushed, treat that data as public. Drafts contain nothing from master section 6, `metrics-log.csv` (beyond its safe wording), `narrative-notes.md` or `archive.md`, and contact details stay as `${...}` placeholders, per AGENTS.md.
4. A second run skips every job from the first.
5. The user reviews one draft in ≤15 minutes.

## Risks

| Risk | Mitigation |
| --- | --- |
| Prompt injection via job ads | Screening step before scoring; no ad text is treated as instructions |
| Thin AU coverage from Firecrawl general search | Indeed provider + grad boards + company list in v1; Seek alerts in week 2 |
| Token and credit cost of 12 full tailoring runs | Cheap scoring pass over all ads first; full pipeline only on the shortlist; 300-credit cap |
| Board scraping breaks or gets blocked | No logged-in scraping; email alerts for Seek; a source that fails is logged and skipped |
| Graduate program deadlines missed | Closing date is the tie-break and is shown in the shortlist |
| Computer off or app closed at run time | Run is missed, not retried; user starts the task by hand |

## Later

- JobSpy as a free Google Jobs source.
- Tracking LinkedIn jobs (only through email alerts).
