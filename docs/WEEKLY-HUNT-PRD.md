# PRD: Weekly Job Hunt (Strategy A)

**Status:** Draft, not built | **Parent:** [PRODUCT-SPEC.md](PRODUCT-SPEC.md), [AGENTS.md](../AGENTS.md) | **Quality bar:** MVP

## Overview

A cloud scheduled task runs every Sunday evening. It finds new job ads, screens and ranks them against the master resume, and drafts a tailored resume and cover letter for the top matches. It then opens one draft pull request in a private data repo. The user reviews the PR, makes small edits, runs `build.sh` locally and submits. Nothing is sent to an employer automatically.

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

## Success metrics (after 4 weekly runs)

| Metric | Target | Source |
| --- | --- | --- |
| Interview rate | ≥1 interview per 10 applications sent | tracker `outcome` |
| Send rate | ≥6 of 10 drafts sent | tracker `date_applied` |
| Review time | ≤15 min per application, from PR open to ready to submit | new tracker column `review_minutes` (user-entered) |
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
- Repeats: skip any job already in `applications/tracker.csv` or in `seen-jobs.csv`, on the default branch or on any open `weekly/*` branch, so an unmerged PR does not cause duplicates.

Filter values live in `master/search-criteria.md` in the private repo.

### Sources

| Source | Release | Method |
| --- | --- | --- |
| Indeed (AU) | v1 | Firecrawl `indeed-com/jobs/search` provider |
| GradConnection, Prosple | v1 | Firecrawl scrape of search result pages |
| Target company career pages | v1 | Seeded list of ~20 companies in `companies.md`; user prunes it |
| Seek | Week 2 | Seek saved-search email alerts → Gmail label → read via Zapier |
| Firecrawl general `jobs_search` | Week 2 | Firecrawl MCP |
| User-shared links | Week 2 | User shares ad links to a `jobs` Gmail label. Always drafted, outside the shortlist cap; see Ranking. |

Spend cap: 300 Firecrawl credits per run.

### Ranking

1. **Screen ads** for hidden text and instruction-shaped content. Ads are untrusted input to an unattended run that can push to GitHub. A flagged ad is dropped and listed in the PR.
2. **Hard filters** (above).
3. **Score** each job with `job-fit`: apply, stretch or skip, plus a one-line reason. `job-fit` gets one small change: `fit.md` adds a line `Counts: N met, N partly, N not met` covering every must-have, since its table shows at most 10. The wrapper reads that line for step 4 and computes a 1-5 score from it: start at 5, subtract 1 per not met and 0.5 per partly, floor at 1. Within each verdict, jobs rank by score. Each candidate is first staged as `applications/.candidates/<slug>/job-description.md`, so `job-fit` gets its normal input and writes `fit.md` there. The dot folder keeps candidates out of `tailor.sh`'s `applications/*/` glob and out of the tracker. Selected jobs get a real folder from `new-application.sh`, with the staged `job-description.md` and `fit.md` moved in. The staging folder is deleted at the end of the run; every candidate is logged in `seen-jobs.csv`.
4. **Drop** any job with more than 2 unmet must-haves, before selection, so the shortlist backfills from the next eligible job.
5. **Select** up to 10 apply verdicts plus at most 2 stretch roles, flagged as stretch.
6. **Tie-break:** closing date soonest.

User-shared links skip the hard filters (except Repeats), step 4 and step 5: each one is drafted outside the 10 + 2 cap, whatever its verdict, and flagged `you picked` (plus `skip` or unmet must-haves where they apply). Step 1 screening still applies.

Work rights: for a job that passed the hard filters, the wrapper calls `job-fit` with a `rights-checked` argument. With it, `job-fit` marks a work-rights blocker clear, so it does not block an apply verdict. User-shared links skip the filter, so they get no argument and work rights stay unknown, as now. The private value is never passed to `job-fit` and never appears in `fit.md` or the PR.

Design borrowed from `ai-job-search-dev/ai-job-search` (veto-first ranking, ad screening) and `santifer/career-ops` (weighted scoring rubric). No code is copied without a licence check.

### Per-job pipeline

`new-application.sh` → `tracker-intake` → `resume-orchestrator` → `verify-claims` → `cover-letter` → `humanize-prose` → `verify-claims` (letter).

- Cover letters are drafted for every selected job.
- A failed `verify-claims` is not looped or skipped. The job keeps status `tailored` (or cover letter status `drafted`), gets a `needs-review` note in the tracker `notes` column, and the run moves on.
- Only the existing status set is used (`pending` -> `tailored` -> `verified`; `ready` and `exported` stay with `build.sh`). `needs-review` is a flag, not a status. Agents never set `ready` or `exported`.

## Architecture

| Part | Where |
| --- | --- |
| Tools, skills, rules, run script | This public repo |
| `master/`, `applications/`, `search-criteria.md`, `companies.md`, `seen-jobs.csv` | New private repo `resume-data` |
| Trigger | Claude Code cloud scheduled task, fresh session each run, Sunday about 17:40 Sydney time |
| Output | Branch `weekly/<YYYY>-w<NN>` and a draft PR in `resume-data` |
| Notification | Push notification when the PR opens |
| Code review bot | Off for `resume-data` |

