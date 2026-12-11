# Issues

Open problems found in the current latest repo version. Tick when fixed, document fix in CHANGELOG.md, then delete from this list.

## README check, 2026-11-04

Found by checking the README against `scripts/`, `.claude/skills/` and the spec.

- [ ] bug: `scripts/build.sh:59` sets `ready` before steps that can fail (missing `.env`, missing variable, no Pandoc). Line 54 accepts only `verified` or `exported`, so every rebuild is refused and `tailor.sh` step 6 cannot finish the row. Recovery: `bash scripts/set-status.sh <folder> verified`. Proposed fix: accept `ready` at line 54.
- [ ] noise: `scripts/build.sh:99` tries `cover-letter.md` whenever the file exists, and `new-application.sh` always creates it. An application with no letter prints `cover_letter_status is 'none', not verified.` and `Cover letter not exported.` Proposed fix: gate line 99 on status.
- [ ] gate: `skip` in `scripts/tailor.sh:40` sets `verified` without a pass, and `scripts/build.sh:54` checks status only. Recording each use is already in the spec's planned changes (`verify_skipped`).
- [ ] enforcement: `scripts/set-status.sh` accepts `ready` and `exported` from any caller, and `.claude/settings.json` denies only `Read(./.env)`. The "agents never set these" rule is written only. Decide whether to add a deny rule.
- [ ] history: `scripts/tailor.sh` never commits, and the only documented commit is at submit. A redraft overwrites an uncommitted `resume.md`.
- [ ] stale: `CHANGELOG.md` says `templates/cover-letter-reference.docx` is not in the repo yet. It is tracked.
- [ ] open question: one Claude session per skill, or bundle skills in one session? See the spec's Risks & Open Questions.

## Plugin merge follow-ups, 2026-12-11

- [ ] privacy: `.claude/README.md` and `CHANGELOG.md` now print the GitHub handle in install lines. Conflicts with the ticked privacy decision above (2026-11-04). Keep or remove.
- [ ] stale: repo renamed to `carriegale2710/resume-tailor` (old name redirects). Update install lines in `.claude/README.md` and `CHANGELOG.md`; run `git remote set-url origin git@github.com:carriegale2710/resume-tailor.git`.
- [ ] test: plugin install. `/plugin marketplace add ./`, then `/plugin install resume-tailor@resume-tailor` (outside this clone, or skills load twice). Use the absolute path of this clone instead of `./` in the marketplace command, since `./` points at the other working directory. Then run `git status`, confirm no personal file (such as a root `TODO.md`) is listed, then `git add -A` and commit.
- [ ] stale: `job-hunter` agent Tracker section still describes `tracker.md` columns; step 10 runs `docx-export`. Point to `applications/tracker.csv` + `set-status.sh`; export via user-run `build.sh`.

## Repo scan, 2026-12-11

Skills (copied upstream conventions):

- [ ] Replace `resume/` paths with `master/` in: `master-resume` (SKILL.md:10,11,65; references/gap-interview.md:48), `job-ad-decoder`:20, `cover-letter`:10, `portfolio-curator` (8,13,14,31,33,34; use `master/case-studies/`; references/case-study-template.md:67), `linkedin-profile`:8-9, `application-form`:8,62, `career-profile`:24, `company-research`:32, `interview-script`:10, `achievement-statements/references/reframing.md`:3.
- [ ] `achievement-statements/references/quantifying.md`:45: record estimates as a `master/metrics-log.csv` row (Estimate/Self-reported + Safe wording), not in the master.
- [ ] `cover-letter`: drop "ready for `docx-export`"; add steps for `tailoring-rules/every-cover-letter.md`, `humanize-prose`, `verify-claims`.
- [ ] `docx-export`: rescope description so agents never auto-trigger it (`build.sh` exports, user-run).
- [ ] `section-architect`:17: remove generic Technical skills section and 3-page rule (conflict with `every-resume.md` / AGENTS.md); :67 drop `docx-export` reference (same in `creative-portfolio-resume`).
- [ ] `cold-email-writer`:42: `tracker.md` -> `applications/tracker.csv`.
- [ ] `humanize-prose`:3,11: remove `jobs:` prefixes.
- [ ] `tracker-intake`:24: stale reason ("set-status.sh splits on plain commas"; it is quote-aware now).

Scripts:

- [ ] `scripts/build.sh`:12: comment lists stale `RESUME_LINKS`.
- [ ] `scripts/new-application.sh`:11,20: paths depend on cwd; resolve from script dir.
- [ ] `.gitignore`: add `.claude/settings.local.json`; `docs/research/` is ignored but `docs/research/2026-10-29-master-resume.md` is tracked (untrack or drop rule).

Docs:

- [ ] `README.md` repo tree: `docs/` entry missing files; `master/` entry missing `projects-inventory.csv`, `case-studies/`.
- [ ] `README.md` Tests: add `test-job-fit.sh` row; `test-agent-fixtures.sh` runs `resume-drafter`, not "tailor skill"; "tests never read the private master" is false (`test-master-split.sh` reads it).
