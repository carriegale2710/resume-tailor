---
name: resume-drafter
description: Draft a tailored resume (one page target, two pages maximum) from master/master-resume.md for a specific job posting in applications/<folder>/job-description.md. Use when asked to tailor, adapt, customise or write a resume for a role.
argument-hint: "[application folder]"
---

# Draft a tailored resume (one page target, two pages maximum)

Inputs: `master/master-resume.md`, `master/stories.md` (missing: treat as empty), `applications/<folder>/job-description.md` and `applications/<folder>/criteria.md` if present, `tailoring-rules/every-resume.md`, `templates/resume.md`, and only the `master/metrics-log.csv` rows behind numbers you use. Do not read `master/narrative-notes.md` or `master/archive.md`.

Read `tailoring-rules/every-resume.md` first. The draft must pass every item (one target role, headline states stack, what+how+why bullets, no generic Skills section, Education & Training placement, fully typed links). Report any item that fails or cannot be met from the master.

Then read the matching role checklist in `tailoring-rules/by-role/` (`software-engineer`, `qa-role`, `ai`, `design` or `retail-cs`) and, where they apply, `tailoring-rules/by-company/graduate.md`, `startup.md` and the relevant section of `industry.md`. Apply them under the universal checklist; where any conflicts with the source-of-truth or privacy rules in `AGENTS.md`, those rules win.

Use `section-architect` for section order, `achievement-statements` for bullet wording and `career-profile` for the summary where they help. This skill picks content and applies the rules below.

1. Read the job description (or `criteria.md`). List required skills, tools, seniority and the role family (full-stack, frontend, QA, UX/accessibility, AI evaluation).
2. Use `templates/resume.md` (the only resume template).
3. Start with `bash scripts/build.sh --tags <tags matching the role> --md-only master/master-resume.md` instead of reading the whole master. It prints to stdout (no file written) master sections 0-5: headlines, summaries, main stack, education, work, projects and leadership. Tagged bullets appear only if they match a tag; untagged lines, including Stack, Role and Repo lines, stay. It drops section 6, all `> ` notes and the tag/variant keys.
4. Then read master section 6 (constraints) and the dropped notes (`grep -n '^> ' master/master-resume.md`). The notes hold entry rules and `TODO`s; ask about or flag any that affect a chosen entry.
5. From the filtered output choose the 5-7 strongest bullets overall, favouring bullets that match the posting's must-haves. Cut the rest.
6. Choose the bullet variant per `AGENTS.md`: use a quantified variant only if `master/metrics-log.csv` has a row for the number (find it with `grep -i '<claim>' master/metrics-log.csv`) and its Type is not Estimate, Projection or Self-reported, unless the user says the evidence is ready; otherwise use that row's Safe wording.
7. Gaps: if a must-have has no master evidence, ask the user one open question about it (where, what they personally did, tools, scope). Never infer experience from uncertainty or turn exposure into proficiency. Anything they confirm goes into the master first via `master-resume` (with their permission), never straight into the resume. New numbers also get a `master/metrics-log.csv` row and new skills a `master/skills-inventory.csv` entry, per master write-back in `AGENTS.md`. No defensible example: record the gap in the report and carry on.
8. Reorder sections, roles and bullets so the most relevant comes first. Remove tag names and private sections. Aim for one page; never exceed two. If it runs over one page, cut the least relevant bullets first.
9. Rewrite the summary last, in 2-3 lines, using only facts from the master. Mirror the posting's exact phrasing only where it truthfully describes the work; no keyword stuffing.
10. Write to `applications/<folder>/resume.md`. If it already exists, keep it as `resume.prev.md` (if that exists, use the next free `resume.prev-N.md`, N from 2; never overwrite a backup) and ask before replacing it. If the user declines, stop and report it.
11. Run `bash scripts/set-status.sh <folder> tailored`.
12. Direct run only (not called by `resume-orchestrator`, which does this itself): if `criteria.md` is missing, run `job-ad-decoder` first. Run `application-lint` with `--type resume --keywords applications/<folder>/criteria.md`. Propose each ERROR fix and apply only approved ones; if the user declines one, stop before `verify-claims` and report the open ERROR. Then run `verify-claims`. On FAIL, propose fixes, apply approved ones, then re-lint: propose each new ERROR fix, apply only approved ones, and stop before verifying if the user declines or an ERROR remains. Then verify again; if the user declines a verification fix, stop and report the unresolved FAIL.
13. Report: bullets cut, wording changed, claims needing evidence, gaps found, `TODO` fields still blank, master edits made.

Do not add skills, tools or outcomes that are not in the master.

Work under a client NDA: generic wording for tools, clients and project types unless the user confirms otherwise (`AGENTS.md`).

Project entries carry no dates or years (master section 4 rule). Dates belong on work experience and education only. Add a project date only for a work in progress, and only if the master gives it.