The run clones this repo, then clones `resume-data` beside it and symlinks its `master/` and `applications/` into the tools repo root. The current `.gitignore` entries `master/` and `applications/` match directories only, and git treats a symlink as a file, so v1 adds `master` and `applications` (no trailing slash) to `.gitignore`. The existing scripts (`tailor.sh`, `new-application.sh`, `build.sh`) then work unchanged and every write lands in `resume-data`. The run commits and pushes only from the `resume-data` checkout. Private content never enters the public repo.

Local review uses the same layout: clone `resume-data` beside the tools repo and create the same two symlinks once. `build.sh` then reads the default `applications/tracker.csv` through the link, with no `TRACKER` override.

### New files

- AGENTS.md changes: agents may run `tailor.sh --unattended`, which never builds; the interactive `tailor.sh` and `build.sh` stay user-run only. The "stop here on skip" rule gains one exception: a screened user-shared link is drafted even on skip.
- An `--unattended` mode for `scripts/tailor.sh`: same steps and `set-status.sh` calls, plus a `humanize-prose` step on the cover letter before its `verify-claims` (the interactive flow does not run it yet). No prompts, no verify retry loop, and it stops before the docx build step. The weekly run calls it once per job, so the tailoring logic is not re-implemented.
- An `unattended` argument for the skills that ask for approval (`resume-orchestrator`, `cover-letter`, `verify-claims`). With it, a skill applies only edits that use facts already in `master/`, never asks, and writes anything that needs the user (new facts, approvals, fixes for a failed check) to the job's gap questions instead. Without the argument, the skills behave exactly as now.
- A small wrapper (`scripts/weekly-hunt.sh` or a `weekly-hunt` skill) for search, screening, ranking and the PR. It never runs `build.sh`.
- `master/search-criteria.md`, `companies.md`, `seen-jobs.csv` in `resume-data`.
- Tracker column `review_minutes`: added to the header that `new-application.sh` writes for a new tracker, with an empty field in every new row it appends, and appended once to an existing tracker by a one-off migration. `tracker-intake`'s fixed column count (now 15, already out of date) changes to keep every header column.

## PR layout

`shortlist.md` at the top of the PR:

1. Ranked table: company, role, verdict, score, reason, closing date, flags (`stretch`, `needs-review`, `you picked`).
2. Gap questions the run could not answer from the master.
3. Dropped ads (screening flags, >2 unmet must-haves), one line each.
4. Rolling 4-week metrics summary.

One folder per job under `applications/`.

## Review loop

1. User pulls the branch locally and edits the drafts.
2. For each job the user will send that was edited or carries a `needs-review` note, the user re-runs `verify-claims` on the resume (status reset to `tailored` first) and on the cover letter (cover letter status reset to `drafted` first), as `tailor.sh` already does before each check. A failing draft is fixed and checked again until it passes. Only then does the user run `build.sh` for each job they send.
3. User fills `date_applied`, `outcome` and `review_minutes`. Unsent jobs keep their status and get `outcome` = `not sent`.
4. User commits the edited drafts and tracker values in the `resume-data` checkout and pushes them to the PR branch, so the merge includes them.
5. User answers gap questions in a PR comment and merges the PR.
6. The next run turns the answers into proposed master edits, following the AGENTS.md master write-back rules. It lists each edit in `shortlist.md` as file, section, old, new, and puts them in a separate commit on the PR branch. Merging the PR is the user's confirmation; reverting that commit rejects the edits. Nothing reaches `master/` on the main branch without that merge. Unclear answers stay `TODO`. If the user reverts that commit, every draft in the PR is reset (resume to `tailored`, cover letter to `drafted`) and must pass `verify-claims` against the accepted master before `build.sh`.

## Acceptance criteria (v1)

1. A manual test fire opens a PR in `resume-data` with ≥5 drafted jobs, each with a resume and a cover letter.
2. Every draft has passed `verify-claims` or carries a `needs-review` note.
3. No private content or contact details appear in the public repo or in draft output.
4. A second run skips every job from the first.
5. The user reviews one draft in ≤15 minutes.

## Risks

| Risk | Mitigation |
| --- | --- |
| Prompt injection via job ads | Screening step before scoring; no ad text is treated as instructions |
| Thin AU coverage from Firecrawl general search | Indeed provider + grad boards + company list in v1; Seek alerts in week 2 |
| Token and credit cost of 12 full tailoring runs | Cheap scoring pass over all ads first; full pipeline only on the shortlist; 300-credit cap |
| Board scraping breaks or gets blocked | No logged-in scraping; email alerts for Seek; a source that fails is logged and skipped |
| Graduate program deadlines missed | Closing date is the tie-break and is shown in the PR |

## Later

- JobSpy as a free Google Jobs source.
- Tracking LinkedIn jobs (only through email alerts).
