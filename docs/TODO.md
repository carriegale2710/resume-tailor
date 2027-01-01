# Todo List

## In progress

## Next up

See `ISSUES.md` for open repo issues.

- [ ] Job link queue: paste links into `applications/queue.md`, get tailored resumes weekly ([#38](https://github.com/carriegale2710/resume-tailor/issues/38); sub-issues #39-#44). #39 and #40 are built; next is [#41](https://github.com/carriegale2710/resume-tailor/issues/41).

## Pending decisions

Decide these before working on the issues they block. Recommendations are proposals, not decisions. When decided, move the entry to `DECISIONS.md` (Final) with the date and reason.

Order: decide P1 before the rename fix.

### P1. Keep the GitHub handle in install lines?

- **Where:** `.claude/README.md` and `CHANGELOG.md`.
- **Blocks:** Plugin merge follow-ups (privacy, rename).
- **Recommendation:** Keep. Install needs `owner/repo` and the repo is public. Amend the 2026-11-04 privacy decision to allow install lines only.

### P3. Add a deny rule so agents cannot set `ready` or `exported`?

- **Blocks:** README check (enforcement).
- **Recommendation:** No. The written rule in `AGENTS.md` is enough for a solo repo. Close the issue.

### P4. Should `tailor.sh` commit automatically?

- **Blocks:** README check (history).
- **Recommendation:** No. Document "commit before a redraft" instead.

### P5. One Claude session per skill, or bundle skills in one session?

- **Blocks:** README check (open question).
- **Today:** mixed. `resume-orchestrator` runs `verify-claims` in its own session and `tailor.sh` step 4 then skips a `verified` row (`docs/PRODUCT-SPEC.md` Risks).
- **Recommendation:** Keep separate sessions per skill and record that as the rule. Close the issue.

### P6. `docs/research/2026-10-29-master-resume.md`: untrack the file or drop the `.gitignore` rule?

- **Blocks:** Repo scan (scripts).
- **Recommendation:** Untrack the file. It may hold private master content.

## Later

- [/] Create a skill for writing up project entries in resume project sections and case studies based off a project repository ( update portfolio-curator or replace with custom skill)
- [ ] update the master-example/ and applications-example/ to match updated local gitignored folders

## Brain dump / Ideas / questions to think about

- How and when does the master resume get updated?
- should there be sub-master resumes based on industry/role ? or just use templates ?
- when submitting job apps, should any form answers I personally write be added to master resume if new facts are found?
- you can turn this whole repo into an obsidian vault later in production use - use copilot or vault operator plugins
- should we make a CLI for bash scripts + skill invocation or just an orchestrator skill?
- Use this repo in conjunction with https://github.com/career-ops-hq/career-ops as third party tool to match your master resume to job boards (or find way to turn into an api call to get job descriptions or update the tracker?)
- create list of top 20 most asked questions based on industry?
