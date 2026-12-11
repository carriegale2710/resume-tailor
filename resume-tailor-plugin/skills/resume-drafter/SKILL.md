---
name: resume-drafter
description: Draft a tailored resume (one page target, two pages maximum) from resume/master-resume.md for one job ad in one pass. Use when asked to tailor, adapt, customise or write a resume for a role and the user wants a draft, not a section-by-section build.
argument-hint: "[application folder]"
---

# Resume drafter

Input: `applications/<folder>/criteria.md` (run `job-ad-decoder` first if missing), `resume/master-resume.md`, `resume/stories.md` (missing: treat as empty). Output: `applications/<folder>/resume.md`.

Use `section-architect` for section order, `achievement-statements` for bullet wording and `career-profile` for the summary. This skill picks content and applies the rules below.

1. List must-haves, seniority and role family from `criteria.md`.
2. Choose the 5-7 strongest bullets overall, favouring the must-haves. Cut the rest.
3. Gaps: if a must-have has no master evidence, ask one open question (where, what they did, tools, scope). Confirmed facts go into the master first, never straight into the resume. No defensible example: record the gap and carry on. Never turn exposure into proficiency.
4. Write the summary last, 2-3 lines, master facts only. Mirror the ad's phrasing only where it is true; no keyword stuffing.
5. Order so the most relevant comes first. Aim for one page, never over two; cut least relevant first.
6. Write `resume.md`. If it already exists (direct run), keep it as `resume.prev.md` (if that exists, use the next free `resume.prev-N.md`, N from 2; never overwrite a backup) and ask before replacing it. If the user declines, stop and report it. Run `application-lint` with `--type resume --keywords applications/<folder>/criteria.md applications/<folder>/resume.md`.

## Rules

- No skills, tools or outcomes that are not in the master. No new numbers.
- Work marked `NDA` in the master: generic wording only, no client names or figures, even where the master has them.
- Project entries carry no dates unless the master gives a work-in-progress marker.
- Headline states the target role and stack. No generic Skills section.
- Finish with `verify-claims`, unless `resume-orchestrator` called you: it runs `verify-claims` after lint is resolved.

Report: bullets cut, wording changed, claims needing evidence, gaps found, `TODO`s left.
